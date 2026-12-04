import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart' show RecordState;
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/recording_bloc.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/domain/usecases/get_current_usage_usecase.dart';

class _MockRecordingService extends Mock implements AudioRecordingService {}

class _MockGetCurrentUsage extends Mock implements GetCurrentUsageUseCase {}

class _MockProcessLocalAudioNote extends Mock
    implements ProcessLocalAudioNoteUseCase {}

/// Test-controlled clock: elapsed only moves when the test says so.
class _FakeStopwatch extends Stopwatch {
  Duration now = Duration.zero;

  @override
  Duration get elapsed => now;
}

void main() {
  late _MockRecordingService recording;
  late _FakeStopwatch stopwatch;
  late _MockGetCurrentUsage getCurrentUsage;
  late _MockProcessLocalAudioNote processLocalAudioNote;
  late StreamController<RecordState> nativeStates;
  late PendingRecordingsLocalDataSource pending;

  const path = '/tmp/test_recording.m4a';

  final usage = UsageInfo(
    usedSeconds: 0,
    limitSeconds: kFreeMonthlyLimitSeconds,
    tier: SubscriptionTier.free,
    periodStart: DateTime.utc(2026),
    periodEnd: DateTime.utc(2026, 2),
  );

  // permission_handler talks to this channel; grant microphone in tests.
  const permissionsChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ProcessLocalAudioNoteParams(localFilePath: '', durationSeconds: 1),
    );
  });

  setUp(() {
    recording = _MockRecordingService();
    getCurrentUsage = _MockGetCurrentUsage();
    processLocalAudioNote = _MockProcessLocalAudioNote();
    stopwatch = _FakeStopwatch();
    nativeStates = StreamController<RecordState>.broadcast();
    pending = PendingRecordingsLocalDataSource(
      recordingsDir: () async => Directory.systemTemp,
      currentUserId: () => null,
    );

    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, (call) async {
          // microphone == 7; PermissionStatus.granted == 1.
          if (call.method == 'checkPermissionStatus') return 1;
          if (call.method == 'requestPermissions') return <int, int>{7: 1};
          return null;
        });

    when(() => getCurrentUsage(any())).thenAnswer((_) async => Right(usage));
    when(() => recording.createRecordingPath()).thenAnswer((_) async => path);
    when(() => recording.startRecording(any())).thenAnswer((_) async {});
    when(() => recording.pauseRecording()).thenAnswer((_) async {});
    when(() => recording.resumeRecording()).thenAnswer((_) async {});
    when(() => recording.stopRecording()).thenAnswer((_) async {});
    when(() => recording.cancelRecording()).thenAnswer((_) async {});
    when(() => recording.isRecording()).thenAnswer((_) async => false);
    when(() => recording.stateChanges()).thenAnswer((_) => nativeStates.stream);
  });

  tearDown(() {
    nativeStates.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, null);
  });

  RecordingBloc buildBloc({bool askNotificationPermission = false}) =>
      RecordingBloc(
        recordingService: recording,
        pendingRecordings: pending,
        processLocalAudioNote: processLocalAudioNote,
        getCurrentUsage: getCurrentUsage,
        stopwatch: stopwatch,
        askNotificationPermission: askNotificationPermission,
      );

  UsageInfo usageLeft(
    int remainingSeconds, {
    int limit = kFreeMonthlyLimitSeconds,
  }) => UsageInfo(
    usedSeconds: limit - remainingSeconds,
    limitSeconds: limit,
    tier: SubscriptionTier.free,
    periodStart: DateTime.utc(2026),
    periodEnd: DateTime.utc(2026, 2),
  );

  group('opened loads the real maximum for the idle hint', () {
    test('quota left under 90 min caps maxSeconds', () async {
      when(
        () => getCurrentUsage(any()),
      ).thenAnswer((_) async => Right(usageLeft(1800)));
      final bloc = buildBloc()..add(const RecordingEvent.opened());
      await expectLater(
        bloc.stream,
        emits(const RecordingState.idle(maxSeconds: 1800)),
      );
      expect(bloc.maxSeconds, 1800);
      await bloc.close();
    });

    test('quota left over 90 min keeps the recorder cap', () async {
      when(
        () => getCurrentUsage(any()),
      ).thenAnswer((_) async => Right(usageLeft(20 * 3600, limit: 30 * 3600)));
      final bloc = buildBloc()..add(const RecordingEvent.opened());
      await bloc.stream.first.timeout(
        const Duration(milliseconds: 200),
        onTimeout: () => bloc.state,
      );
      expect(
        bloc.state,
        const RecordingState.idle(maxSeconds: kMaxRecordingDurationSeconds),
      );
      await bloc.close();
    });

    test('exhausted quota shows the paywall like start does', () async {
      when(
        () => getCurrentUsage(any()),
      ).thenAnswer((_) async => Right(usageLeft(0)));
      final bloc = buildBloc()..add(const RecordingEvent.opened());
      await expectLater(
        bloc.stream,
        emitsInOrder(const [
          RecordingState.limitReached(),
          RecordingState.idle(maxSeconds: 0),
        ]),
      );
      await bloc.close();
    });
  });

  test('start enters recording (not paused)', () async {
    final bloc = buildBloc();
    bloc.add(const RecordingEvent.startPressed());
    await expectLater(
      bloc.stream,
      emits(
        const RecordingState.recording(
          elapsedSeconds: 0,
          filePath: path,
          isPaused: false,
        ),
      ),
    );
    await bloc.close();
  });

  test('pause then resume keeps the same take and freezes the timer', () async {
    final bloc = buildBloc();
    bloc.add(const RecordingEvent.startPressed());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        recording: (_, _, isPaused, _) => !isPaused,
        orElse: () => false,
      ),
    );

    // One second passes, so we have a non-zero elapsed time to assert on.
    stopwatch.now = const Duration(seconds: 1);
    bloc.add(const RecordingEvent.tick());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        recording: (elapsed, _, _, _) => elapsed == 1,
        orElse: () => false,
      ),
    );

    bloc.add(const RecordingEvent.pausePressed());
    await expectLater(
      bloc.stream,
      emits(
        const RecordingState.recording(
          elapsedSeconds: 1,
          filePath: path,
          isPaused: true,
        ),
      ),
    );

    // A stray tick while paused must NOT advance the counter.
    bloc.add(const RecordingEvent.tick());
    bloc.add(const RecordingEvent.resumePressed());
    await expectLater(
      bloc.stream,
      emits(
        const RecordingState.recording(
          elapsedSeconds: 1,
          filePath: path,
          isPaused: false,
        ),
      ),
    );

    verify(() => recording.pauseRecording()).called(1);
    verify(() => recording.resumeRecording()).called(1);
    await bloc.close();
  });

  test('done from paused finalizes into readyToSave', () async {
    final bloc = buildBloc();
    bloc.add(const RecordingEvent.startPressed());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        recording: (_, _, isPaused, _) => !isPaused,
        orElse: () => false,
      ),
    );

    stopwatch.now = const Duration(seconds: 1);
    bloc.add(const RecordingEvent.tick());
    bloc.add(const RecordingEvent.pausePressed());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        recording: (_, _, isPaused, _) => isPaused,
        orElse: () => false,
      ),
    );

    bloc.add(const RecordingEvent.stopPressed());
    await expectLater(
      bloc.stream,
      emits(
        const RecordingState.readyToSave(filePath: path, durationSeconds: 1),
      ),
    );

    verify(() => recording.stopRecording()).called(1);
    await bloc.close();
  });

  test('elapsed follows real time, not the tick count', () async {
    final bloc = buildBloc();
    bloc.add(const RecordingEvent.startPressed());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false),
    );

    // Screen off: ticks were throttled, but two minutes really passed.
    stopwatch.now = const Duration(seconds: 120);
    bloc.add(const RecordingEvent.tick());
    await expectLater(
      bloc.stream,
      emits(
        const RecordingState.recording(elapsedSeconds: 120, filePath: path),
      ),
    );
    await bloc.close();
  });

  test('auto-stops at the quota cap on the first tick past it', () async {
    when(() => getCurrentUsage(any())).thenAnswer(
      (_) async => Right(
        UsageInfo(
          usedSeconds: kFreeMonthlyLimitSeconds - 600,
          limitSeconds: kFreeMonthlyLimitSeconds,
          tier: SubscriptionTier.free,
          periodStart: DateTime.utc(2026),
          periodEnd: DateTime.utc(2026, 2),
        ),
      ),
    );
    final bloc = buildBloc();
    bloc.add(const RecordingEvent.startPressed());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false),
    );

    stopwatch.now = const Duration(seconds: 700);
    bloc.add(const RecordingEvent.tick());
    await expectLater(
      bloc.stream,
      emits(
        const RecordingState.readyToSave(filePath: path, durationSeconds: 600),
      ),
    );
    verify(() => recording.stopRecording()).called(1);
    await bloc.close();
  });

  group('errors reach the page as codes, not raw exception text', () {
    bool isIdle(RecordingState s) =>
        s.maybeWhen(idle: (_, _) => true, orElse: () => false);

    test('busy microphone maps to micBusy', () async {
      when(
        () => recording.startRecording(any()),
      ).thenThrow(const MicrophoneBusyException());
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const RecordingState.failure(RecordingError.micBusy),
          predicate<RecordingState>(isIdle),
        ]),
      );
      await bloc.close();
    });

    test('any other start error maps to failed', () async {
      when(
        () => recording.startRecording(any()),
      ).thenThrow(Exception('PlatformException(record, boom)'));
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await expectLater(
        bloc.stream,
        emits(const RecordingState.failure(RecordingError.failed)),
      );
      await bloc.close();
    });

    test('denied microphone maps to micDenied', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(permissionsChannel, (call) async {
            // PermissionStatus.denied == 0.
            if (call.method == 'checkPermissionStatus') return 0;
            if (call.method == 'requestPermissions') return <int, int>{7: 0};
            return null;
          });
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await expectLater(
        bloc.stream,
        emits(const RecordingState.failure(RecordingError.micDenied)),
      );
      verifyNever(() => recording.startRecording(any()));
      await bloc.close();
    });
  });

  group('failed upload keeps the take for retry or delete', () {
    late Directory dir;
    late String takePath;

    final note = AudioNote(
      id: 'n1',
      userId: 'u1',
      title: 't',
      audioPath: 'u1/n1/audio.m4a',
      durationSeconds: 1,
      status: AudioNoteStatus.uploaded,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    const networkDown = Left<Failure, AudioNote>(
      ServerFailure('SocketException: host lookup'),
    );

    setUp(() {
      dir = Directory.systemTemp.createTempSync('recording_bloc_test_');
      takePath = '${dir.path}/take.m4a';
      File(takePath).writeAsStringSync('audio');
      when(
        () => recording.createRecordingPath(),
      ).thenAnswer((_) async => takePath);
    });

    tearDown(() => dir.deleteSync(recursive: true));

    /// Records a take and fails its first upload.
    Future<RecordingBloc> failedUpload() async {
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await bloc.stream.firstWhere(
        (s) =>
            s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false),
      );
      bloc.add(const RecordingEvent.stopPressed());
      await bloc.stream.firstWhere(
        (s) =>
            s.maybeWhen(readyToSave: (_, _, _, _) => true, orElse: () => false),
      );
      bloc.add(const RecordingEvent.savePressed());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const RecordingState.uploading(),
          RecordingState.readyToSave(
            filePath: takePath,
            durationSeconds: 1,
            uploadFailed: true,
          ),
        ]),
      );
      expect(File(takePath).existsSync(), isTrue);
      return bloc;
    }

    test('retry re-sends the same file and succeeds', () async {
      var calls = 0;
      when(
        () => processLocalAudioNote(any()),
      ).thenAnswer((_) async => calls++ == 0 ? networkDown : Right(note));
      final bloc = await failedUpload();

      bloc.add(const RecordingEvent.savePressed());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const RecordingState.uploading(),
          RecordingState.success(note),
        ]),
      );
      final sent = verify(
        () => processLocalAudioNote(captureAny()),
      ).captured.cast<ProcessLocalAudioNoteParams>();
      expect(sent.map((p) => p.localFilePath), [takePath, takePath]);
      expect(sent.map((p) => p.durationSeconds), [1, 1]);
      await bloc.close();
    });

    test('retry that fails again stays retryable', () async {
      when(
        () => processLocalAudioNote(any()),
      ).thenAnswer((_) async => networkDown);
      final bloc = await failedUpload();

      bloc.add(const RecordingEvent.savePressed());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const RecordingState.uploading(),
          RecordingState.readyToSave(
            filePath: takePath,
            durationSeconds: 1,
            uploadFailed: true,
          ),
        ]),
      );
      expect(File(takePath).existsSync(), isTrue);
      await bloc.close();
    });

    test('delete removes the kept file and returns to idle', () async {
      when(
        () => processLocalAudioNote(any()),
      ).thenAnswer((_) async => networkDown);
      final bloc = await failedUpload();

      bloc.add(const RecordingEvent.cancelPressed());
      await bloc.stream.firstWhere(
        (s) => s.maybeWhen(idle: (_, _) => true, orElse: () => false),
      );
      expect(File(takePath).existsSync(), isFalse);
      await bloc.close();
    });

    test(
      'file gone after failure means the note exists: processingFailed',
      () async {
        // The repository deletes the file once the note row exists.
        when(() => processLocalAudioNote(any())).thenAnswer((_) async {
          File(takePath).deleteSync();
          return networkDown;
        });
        final bloc = buildBloc()..add(const RecordingEvent.startPressed());
        await bloc.stream.firstWhere(
          (s) =>
              s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false),
        );
        bloc.add(const RecordingEvent.stopPressed());
        await bloc.stream.firstWhere(
          (s) => s.maybeWhen(
            readyToSave: (_, _, _, _) => true,
            orElse: () => false,
          ),
        );
        bloc.add(const RecordingEvent.savePressed());
        await expectLater(
          bloc.stream,
          emitsInOrder([
            const RecordingState.uploading(),
            const RecordingState.failure(RecordingError.processingFailed),
          ]),
        );
        await bloc.close();
      },
    );
  });

  group('pending-recording label', () {
    late Directory dir;
    late String takePath;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('recording_bloc_label_');
      takePath = '${dir.path}/take.m4a';
      pending = PendingRecordingsLocalDataSource(
        recordingsDir: () async => dir,
        currentUserId: () => 'u1',
      );
      when(() => recording.createRecordingPath()).thenAnswer((_) async {
        File(takePath).writeAsStringSync('audio');
        return takePath;
      });
    });

    tearDown(() => dir.deleteSync(recursive: true));

    String labelPath() => PendingRecordingsLocalDataSource.labelPath(takePath);

    Future<RecordingBloc> started() async {
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await bloc.stream.firstWhere(
        (s) =>
            s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false),
      );
      return bloc;
    }

    test('a recording take is labelled but not offered', () async {
      final bloc = await started();
      expect(File(labelPath()).existsSync(), isTrue);
      expect(await pending.list(), isEmpty);
      await bloc.close();
    });

    test('cancel deletes the take with its label', () async {
      final bloc = await started();
      bloc.add(const RecordingEvent.cancelPressed());
      await bloc.stream.firstWhere(
        (s) => s.maybeWhen(idle: (_, _) => true, orElse: () => false),
      );
      expect(File(takePath).existsSync(), isFalse);
      expect(File(labelPath()).existsSync(), isFalse);
      await bloc.close();
    });

    test('leaving mid-upload keeps the take for the banner', () async {
      final upload = Completer<Either<Failure, AudioNote>>();
      when(() => processLocalAudioNote(any())).thenAnswer((_) => upload.future);
      final bloc = await started();
      bloc.add(const RecordingEvent.stopPressed());
      await bloc.stream.firstWhere(
        (s) =>
            s.maybeWhen(readyToSave: (_, _, _, _) => true, orElse: () => false),
      );
      bloc.add(const RecordingEvent.savePressed());
      await bloc.stream.firstWhere(
        (s) => s.maybeWhen(uploading: () => true, orElse: () => false),
      );
      await bloc.close();
      // The real repository holds the path until the upload ends; here the
      // use case is a mock, so the released take is listed at once.
      expect((await pending.list()).map((r) => r.path), [takePath]);
      upload.complete(const Left(ServerFailure('offline')));
    });
  });

  test('amplitudeLevels passes the service levels through', () async {
    when(
      () => recording.amplitudeLevels(),
    ).thenAnswer((_) => Stream.fromIterable([0.1, 0.8]));
    final bloc = buildBloc();
    expect(await bloc.amplitudeLevels.toList(), [0.1, 0.8]);
    await bloc.close();
  });

  group('native recorder state', () {
    bool isRecording(RecordingState s) =>
        s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false);

    Future<RecordingBloc> started() async {
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await bloc.stream.firstWhere(isRecording);
      return bloc;
    }

    /// Lets the broadcast stream and the bloc's event queue settle.
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 20));

    test(
      'a call pauses the take, stops the clock, then auto-resumes',
      () async {
        final bloc = await started();
        stopwatch.now = const Duration(seconds: 10);

        nativeStates.add(RecordState.pause);
        await expectLater(
          bloc.stream,
          emits(
            const RecordingState.recording(
              elapsedSeconds: 10,
              filePath: path,
              isPaused: true,
              interrupted: true,
            ),
          ),
        );
        expect(stopwatch.isRunning, isFalse);

        // Ticks during the call do not move the timer.
        stopwatch.now = const Duration(seconds: 40);
        bloc.add(const RecordingEvent.tick());
        await settle();
        expect(
          bloc.state,
          const RecordingState.recording(
            elapsedSeconds: 10,
            filePath: path,
            isPaused: true,
            interrupted: true,
          ),
        );

        // The plugin resumes when the call ends (pauseResume).
        stopwatch.now = const Duration(seconds: 10);
        nativeStates.add(RecordState.record);
        await expectLater(
          bloc.stream,
          emits(
            const RecordingState.recording(elapsedSeconds: 10, filePath: path),
          ),
        );
        expect(stopwatch.isRunning, isTrue);
        await bloc.close();
      },
    );

    group('a manual pause outlives a call', () {
      // No tick ran, so the paused state still shows 0 s.
      const pausedByUser = RecordingState.recording(
        elapsedSeconds: 0,
        filePath: path,
        isPaused: true,
      );

      Future<RecordingBloc> pausedTake() async {
        final bloc = await started();
        stopwatch.now = const Duration(seconds: 10);
        bloc.add(const RecordingEvent.pausePressed());
        await bloc.stream.firstWhere((s) => s == pausedByUser);
        clearInteractions(recording);
        return bloc;
      }

      test('the plugin resuming it is paused again, clock stays', () async {
        // record_android resumes on AUDIOFOCUS_GAIN, user pause or not.
        final bloc = await pausedTake();
        stopwatch.now = const Duration(seconds: 70);
        nativeStates.add(RecordState.record);
        await settle();
        verify(() => recording.pauseRecording()).called(1);
        expect(bloc.state, pausedByUser);
        expect(stopwatch.isRunning, isFalse);
        await bloc.close();
      });

      test('the echo of that re-pause is not an interruption', () async {
        final bloc = await pausedTake();
        when(() => recording.pauseRecording()).thenAnswer((_) async {
          nativeStates.add(RecordState.pause);
          await settle();
        });
        nativeStates.add(RecordState.record);
        await settle();
        await settle();
        expect(bloc.state, pausedByUser);
        await bloc.close();
      });

      test('a call during the pause changes nothing', () async {
        // Patched record_ios: no events at all for a take the user paused.
        final bloc = await pausedTake();
        nativeStates.add(RecordState.pause);
        await settle();
        expect(bloc.state, pausedByUser);
        verifyNever(() => recording.pauseRecording());
        verifyNever(() => recording.resumeRecording());
        await bloc.close();
      });

      test('if the re-pause fails, the screen shows recording', () async {
        final bloc = await pausedTake();
        when(
          () => recording.pauseRecording(),
        ).thenThrow(Exception('recorder busy'));
        nativeStates.add(RecordState.record);
        await expectLater(
          bloc.stream,
          emits(
            const RecordingState.recording(elapsedSeconds: 10, filePath: path),
          ),
        );
        expect(stopwatch.isRunning, isTrue);
        await bloc.close();
      });
    });

    test('tapping resume during an interruption clears it', () async {
      final bloc = await started();
      nativeStates.add(RecordState.pause);
      await bloc.stream.firstWhere(
        (s) => s.maybeWhen(
          recording: (_, _, _, interrupted) => interrupted,
          orElse: () => false,
        ),
      );

      bloc.add(const RecordingEvent.resumePressed());
      await expectLater(
        bloc.stream,
        emits(
          const RecordingState.recording(elapsedSeconds: 0, filePath: path),
        ),
      );
      verify(() => recording.resumeRecording()).called(1);
      await bloc.close();
    });

    test('the echo of our own pause is not an interruption', () async {
      when(() => recording.pauseRecording()).thenAnswer((_) async {
        // Echo lands while the handler still awaits the plugin.
        nativeStates.add(RecordState.pause);
        await settle();
      });
      final bloc = await started();
      final seen = <RecordingState>[];
      final sub = bloc.stream.listen(seen.add);

      bloc.add(const RecordingEvent.pausePressed());
      await settle();
      await settle();
      await sub.cancel();
      expect(
        seen.where(
          (s) => s.maybeWhen(
            recording: (_, _, _, interrupted) => interrupted,
            orElse: () => false,
          ),
        ),
        isEmpty,
      );
      expect(
        bloc.state,
        const RecordingState.recording(
          elapsedSeconds: 0,
          filePath: path,
          isPaused: true,
        ),
      );
      await bloc.close();
    });

    test('the echo of our own Done is not an early stop', () async {
      when(() => recording.stopRecording()).thenAnswer((_) async {
        nativeStates.add(RecordState.stop);
        await settle();
      });
      final bloc = await started();
      stopwatch.now = const Duration(seconds: 5);
      final seen = <RecordingState>[];
      final sub = bloc.stream.listen(seen.add);

      bloc.add(const RecordingEvent.stopPressed());
      await settle();
      await settle();
      await sub.cancel();
      expect(seen, [
        const RecordingState.readyToSave(filePath: path, durationSeconds: 5),
      ]);
      expect(
        bloc.state,
        const RecordingState.readyToSave(filePath: path, durationSeconds: 5),
      );
      await bloc.close();
    });

    test('events outside recording are ignored', () async {
      final bloc = await started();
      bloc.add(const RecordingEvent.stopPressed());
      await bloc.stream.firstWhere(
        (s) =>
            s.maybeWhen(readyToSave: (_, _, _, _) => true, orElse: () => false),
      );

      nativeStates
        ..add(RecordState.pause)
        ..add(RecordState.stop);
      await settle();
      expect(
        bloc.state,
        const RecordingState.readyToSave(filePath: path, durationSeconds: 1),
      );
      await bloc.close();
    });

    group('unexpected stop', () {
      late Directory dir;
      late String takePath;

      setUp(() {
        dir = Directory.systemTemp.createTempSync('recording_stop_test_');
        takePath = '${dir.path}/take.m4a';
        when(
          () => recording.createRecordingPath(),
        ).thenAnswer((_) async => takePath);
      });

      tearDown(() => dir.deleteSync(recursive: true));

      test('offers the captured part for upload', () async {
        File(takePath).writeAsStringSync('audio');
        final bloc = await started();
        stopwatch.now = const Duration(seconds: 125);

        nativeStates.add(RecordState.stop);
        await expectLater(
          bloc.stream,
          emits(
            RecordingState.readyToSave(
              filePath: takePath,
              durationSeconds: 125,
              stoppedEarly: true,
            ),
          ),
        );
        expect(stopwatch.isRunning, isFalse);
        verifyNever(() => recording.stopRecording());
        await bloc.close();
      });

      test('with no file on disk reports a failure', () async {
        final bloc = await started();
        nativeStates.add(RecordState.stop);
        await expectLater(
          bloc.stream,
          emits(const RecordingState.failure(RecordingError.failed)),
        );
        await bloc.close();
      });
    });
  });

  group('POST_NOTIFICATIONS on Android', () {
    late List<List<int>> requested;

    void mockPermissions({required int notificationStatus}) {
      requested = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(permissionsChannel, (call) async {
            if (call.method == 'checkPermissionStatus') {
              return call.arguments == Permission.notification.value
                  ? notificationStatus
                  : 1; // granted
            }
            if (call.method == 'requestPermissions') {
              final asked = (call.arguments as List).cast<int>();
              requested.add(asked);
              // The user refuses notifications.
              return {for (final p in asked) p: 0};
            }
            return null;
          });
    }

    test('asks before the first take; a refusal does not block it', () async {
      mockPermissions(notificationStatus: 0); // denied, never asked
      final bloc = buildBloc(askNotificationPermission: true)
        ..add(const RecordingEvent.startPressed());
      await bloc.stream.firstWhere(isRecordingState);
      expect(requested, [
        [Permission.notification.value],
      ]);
      verify(() => recording.startRecording(path)).called(1);
      await bloc.close();
    });

    test('does not ask once Android stopped showing the dialog', () async {
      mockPermissions(notificationStatus: 4); // permanentlyDenied
      final bloc = buildBloc(askNotificationPermission: true)
        ..add(const RecordingEvent.startPressed());
      await bloc.stream.firstWhere(isRecordingState);
      expect(requested, isEmpty);
      await bloc.close();
    });

    test('is skipped off Android', () async {
      mockPermissions(notificationStatus: 0);
      final bloc = buildBloc()..add(const RecordingEvent.startPressed());
      await bloc.stream.firstWhere(isRecordingState);
      expect(requested, isEmpty);
      await bloc.close();
    });
  });
}

bool isRecordingState(RecordingState s) =>
    s.maybeWhen(recording: (_, _, _, _) => true, orElse: () => false);
