import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_first_recording_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

void main() {
  var recorded = 0;
  var later = 0;

  setUp(() {
    recorded = 0;
    later = 0;
  });

  Future<void> pumpPage(WidgetTester tester, {String locale = 'en'}) async {
    // iPhone SE (2nd/3rd gen): the smallest screen we support.
    tester.view
      ..physicalSize = const Size(375, 667)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingFirstRecordingPage(
          onRecord: () => recorded++,
          onLater: () => later++,
        ),
      ),
    );
  }

  testWidgets('Record calls onRecord only', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Record'));
    expect((recorded, later), (1, 0));
  });

  testWidgets('Later calls onLater only', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Later'));
    expect((recorded, later), (0, 1));
  });

  testWidgets('explains mic, screen-off recording and call pauses', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('Try it yourself'), findsOneWidget);
    expect(
      find.text('We\'ll ask for microphone access, used only for recording'),
      findsOneWidget,
    );
    expect(
      find.text('Recording keeps going with the screen off'),
      findsOneWidget,
    );
    expect(find.text('A phone call pauses the recording'), findsOneWidget);
  });

  for (final locale in ['en', 'ru']) {
    testWidgets('fits 375×667 without overflow ($locale)', (tester) async {
      await pumpPage(tester, locale: locale);
      expect(tester.takeException(), isNull);
      // Both actions stay pinned on screen, not scrolled away.
      final l10n = AppLocalizations.of(
        tester.element(find.byType(OnboardingFirstRecordingPage)),
      )!;
      for (final label in [l10n.onbRecRecord, l10n.onbRecLater]) {
        expect(tester.getRect(find.text(label)).bottom, lessThan(667));
      }
    });
  }
}
