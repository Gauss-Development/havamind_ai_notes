import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/dev/gallery_onboarding_quiz.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_intro_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_meeting_kinds_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_notes_habit_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Mimics the onboarding container: Scaffold, SafeArea and side padding.
Widget _app(
  Widget page, {
  ThemeData? theme,
  String locale = 'en',
  double textScale = 1,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: theme ?? buildAppTheme(),
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: child!,
  ),
  home: Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: page,
      ),
    ),
  ),
);

Iterable<double> _opacitiesAbove(WidgetTester tester, String text) => tester
    .widgetList<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
    )
    .map((o) => o.opacity);

AppGradientButton _continue(WidgetTester tester) =>
    tester.widget<AppGradientButton>(
      find.widgetWithText(AppGradientButton, 'Continue'),
    );

void main() {
  group('OnboardingIntroPage', () {
    testWidgets('Get started and Sign in fire their callbacks', (tester) async {
      var started = 0;
      var signedIn = 0;
      await tester.pumpWidget(
        _app(
          OnboardingIntroPage(
            onStart: () => started++,
            onSignIn: () => signedIn++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get started'));
      await tester.tap(find.text('Already have an account? Sign in'));

      expect(started, 1);
      expect(signedIn, 1);
    });

    testWidgets('animation starts hidden and ends on the notes card', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(OnboardingIntroPage(onStart: () {}, onSignIn: () {})),
      );

      expect(_opacitiesAbove(tester, 'Decisions'), contains(0.0));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pumpAndSettle();

      for (final row in ['Decisions', 'Tasks', 'Next steps']) {
        expect(_opacitiesAbove(tester, row), everyElement(1.0));
      }
    });

    testWidgets('reduce-motion shows the final frame at once', (tester) async {
      await tester.pumpWidget(
        _app(
          OnboardingIntroPage(onStart: () {}, onSignIn: () {}),
          reduceMotion: true,
        ),
      );

      expect(tester.binding.transientCallbackCount, 0);
      for (final row in ['Decisions', 'Tasks', 'Next steps']) {
        expect(_opacitiesAbove(tester, row), everyElement(1.0));
      }
    });
  });

  group('OnboardingMeetingKindsPage', () {
    testWidgets('Continue is disabled until something is picked', (
      tester,
    ) async {
      var next = 0;
      await tester.pumpWidget(
        _app(
          OnboardingMeetingKindsPage(
            selected: const {},
            onChanged: (_) {},
            onNext: () => next++,
          ),
        ),
      );

      expect(_continue(tester).onPressed, isNull);
      await tester.tap(find.text('Continue'));
      expect(next, 0);
    });

    testWidgets('Continue fires onNext once something is picked', (
      tester,
    ) async {
      var next = 0;
      await tester.pumpWidget(
        _app(
          OnboardingMeetingKindsPage(
            selected: const {OnboardingMeetingKind.clients},
            onChanged: (_) {},
            onNext: () => next++,
          ),
        ),
      );

      await tester.tap(find.text('Continue'));
      expect(next, 1);
    });

    testWidgets('tapping a tile adds it, tapping again removes it', (
      tester,
    ) async {
      final changes = <Set<OnboardingMeetingKind>>[];
      Widget page(Set<OnboardingMeetingKind> selected) => _app(
        OnboardingMeetingKindsPage(
          selected: selected,
          onChanged: changes.add,
          onNext: () {},
        ),
      );

      await tester.pumpWidget(page(const {OnboardingMeetingKind.standups}));
      await tester.tap(find.text('Pitches and investor meetings'));
      await tester.tap(find.text('Stand-ups and calls'));

      expect(changes, [
        {OnboardingMeetingKind.standups, OnboardingMeetingKind.pitches},
        <OnboardingMeetingKind>{},
      ]);
    });

    testWidgets('selected tiles are marked for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          OnboardingMeetingKindsPage(
            selected: const {OnboardingMeetingKind.oneOnOne},
            onChanged: (_) {},
            onNext: () {},
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('One-on-ones')),
        matchesSemantics(
          label: 'One-on-ones',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });
  });

  group('OnboardingNotesHabitPage', () {
    testWidgets('tap reports the habit and the selected one is checked', (
      tester,
    ) async {
      final picked = <NotesHabit>[];
      await tester.pumpWidget(
        _app(
          OnboardingNotesHabitPage(
            selected: NotesHabit.memory,
            onSelected: picked.add,
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      await tester.tap(find.text('In a notes app'));
      expect(picked, [NotesHabit.phoneNotes]);
    });
  });

  group('no overflow on 375×667', () {
    final pages = <String, Widget>{
      'intro': OnboardingIntroPage(onStart: () {}, onSignIn: () {}),
      'kinds': OnboardingMeetingKindsPage(
        selected: const {OnboardingMeetingKind.standups},
        onChanged: (_) {},
        onNext: () {},
      ),
      'habit': OnboardingNotesHabitPage(
        selected: NotesHabit.none,
        onSelected: (_) {},
      ),
    };

    for (final MapEntry(key: name, value: page) in pages.entries) {
      for (final (label, theme) in [
        ('dark', buildAppTheme()),
        ('light', buildAppLightTheme()),
      ]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('$name, $label, ru, text ×$scale', (tester) async {
            tester.view
              ..physicalSize = const Size(375, 667)
              ..devicePixelRatio = 1;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _app(page, theme: theme, locale: 'ru', textScale: scale),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });

  testWidgets('gallery section lays out and the quiz is clickable', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) =>
              ListView(children: onboardingQuizGallery(context)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Client meetings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Client meetings'));
    await tester.pumpAndSettle();
    expect(_continue(tester).onPressed, isNull);
    await tester.tap(find.text('Client meetings'));
    await tester.pump();
    expect(_continue(tester).onPressed, isNotNull);
  });
}
