import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';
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

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getCurrentUsage = _MockGetCurrentUsage();
    getIt
      ..registerFactory<AudioRecordingService>(() {
        final service = _MockRecordingService();
        when(
          () => service.amplitudeLevels(),
        ).thenAnswer((_) => const Stream.empty());
        return service;
      })
      ..registerFactory<ProcessLocalAudioNoteUseCase>(
        _MockProcessLocalAudioNote.new,
      )
      ..registerFactory<GetCurrentUsageUseCase>(() => getCurrentUsage);
  });

  tearDown(getIt.reset);

  Future<void> pumpWithMinutesLeft(WidgetTester tester, int minutes) async {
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
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RecordingPage(),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('free user with 45 min left sees 45, not 90', (tester) async {
    await pumpWithMinutesLeft(tester, 45);
    expect(find.text('Max 45 minutes'), findsOneWidget);
    expect(find.text('Max 90 minutes'), findsNothing);
  });
  // Zero quota (paywall + no "Max 0") is covered in recording_bloc_test:
  // the paywall sheet needs the app-level SubscriptionCubit.
}
