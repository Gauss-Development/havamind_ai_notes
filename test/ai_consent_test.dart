import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/features/audio_notes/data/datasources/ai_consent_storage.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
import 'package:sample/features/audio_notes/domain/repositories/audio_notes_repository.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/plan_refinement_cubit.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';
import 'package:sample/features/audio_notes/presentation/pages/refinement_recording_page.dart';
import 'package:sample/features/audio_notes/presentation/utils/recording_flow.dart';
import 'package:sample/features/audio_notes/presentation/widgets/ai_consent_sheet.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_mic_action_button.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/domain/usecases/get_current_usage_usecase.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRecordingService extends Mock implements AudioRecordingService {}

class _MockGetCurrentUsage extends Mock implements GetCurrentUsageUseCase {}

class _MockProcessLocalAudioNote extends Mock
    implements ProcessLocalAudioNoteUseCase {}

class _MockRepository extends Mock implements AudioNotesRepository {}

const _title = 'AI processes your recording';

void main() {
  late AiConsentStorage storage;
  late _MockRecordingService service;
  late _MockGetCurrentUsage getCurrentUsage;

  // permission_handler talks to this channel; grant microphone in tests.
  const permissionsChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );

  setUpAll(() => registerFallbackValue(const NoParams()));

  Future<void> setUpConsent({
    bool granted = false,
    String privacyPolicyUrl = '',
  }) async {
    SharedPreferences.setMockInitialValues({
      if (granted) 'recording.aiConsent': true,
    });
    storage = AiConsentStorage(
      await SharedPreferences.getInstance(),
      privacyPolicyUrl: privacyPolicyUrl,
    );
    getIt.registerSingleton(storage);
  }

  setUp(() {
    service = _MockRecordingService();
    getCurrentUsage = _MockGetCurrentUsage();
    when(
      () => service.amplitudeLevels(),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => service.stateChanges(),
    ).thenAnswer((_) => const Stream<RecordState>.empty());
    when(() => service.cancelRecording()).thenAnswer((_) async {});
    // Usage never resolves: the screens stay idle, nothing reaches the mic.
    when(
      () => getCurrentUsage(any()),
    ).thenAnswer((_) => Completer<Either<Failure, UsageInfo>>().future);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, (call) async {
          if (call.method == 'checkPermissionStatus') return 1;
          if (call.method == 'requestPermissions') return <int, int>{7: 1};
          return null;
        });

    getIt
      ..registerFactory<AudioRecordingService>(() => service)
      ..registerFactory<ProcessLocalAudioNoteUseCase>(
        _MockProcessLocalAudioNote.new,
      )
      ..registerFactory<GetCurrentUsageUseCase>(() => getCurrentUsage)
      ..registerSingleton(
        PendingRecordingsLocalDataSource(
          recordingsDir: () async => Directory.systemTemp,
          currentUserId: () => null,
        ),
      )
      ..registerFactory<PlanRefinementCubit>(
        () => PlanRefinementCubit(
          recordingService: service,
          repository: _MockRepository(),
          getCurrentUsage: getCurrentUsage,
        ),
      );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionsChannel, null);
    return getIt.reset();
  });

  Widget app(Widget home, {String locale = 'en'}) => MaterialApp(
    theme: buildAppTheme(),
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  group('openRecordingFlow', () {
    late Object? result;

    Future<void> tapRecord(WidgetTester tester) async {
      result = 'not returned';
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    result = await openRecordingFlow(context),
                child: const Text('record'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('record'));
      await tester.pumpAndSettle();
    }

    testWidgets('no consent: sheet first; "Not now" opens nothing', (
      tester,
    ) async {
      await setUpConsent();
      await tapRecord(tester);
      expect(find.text(_title), findsOneWidget);
      expect(find.byType(RecordingPage), findsNothing);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.byType(RecordingPage), findsNothing);
      expect(result, isNull);
      expect(storage.granted, isFalse);
    });

    testWidgets('no consent: closing the sheet opens nothing', (tester) async {
      await setUpConsent();
      await tapRecord(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(RecordingPage), findsNothing);
      expect(result, isNull);
      expect(storage.granted, isFalse);
    });

    testWidgets('"I agree" saves consent and opens recording', (tester) async {
      await setUpConsent();
      await tapRecord(tester);
      await tester.tap(find.text('I agree'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(storage.granted, isTrue);
      expect(find.byType(RecordingPage), findsOneWidget);
      expect(find.text(_title), findsNothing);
    });

    testWidgets('consent on file: straight to recording', (tester) async {
      await setUpConsent(granted: true);
      await tapRecord(tester);
      expect(find.text(_title), findsNothing);
      expect(find.byType(RecordingPage), findsOneWidget);
    });
  });

  group('refinement recording', () {
    Future<void> pumpRefinement(WidgetTester tester) async {
      await tester.pumpWidget(app(const RefinementRecordingPage(noteId: 'n1')));
      await tester.tap(find.byType(RecordingMicActionButton));
      await tester.pumpAndSettle();
    }

    testWidgets('no consent: mic asks first; "Not now" never records', (
      tester,
    ) async {
      await setUpConsent();
      await pumpRefinement(tester);
      expect(find.text(_title), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      verifyNever(() => getCurrentUsage(any()));
      expect(storage.granted, isFalse);
    });

    testWidgets('"I agree" starts recording', (tester) async {
      await setUpConsent();
      await pumpRefinement(tester);
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();
      verify(() => getCurrentUsage(any())).called(1);
      expect(storage.granted, isTrue);
    });

    testWidgets('consent on file: mic starts without the sheet', (
      tester,
    ) async {
      await setUpConsent(granted: true);
      await pumpRefinement(tester);
      expect(find.text(_title), findsNothing);
      verify(() => getCurrentUsage(any())).called(1);
    });
  });

  group('AiConsentSheet', () {
    Future<void> pumpSheet(
      WidgetTester tester, {
      String url = '',
      String locale = 'en',
    }) async {
      tester.view
        ..physicalSize = const Size(375, 667)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: AiConsentSheet(
                privacyPolicyUrl: url,
                onAgree: () {},
                onLater: () {},
              ),
            ),
          ),
          locale: locale,
        ),
      );
    }

    testWidgets('policy link only when the URL is set', (tester) async {
      await pumpSheet(tester);
      expect(find.text('Privacy policy'), findsNothing);

      await pumpSheet(tester, url: 'https://example.com/privacy');
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Privacy policy')).dx,
        tester.getTopLeft(find.textContaining('we send the recording')).dx,
        reason: 'link is flush with the text above it',
      );
    });

    testWidgets('title is a header; buttons meet the tap target', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSheet(tester, url: 'https://example.com/privacy');

      expect(
        tester.getSemantics(find.text(_title)),
        isSemantics(isHeader: true),
      );
      for (final button in [
        find.byType(AppGradientButton),
        find.widgetWithText(TextButton, 'Not now'),
        find.widgetWithText(TextButton, 'Privacy policy'),
      ]) {
        expect(
          tester.getSize(button).height,
          greaterThanOrEqualTo(AppTapTarget.minSize),
        );
      }
      semantics.dispose();
    });

    testWidgets('fits 375 wide in ru', (tester) async {
      await pumpSheet(tester, url: 'https://example.com/privacy', locale: 'ru');
      expect(find.text('Согласен'), findsOneWidget);
      expect(find.text('Не сейчас'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
