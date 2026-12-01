import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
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
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, null);
  });

  RecordingBloc buildBloc() => RecordingBloc(
    recordingService: recording,
    processLocalAudioNote: processLocalAudioNote,
    getCurrentUsage: getCurrentUsage,
    stopwatch: stopwatch,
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
        recording: (_, _, isPaused) => !isPaused,
        orElse: () => false,
      ),
    );

    // One second passes, so we have a non-zero elapsed time to assert on.
    stopwatch.now = const Duration(seconds: 1);
    bloc.add(const RecordingEvent.tick());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        recording: (elapsed, _, _) => elapsed == 1,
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
        recording: (_, _, isPaused) => !isPaused,
        orElse: () => false,
      ),
    );

    stopwatch.now = const Duration(seconds: 1);
    bloc.add(const RecordingEvent.tick());
    bloc.add(const RecordingEvent.pausePressed());
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        recording: (_, _, isPaused) => isPaused,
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
      (s) => s.maybeWhen(recording: (_, _, _) => true, orElse: () => false),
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
      (s) => s.maybeWhen(recording: (_, _, _) => true, orElse: () => false),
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
        (s) => s.maybeWhen(recording: (_, _, _) => true, orElse: () => false),
      );
      bloc.add(const RecordingEvent.stopPressed());
      await bloc.stream.firstWhere(
        (s) => s.maybeWhen(readyToSave: (_, _, _) => true, orElse: () => false),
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
          (s) => s.maybeWhen(recording: (_, _, _) => true, orElse: () => false),
        );
        bloc.add(const RecordingEvent.stopPressed());
        await bloc.stream.firstWhere(
          (s) =>
              s.maybeWhen(readyToSave: (_, _, _) => true, orElse: () => false),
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

  test('amplitudeLevels passes the service levels through', () async {
    when(
      () => recording.amplitudeLevels(),
    ).thenAnswer((_) => Stream.fromIterable([0.1, 0.8]));
    final bloc = buildBloc();
    expect(await bloc.amplitudeLevels.toList(), [0.1, 0.8]);
    await bloc.close();
  });
}
