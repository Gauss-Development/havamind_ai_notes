import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/onboarding/data/onboarding_storage.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/pages/onboarding_flow_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/first_recording_launcher.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_demo_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_first_recording_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_intro_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_meeting_kinds_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_notes_habit_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<OnboardingStorage> _storage([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return OnboardingStorage(await SharedPreferences.getInstance());
}

Widget _app(Widget home) => MaterialApp(
  theme: buildAppLightTheme(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// Stands in for LoginPage: a text field whose state must survive rebuilds.
class _FakeLogin extends StatelessWidget {
  const _FakeLogin(this.generation);

  final int generation;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextField(
        key: const Key('email'),
        decoration: InputDecoration(hintText: 'gen $generation'),
      ),
    ),
  );
}

T _page<T extends Widget>(WidgetTester tester) =>
    tester.widget<T>(find.byType(T));

void main() {
  group('OnboardingStorage', () {
    test('fresh install: not seen, no recording offer', () async {
      final s = await _storage();
      expect(s.seen, isFalse);
      expect(s.takeFirstRecordingOffer(), isFalse);
    });

    test('finish via demo offers the recording exactly once', () async {
      final s = await _storage();
      await s.finish(offerFirstRecording: true);
      expect(s.seen, isTrue);
      expect(s.takeFirstRecordingOffer(), isTrue);
      expect(s.takeFirstRecordingOffer(), isFalse);
    });

    test('finish via sign-in link offers nothing', () async {
      final s = await _storage();
      await s.finish(offerFirstRecording: false);
      expect(s.seen, isTrue);
      expect(s.takeFirstRecordingOffer(), isFalse);
    });
  });

  group('OnboardingFlowPage', () {
    testWidgets(
      'full path: intro → quiz → demo of the first picked kind → login',
      (tester) async {
        final s = await _storage();
        await tester.pumpWidget(
          _app(OnboardingFlowPage(storage: s, loginPage: const _FakeLogin(0))),
        );
        await tester.pumpAndSettle();

        _page<OnboardingIntroPage>(tester).onStart();
        await tester.pumpAndSettle();
        _page<OnboardingMeetingKindsPage>(tester).onChanged({
          OnboardingMeetingKind.pitches,
          OnboardingMeetingKind.clients,
        });
        await tester.pump();
        expect(
          _page<OnboardingMeetingKindsPage>(tester).selected,
          hasLength(2),
        );
        _page<OnboardingMeetingKindsPage>(tester).onNext();
        await tester.pumpAndSettle();

        _page<OnboardingNotesHabitPage>(tester).onSelected(NotesHabit.memory);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();

        final demo = _page<OnboardingDemoPage>(tester);
        expect(
          demo.type,
          MeetingType.clientMeeting,
          reason: 'clients comes before pitches in the question',
        );
        expect(demo.habit, NotesHabit.memory);
        expect(s.seen, isFalse);

        demo.onNext();
        await tester.pumpAndSettle();
        expect(find.byType(_FakeLogin), findsOneWidget);
        expect(s.seen, isTrue);

        // Back from login returns to the demo, answers intact.
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(
          _page<OnboardingDemoPage>(tester).type,
          MeetingType.clientMeeting,
        );
        expect(s.takeFirstRecordingOffer(), isTrue);
      },
    );

    testWidgets('no kind picked: demo falls back to a work meeting', (
      tester,
    ) async {
      final s = await _storage();
      await tester.pumpWidget(
        _app(OnboardingFlowPage(storage: s, loginPage: const _FakeLogin(0))),
      );
      await tester.pumpAndSettle();
      _page<OnboardingIntroPage>(tester).onStart();
      await tester.pumpAndSettle();
      _page<OnboardingMeetingKindsPage>(tester).onNext();
      await tester.pumpAndSettle();
      _page<OnboardingNotesHabitPage>(tester).onSelected(NotesHabit.none);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_page<OnboardingDemoPage>(tester).type, MeetingType.workMeeting);
    });

    testWidgets(
      'sign-in link: straight to login, no recording offer, back to intro',
      (tester) async {
        final s = await _storage();
        await tester.pumpWidget(
          _app(OnboardingFlowPage(storage: s, loginPage: const _FakeLogin(0))),
        );
        await tester.pumpAndSettle();
        _page<OnboardingIntroPage>(tester).onSignIn();
        await tester.pumpAndSettle();
        expect(find.byType(_FakeLogin), findsOneWidget);
        expect(s.seen, isTrue);
        expect(s.takeFirstRecordingOffer(), isFalse);

        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingIntroPage), findsOneWidget);
      },
    );

    testWidgets('system back walks the steps back', (tester) async {
      final s = await _storage();
      await tester.pumpWidget(
        _app(OnboardingFlowPage(storage: s, loginPage: const _FakeLogin(0))),
      );
      await tester.pumpAndSettle();
      _page<OnboardingIntroPage>(tester).onStart();
      await tester.pumpAndSettle();
      _page<OnboardingMeetingKindsPage>(tester).onNext();
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingNotesHabitPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingMeetingKindsPage), findsOneWidget);
    });

    testWidgets('seen before: login only, without a back button', (
      tester,
    ) async {
      final s = await _storage({'onboarding.seen': true});
      await tester.pumpWidget(
        _app(OnboardingFlowPage(storage: s, loginPage: const _FakeLogin(0))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(_FakeLogin), findsOneWidget);
      expect(find.byType(OnboardingIntroPage), findsNothing);
      expect(find.byTooltip('Back'), findsNothing);
    });

    testWidgets('auth rebuilds keep what the user typed on login', (
      tester,
    ) async {
      final s = await _storage({'onboarding.seen': true});
      var generation = 0;
      late StateSetter rebuild;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return OnboardingFlowPage(
                storage: s,
                loginPage: _FakeLogin(generation),
              );
            },
          ),
        ),
      );
      await tester.enterText(find.byKey(const Key('email')), 'a@b.co');
      rebuild(() => generation++); // e.g. isSubmitting flips
      await tester.pumpAndSettle();
      expect(find.text('a@b.co'), findsOneWidget);
      expect(find.text('gen 1'), findsOneWidget, reason: 'the new login widget was applied');
    });
  });

  group('FirstRecordingLauncher', () {
    testWidgets('no offer: shows only the dashboard', (tester) async {
      final s = await _storage();
      await tester.pumpWidget(
        _app(
          FirstRecordingLauncher(storage: s, child: const Text('dashboard')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingFirstRecordingPage), findsNothing);
    });

    testWidgets('offer: prep screen once, "Later" returns to the dashboard', (
      tester,
    ) async {
      final s = await _storage({'onboarding.firstRecordingPending': true});
      await tester.pumpWidget(
        _app(
          FirstRecordingLauncher(storage: s, child: const Text('dashboard')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingFirstRecordingPage), findsOneWidget);
      expect(
        s.takeFirstRecordingOffer(),
        isFalse,
        reason: 'offer is consumed when shown',
      );

      _page<OnboardingFirstRecordingPage>(tester).onLater();
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingFirstRecordingPage), findsNothing);
      expect(find.text('dashboard'), findsOneWidget);
    });
  });
}
