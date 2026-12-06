import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sample/core/constants/store_links.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/meeting_note_view.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_demo_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:sample/l10n/generated/app_localizations_en.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ru');
  });

  /// The page on an iPhone SE screen inside a stand-in for the onboarding
  /// container (app bar for back + dots, outer padding).
  Future<void> pump(
    WidgetTester tester, {
    MeetingType type = MeetingType.workMeeting,
    NotesHabit? habit,
    VoidCallback? onNext,
    String locale = 'en',
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? buildAppLightTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: OnboardingDemoPage(
                type: type,
                habit: habit,
                onNext: onNext ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('headline follows the notes habit', () {
    for (final (habit, text) in [
      (NotesHabit.handwritten, 'No more writing and listening at once'),
      (NotesHabit.phoneNotes, 'Notes that write themselves'),
      (NotesHabit.memory, "Decisions and tasks won't slip your mind"),
      (NotesHabit.none, "Every meeting's outcome in one place"),
      (null, "Every meeting's outcome in one place"),
    ]) {
      testWidgets('$habit', (tester) async {
        await pump(tester, habit: habit);
        expect(find.text(text), findsOneWidget);
      });
    }
  });

  testWidgets('each type shows its own sample, other falls back to work', (
    tester,
  ) async {
    await pump(tester, type: MeetingType.clientMeeting);
    expect(find.text('Sample notes'), findsOneWidget);
    expect(find.text('Client meeting'), findsOneWidget);
    expect(find.text('Discovery call: delivery tracking'), findsOneWidget);

    await pump(tester, type: MeetingType.pitch);
    expect(find.text('Pitch'), findsOneWidget);
    expect(find.text('Seed pitch to an angel investor'), findsOneWidget);

    await pump(tester, type: MeetingType.other);
    expect(find.text('Work meeting'), findsOneWidget);
    expect(find.text('Weekly product sync'), findsOneWidget);
  });

  testWidgets('ru: Russian sample and labels', (tester) async {
    await pump(tester, locale: 'ru');
    expect(find.text('Пример конспекта'), findsOneWidget);
    expect(find.text('Рабочая встреча'), findsOneWidget);
    expect(find.text('Еженедельная планёрка по продукту'), findsOneWidget);
    expect(find.text('Хочу так же'), findsOneWidget);
  });

  testWidgets('view only: no rename pencil, no type picker', (tester) async {
    await pump(tester);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
  });

  testWidgets('CTA calls onNext', (tester) async {
    var calls = 0;
    await pump(tester, onNext: () => calls++);
    await tester.tap(find.text('I want this'));
    expect(calls, 1);
  });

  testWidgets('share hands the formatter text to the share sheet', (
    tester,
  ) async {
    String? shared;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/share'),
      (call) async {
        if (call.method == 'share') {
          shared = (call.arguments as Map)['text'] as String?;
        }
        return 'dev.fluttercommunity.plus/share/unavailable';
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/share'),
        null,
      ),
    );
    await pump(tester, type: MeetingType.clientMeeting);

    await tester.tap(find.text('Share'));
    await tester.pump();

    final view = tester.widget<MeetingNoteView>(find.byType(MeetingNoteView));
    expect(
      shared,
      MeetingShareFormatter.format(
        note: view.note,
        summary: view.summary,
        l10n: AppLocalizationsEn(),
        storeUrl: kPlayStoreUrl,
      ),
    );
    expect(shared, startsWith('Discovery call: delivery tracking\n'));
    expect(shared, contains('PAINS AND NEEDS\n• '));
    // Tests run as Android: the demo passes the Play link.
    expect(shared, endsWith('\n\nSummary made with Hava Mind\n$kPlayStoreUrl'));
  });

  group('no overflow on 375×667', () {
    for (final locale in ['en', 'ru']) {
      for (final (name, theme) in [
        ('light', buildAppLightTheme()),
        ('dark', buildAppTheme()),
      ]) {
        testWidgets('$locale $name', (tester) async {
          for (final type in [
            MeetingType.workMeeting,
            MeetingType.clientMeeting,
            MeetingType.pitch,
          ]) {
            await pump(
              tester,
              type: type,
              habit: NotesHabit.handwritten,
              locale: locale,
              theme: theme,
            );
            // Scroll through the whole note; CTA stays on screen.
            await tester.drag(find.byType(ListView), const Offset(0, -3000));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(
              tester.getRect(find.byType(AppGradientButton)).bottom,
              lessThanOrEqualTo(667),
            );
          }
        });
      }
    }
  });
}
