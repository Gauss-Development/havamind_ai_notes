import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_mic_action_button.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/domain/usecases/get_current_usage_usecase.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class _MockRecordingService extends Mock implements AudioRecordingService {}

class _MockGetCurrentUsage extends Mock implements GetCurrentUsageUseCase {}

class _MockProcessLocalAudioNote extends Mock
    implements ProcessLocalAudioNoteUseCase {}

void main() {
  late _MockGetCurrentUsage getCurrentUsage;
  late _MockRecordingService service;
  late _MockProcessLocalAudioNote processLocalAudioNote;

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
    getCurrentUsage = _MockGetCurrentUsage();
    processLocalAudioNote = _MockProcessLocalAudioNote();
    service = _MockRecordingService();
    when(
      () => service.amplitudeLevels(),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => service.stateChanges(),
    ).thenAnswer((_) => const Stream<RecordState>.empty());
    when(
      () => service.createRecordingPath(),
    ).thenAnswer((_) async => '/tmp/take.m4a');
    when(() => service.startRecording(any())).thenAnswer((_) async {});
    when(() => service.pauseRecording()).thenAnswer((_) async {});
    when(() => service.stopRecording()).thenAnswer((_) async {});
    when(() => service.cancelRecording()).thenAnswer((_) async {});
    // Upload never finishes: the page stays on "uploading".
    when(
      () => processLocalAudioNote(any()),
    ).thenAnswer((_) => Completer<Either<Failure, AudioNote>>().future);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, (call) async {
          // microphone == 7; PermissionStatus.granted == 1.
          if (call.method == 'checkPermissionStatus') return 1;
          if (call.method == 'requestPermissions') return <int, int>{7: 1};
          return null;
        });

    getIt
      ..registerFactory<AudioRecordingService>(() => service)
      ..registerFactory<ProcessLocalAudioNoteUseCase>(
        () => processLocalAudioNote,
      )
      ..registerFactory<GetCurrentUsageUseCase>(() => getCurrentUsage)
      ..registerSingleton(
        PendingRecordingsLocalDataSource(
          recordingsDir: () async => Directory.systemTemp,
          currentUserId: () => null,
        ),
      );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, null);
    return getIt.reset();
  });

  void stubMinutesLeft(int minutes) {
    when(() => getCurrentUsage(any())).thenAnswer(
      (_) async => Right(
        UsageInfo(
          usedSeconds: kFreeMonthlyLimitSeconds - minutes * 60,
          limitSeconds: kFreeMonthlyLimitSeconds,
          tier: SubscriptionTier.free,
          periodStart: DateTime.utc(2026),
          periodEnd: DateTime.utc(2026, 2),
        ),
      ),
    );
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    RecordingPage page = const RecordingPage(),
    String locale = 'en',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('free user with 45 min left sees 45, not 90', (tester) async {
    stubMinutesLeft(45);
    await pumpPage(tester);
    expect(find.text('Max 45 minutes'), findsOneWidget);
    expect(find.text('Max 90 minutes'), findsNothing);
  });
  // Zero quota (paywall + no "Max 0") is covered in recording_bloc_test:
  // the paywall sheet needs the app-level SubscriptionCubit.

  group('onboarding hint', () {
    const hint = 'Say what is on today';

    setUp(() => stubMinutesLeft(45));

    testWidgets('without hint and autoStart the screen is unchanged', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(find.byType(AppBanner), findsNothing);
      expect(find.text('READY TO CAPTURE'), findsOneWidget);
      verifyNever(() => service.startRecording(any()));
    });

    testWidgets('shows while idle and recording, hides once stopped', (
      tester,
    ) async {
      await pumpPage(tester, page: const RecordingPage(hint: hint));
      expect(find.text(hint), findsOneWidget);

      await tester.tap(find.byType(RecordingMicActionButton));
      await tester.pump();
      await tester.pump();
      expect(find.text('RECORDING'), findsOneWidget);
      expect(find.text(hint), findsOneWidget);

      await tester.tap(find.byType(RecordingMicActionButton)); // pause
      await tester.pump();
      await tester.pump();
      expect(find.text('PAUSED'), findsOneWidget);
      expect(find.text(hint), findsOneWidget);

      // Let the footer finish growing before tapping its buttons.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Done'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Get summary'), findsOneWidget);
      expect(find.text(hint), findsNothing);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Get summary'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(hint), findsNothing);
    });

    testWidgets('autoStart starts recording on open', (tester) async {
      await pumpPage(tester, page: const RecordingPage(autoStart: true));
      await tester.pump();
      verify(() => service.startRecording('/tmp/take.m4a')).called(1);
      expect(find.text('RECORDING'), findsOneWidget);
    });

    testWidgets('hint and recording controls fit 375×667 (ru)', (tester) async {
      tester.view
        ..physicalSize = const Size(375, 667)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpPage(
        tester,
        locale: 'ru',
        page: const RecordingPage(
          hint: 'Расскажите, что сегодня по плану: встречи, задачи, сроки',
          autoStart: true,
        ),
      );
      await tester.pump();
      expect(find.text('ЗАПИСЬ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
