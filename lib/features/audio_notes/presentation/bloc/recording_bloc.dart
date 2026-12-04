import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart' show RecordState;
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/recording_template.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/domain/usecases/get_current_usage_usecase.dart';

part 'recording_bloc.freezed.dart';

/// What went wrong, for the page to turn into a localized message. Raw
/// exception text goes to the debug log, never to the user.
enum RecordingError { micDenied, micBlocked, micBusy, failed, processingFailed }

@freezed
class RecordingEvent with _$RecordingEvent {
  /// Page opened: load the quota so the idle hint shows the real maximum.
  const factory RecordingEvent.opened() = _Opened;
  const factory RecordingEvent.startPressed() = _StartPressed;
  const factory RecordingEvent.pausePressed() = _PausePressed;
  const factory RecordingEvent.resumePressed() = _ResumePressed;
  const factory RecordingEvent.stopPressed() = _StopPressed;
  const factory RecordingEvent.cancelPressed() = _CancelPressed;
  const factory RecordingEvent.savePressed() = _SavePressed;
  const factory RecordingEvent.tick() = _Tick;
  const factory RecordingEvent.templateSelected(String templateId) =
      _TemplateSelected;

  /// The native recorder changed state (echo of our own calls, or a call
  /// interruption / recorder failure the bloc did not ask for).
  const factory RecordingEvent.nativeStateChanged(RecordState state) =
      _NativeStateChanged;
}

@freezed
class RecordingState with _$RecordingState {
  const factory RecordingState.idle({
    @Default(RecordingTemplateIds.founderPitch) String templateId,

    /// Longest take allowed right now: min(recorder cap, quota left).
    @Default(kMaxRecordingDurationSeconds) int maxSeconds,
  }) = _Idle;
  const factory RecordingState.recording({
    required int elapsedSeconds,
    required String filePath,
    @Default(false) bool isPaused,

    /// Paused by the system (phone call, another app), not by the user.
    /// The plugin resumes on its own when the interruption ends.
    @Default(false) bool interrupted,
  }) = _Recording;
  const factory RecordingState.readyToSave({
    required String filePath,
    required int durationSeconds,

    /// The last upload failed but the take is still on disk: the page
    /// offers "retry upload" (savePressed) or "delete" (cancelPressed).
    @Default(false) bool uploadFailed,

    /// The recorder stopped on its own (failure) before the user tapped
    /// done; the file holds what was captured until then.
    @Default(false) bool stoppedEarly,
  }) = _ReadyToSave;
  const factory RecordingState.uploading() = _Uploading;
  const factory RecordingState.success(AudioNote note) = _Success;
  const factory RecordingState.failure(RecordingError error) = _Failure;

  /// User attempted to record but their monthly quota is exhausted.
  /// Triggers the paywall sheet at the listening page.
  const factory RecordingState.limitReached() = _LimitReached;
}

class RecordingBloc extends Bloc<RecordingEvent, RecordingState> {
  RecordingBloc({
    required AudioRecordingService recordingService,
    required PendingRecordingsLocalDataSource pendingRecordings,
    required ProcessLocalAudioNoteUseCase processLocalAudioNote,
    required GetCurrentUsageUseCase getCurrentUsage,
    String? initialTemplateId,
    Stopwatch? stopwatch,

    /// Android 13+ hides the foreground-service notification without
    /// POST_NOTIFICATIONS. Defaults to the platform; tests override it.
    bool? askNotificationPermission,
  }) : _recording = recordingService,
       _pending = pendingRecordings,
       _stopwatch = stopwatch ?? Stopwatch(),
       _askNotificationPermission =
           askNotificationPermission ?? Platform.isAndroid,
       _processLocalAudioNote = processLocalAudioNote,
       _getCurrentUsage = getCurrentUsage,
       _templateId = RecordingTemplateIds.normalize(
         initialTemplateId ?? RecordingTemplateIds.founderPitch,
       ),
       super(
         RecordingState.idle(
           templateId: RecordingTemplateIds.normalize(
             initialTemplateId ?? RecordingTemplateIds.founderPitch,
           ),
         ),
       ) {
    on<_Opened>(_onOpened);
    on<_StartPressed>(_onStart);
    on<_PausePressed>(_onPause);
    on<_ResumePressed>(_onResume);
    on<_StopPressed>(_onStop);
    on<_CancelPressed>(_onCancel);
    on<_SavePressed>(_onSave);
    on<_Tick>(_onTick);
    on<_TemplateSelected>(_onTemplateSelected);
    on<_NativeStateChanged>(_onNativeState);
  }

  final AudioRecordingService _recording;
  final PendingRecordingsLocalDataSource _pending;

  /// The take this bloc labelled and holds (see [_pending]) until it is
  /// cancelled or the bloc closes.
  String? _heldPath;
  final ProcessLocalAudioNoteUseCase _processLocalAudioNote;
  final GetCurrentUsageUseCase _getCurrentUsage;
  final bool _askNotificationPermission;
  Timer? _timer;
  StreamSubscription<RecordState>? _nativeStates;

  /// True while a handler is driving the recorder itself: the native echo
  /// of that call may arrive before the handler emits the new state and
  /// must not be mistaken for an interruption or failure.
  bool _ownCall = false;

  /// Real recorded time (excludes pauses). Ticks only repaint: in background
  /// they can be throttled, and a tick count would under-run the cap.
  final Stopwatch _stopwatch;
  int _effectiveMaxSeconds = kMaxRecordingDurationSeconds;
  String _templateId;

  String get selectedTemplateId => _templateId;

  /// See [RecordingState.idle] `maxSeconds`; kept while recording too.
  int get maxSeconds => _effectiveMaxSeconds;

  /// Live microphone level 0..1 for the waveform. Deliberately not part of
  /// [state]: 10 updates a second would rebuild the whole page.
  late final Stream<double> amplitudeLevels = _recording.amplitudeLevels();

  RecordingState _idleState() => RecordingState.idle(
    templateId: _templateId,
    maxSeconds: _effectiveMaxSeconds,
  );

  /// Fetches usage and caps [_effectiveMaxSeconds] by the quota left.
  /// Unknown usage (fetch failed) keeps the recorder cap.
  Future<UsageInfo?> _refreshMaxSeconds() async {
    final usageResult = await _getCurrentUsage(const NoParams());
    final usageInfo = usageResult.fold((_) => null, (info) => info);
    _effectiveMaxSeconds = math.min(
      kMaxRecordingDurationSeconds,
      usageInfo?.remainingSeconds ?? kMaxRecordingDurationSeconds,
    );
    return usageInfo;
  }

  bool get _isIdle =>
      state.maybeWhen(idle: (_, _) => true, orElse: () => false);

  Future<void> _onOpened(_Opened event, Emitter<RecordingState> emit) async {
    final usageInfo = await _refreshMaxSeconds();
    // The user may have hit record while usage was loading; never clobber it.
    if (!_isIdle) return;
    if (usageInfo != null && usageInfo.isExhausted) {
      emit(const RecordingState.limitReached());
    }
    emit(_idleState());
  }

  void _onTemplateSelected(
    _TemplateSelected event,
    Emitter<RecordingState> emit,
  ) {
    _templateId = RecordingTemplateIds.normalize(event.templateId);
    state.maybeWhen(idle: (_, _) => emit(_idleState()), orElse: () {});
  }

  Future<void> _onStart(
    _StartPressed event,
    Emitter<RecordingState> emit,
  ) async {
    final usageInfo = await _refreshMaxSeconds();
    state.maybeWhen(
      idle: (templateId, _) => _templateId = templateId,
      orElse: () {},
    );

    if (usageInfo != null && usageInfo.isExhausted) {
      emit(const RecordingState.limitReached());
      emit(_idleState());
      return;
    }

    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
    }
    if (!status.isGranted) {
      emit(
        RecordingState.failure(
          status.isPermanentlyDenied
              ? RecordingError.micBlocked
              : RecordingError.micDenied,
        ),
      );
      emit(_idleState());
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
      return;
    }

    if (_askNotificationPermission && await Permission.notification.isDenied) {
      // Refusal does not block recording; Android stops showing the dialog
      // after two refusals, so this never nags.
      await Permission.notification.request();
    }

    _nativeStates ??= _recording.stateChanges().listen((s) {
      if (!isClosed) add(RecordingEvent.nativeStateChanged(s));
    }, onError: (Object e) => debugPrint('Recorder error: $e'));

    final path = await _recording.createRecordingPath();
    // Labelled before the file exists: if the app dies from here on, the
    // list page offers what is left of the take.
    await _pending.register(path, templateId: _templateId);
    _heldPath = path;
    try {
      await _recording.startRecording(path);
    } on MicrophoneBusyException {
      await _dropTake();
      emit(const RecordingState.failure(RecordingError.micBusy));
      emit(_idleState());
      return;
    } catch (e) {
      await _dropTake();
      _fail(emit, 'start', e);
      emit(_idleState());
      return;
    }

    _stopwatch
      ..reset()
      ..start();
    emit(RecordingState.recording(elapsedSeconds: 0, filePath: path));
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const RecordingEvent.tick()),
    );
  }

  Future<void> _onTick(_Tick event, Emitter<RecordingState> emit) async {
    await state.maybeWhen(
      recording: (elapsedSeconds, filePath, isPaused, _) async {
        // Paused wall time must not move the timer or consume quota.
        if (isPaused) return;
        final next = _stopwatch.elapsed.inSeconds;
        if (next >= _effectiveMaxSeconds) {
          _timer?.cancel();
          await _finalizeStop(emit, filePath, _effectiveMaxSeconds);
        } else {
          emit(
            RecordingState.recording(elapsedSeconds: next, filePath: filePath),
          );
        }
      },
      orElse: () async {},
    );
  }

  Future<void> _onPause(
    _PausePressed event,
    Emitter<RecordingState> emit,
  ) async {
    await state.maybeWhen(
      recording: (elapsedSeconds, filePath, isPaused, _) async {
        if (isPaused) return;
        _timer?.cancel();
        _ownCall = true;
        try {
          await _recording.pauseRecording();
          _stopwatch.stop();
          emit(
            RecordingState.recording(
              elapsedSeconds: elapsedSeconds,
              filePath: filePath,
              isPaused: true,
            ),
          );
        } catch (e) {
          _fail(emit, 'pause', e);
          emit(_idleState());
        } finally {
          _ownCall = false;
        }
      },
      orElse: () async {},
    );
  }

  Future<void> _onResume(
    _ResumePressed event,
    Emitter<RecordingState> emit,
  ) async {
    await state.maybeWhen(
      recording: (elapsedSeconds, filePath, isPaused, _) async {
        if (!isPaused) return;
        _ownCall = true;
        try {
          await _recording.resumeRecording();
          _stopwatch.start();
          emit(
            RecordingState.recording(
              elapsedSeconds: elapsedSeconds,
              filePath: filePath,
            ),
          );
          _startTimer();
        } catch (e) {
          _fail(emit, 'resume', e);
          emit(_idleState());
        } finally {
          _ownCall = false;
        }
      },
      orElse: () async {},
    );
  }

  Future<void> _onStop(_StopPressed event, Emitter<RecordingState> emit) async {
    await state.maybeWhen(
      recording: (elapsedSeconds, filePath, isPaused, _) async {
        _timer?.cancel();
        _stopwatch.stop();
        await _finalizeStop(emit, filePath, _stopwatch.elapsed.inSeconds);
      },
      orElse: () async {},
    );
  }

  Future<void> _finalizeStop(
    Emitter<RecordingState> emit,
    String path,
    int durationSeconds,
  ) async {
    _ownCall = true;
    try {
      await _recording.stopRecording();
      emit(
        RecordingState.readyToSave(
          filePath: path,
          durationSeconds: durationSeconds == 0 ? 1 : durationSeconds,
        ),
      );
    } catch (e) {
      _fail(emit, 'stop', e);
      emit(_idleState());
    } finally {
      _ownCall = false;
    }
  }

  /// Reconciles the bloc with what the recorder actually does. Only acts
  /// while recording and never on the echo of the bloc's own calls.
  Future<void> _onNativeState(
    _NativeStateChanged event,
    Emitter<RecordingState> emit,
  ) async {
    if (_ownCall) return;
    await state.maybeWhen(
      recording: (elapsedSeconds, filePath, isPaused, interrupted) async {
        switch (event.state) {
          case RecordState.pause when !isPaused:
            // A call or another app took the mic: stop the clock so the
            // timer and the quota cap only count captured audio.
            _timer?.cancel();
            _stopwatch.stop();
            emit(
              RecordingState.recording(
                elapsedSeconds: _stopwatch.elapsed.inSeconds,
                filePath: filePath,
                isPaused: true,
                interrupted: true,
              ),
            );
          case RecordState.record when isPaused && !interrupted:
            // The user paused, yet the plugin resumed after a call
            // (record_android does on AUDIOFOCUS_GAIN): pause it again. The
            // clock never started, so timer and quota skip the blip.
            if (await _repause()) return;
            // Still recording: show it rather than a pause that isn't.
            _resumeClock(emit, filePath);
          case RecordState.record when isPaused:
            // The plugin resumed after the interruption (pauseResume).
            _resumeClock(emit, filePath);
          case RecordState.stop:
            // The recorder died on its own (e.g. a failure on Android, a
            // failed resume on iOS). The file is finalized up to here, so
            // offer it for upload instead of letting the timer run on.
            _timer?.cancel();
            _stopwatch.stop();
            if (!File(filePath).existsSync()) {
              emit(const RecordingState.failure(RecordingError.failed));
              emit(_idleState());
              return;
            }
            final seconds = _stopwatch.elapsed.inSeconds;
            emit(
              RecordingState.readyToSave(
                filePath: filePath,
                durationSeconds: seconds == 0 ? 1 : seconds,
                stoppedEarly: true,
              ),
            );
          default:
            break;
        }
      },
      orElse: () async {},
    );
  }

  /// Pauses a take the plugin resumed behind the user's pause. False when
  /// the recorder refused, i.e. it is still recording.
  Future<bool> _repause() async {
    _ownCall = true;
    try {
      await _recording.pauseRecording();
      return true;
    } catch (e) {
      debugPrint('Recording re-pause failed: $e');
      return false;
    } finally {
      _ownCall = false;
    }
  }

  void _resumeClock(Emitter<RecordingState> emit, String filePath) {
    _stopwatch.start();
    emit(
      RecordingState.recording(
        elapsedSeconds: _stopwatch.elapsed.inSeconds,
        filePath: filePath,
      ),
    );
    _startTimer();
  }

  Future<void> _onCancel(
    _CancelPressed event,
    Emitter<RecordingState> emit,
  ) async {
    _timer?.cancel();
    _ownCall = true;
    try {
      await state.maybeWhen(
        recording: (elapsedSeconds, filePath, isPaused, _) async {
          try {
            await _recording.cancelRecording();
          } catch (_) {}
          await _dropTake();
        },
        readyToSave: (filePath, durationSeconds, _, _) => _dropTake(),
        orElse: () async {},
      );
      emit(_idleState());
    } finally {
      _ownCall = false;
    }
  }

  Future<void> _onSave(_SavePressed event, Emitter<RecordingState> emit) async {
    await state.maybeWhen(
      readyToSave: (filePath, durationSeconds, _, _) async {
        emit(const RecordingState.uploading());
        final result = await _processLocalAudioNote(
          ProcessLocalAudioNoteParams(
            localFilePath: filePath,
            durationSeconds: durationSeconds,
            templateId: _templateId,
          ),
        );
        await result.fold<Future<void>>((f) async {
          debugPrint('Recording upload failed: ${f.message}');
          // The repository keeps the file until the note row exists, so
          // a file on disk means the meeting is not uploaded yet.
          if (await File(filePath).exists()) {
            emit(
              RecordingState.readyToSave(
                filePath: filePath,
                durationSeconds: durationSeconds,
                uploadFailed: true,
              ),
            );
          } else {
            emit(const RecordingState.failure(RecordingError.processingFailed));
            emit(_idleState());
          }
        }, (note) async => emit(RecordingState.success(note)));
      },
      orElse: () async {},
    );
  }

  /// Deletes the held take with its label and stops holding it.
  Future<void> _dropTake() async {
    final path = _heldPath;
    if (path == null) return;
    _heldPath = null;
    await _pending.discard(path);
    _pending.release(path);
  }

  /// Logs the raw error and emits the generic failure; callers then emit
  /// idle themselves.
  void _fail(Emitter<RecordingState> emit, String step, Object e) {
    debugPrint('Recording $step failed: $e');
    emit(const RecordingState.failure(RecordingError.failed));
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    // Stop listening first: cancelling below echoes a native stop.
    await _nativeStates?.cancel();
    // Don't dispose the recorder — it's shared across consumers (see DI).
    // Just release the mic and clean up any local file so the user's
    // documents directory doesn't accumulate orphan recordings when the
    // page is closed mid-session.
    await state.maybeWhen(
      recording: (_, _, _, _) async {
        try {
          await _recording.cancelRecording();
        } catch (_) {}
        await _dropTake();
      },
      // Stop was already called; nothing to cancel — just remove the
      // stranded file the user never got around to saving.
      readyToSave: (_, _, _, _) => _dropTake(),
      orElse: () async {},
    );
    // Uploading or done: the repository holds the path while uploading
    // and deletes the file once the note exists.
    final held = _heldPath;
    if (held != null) _pending.release(held);
    return super.close();
  }
}
