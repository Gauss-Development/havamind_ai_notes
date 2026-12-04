import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/note_share_menu.dart';
import 'package:sample/features/audio_notes/presentation/widgets/plan_export_sheet.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_demo_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// iPad shows the share sheet as a popover and share_plus fails there without
/// `sharePositionOrigin`. Every share entry point must anchor it to the
/// button that was tapped.
void main() {
  const channel = MethodChannel('dev.fluttercommunity.plus/share');

  setUpAll(() => initializeDateFormatting('en'));

  /// Records the arguments of every share call.
  List<Map<Object?, Object?>> captureShares(WidgetTester tester) {
    final calls = <Map<Object?, Object?>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'share') calls.add(call.arguments as Map);
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    return calls;
  }

  Rect originOf(Map<Object?, Object?> args) => Rect.fromLTWH(
    args['originX']! as double,
    args['originY']! as double,
    args['originWidth']! as double,
    args['originHeight']! as double,
  );

  void expectAnchoredTo(
    WidgetTester tester,
    List<Map<Object?, Object?>> calls,
    Finder button,
  ) {
    expect(calls, hasLength(1));
    final origin = originOf(calls.single);
    expect(origin.isEmpty, isFalse);
    expect(origin, tester.getRect(button));
  }

  Widget app(Widget home) => MaterialApp(
    theme: buildAppLightTheme(),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  testWidgets('note share menu anchors to its app bar icon', (tester) async {
    final calls = captureShares(tester);
    await tester.pumpWidget(
      app(
        Scaffold(
          appBar: AppBar(actions: [NoteShareMenu(text: () => 'note')]),
        ),
      ),
    );

    await tester.tap(find.byType(NoteShareMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    expectAnchoredTo(tester, calls, find.byType(NoteShareMenu));
    expect(calls.single['text'], 'note');
  });

  testWidgets('plan export sheet anchors to the tapped row button', (
    tester,
  ) async {
    final calls = captureShares(tester);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPlanExportSheet(
                context: context,
                analysis: StartupAnalysis(
                  id: 'a',
                  audioNoteId: 'n',
                  userId: 'u',
                  startupTitle: 'Acme',
                  createdAt: DateTime(2026),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final second = find
        .ancestor(
          of: find.byIcon(Icons.share_rounded),
          matching: find.byType(IconButton),
        )
        .at(1);
    await tester.tap(second);
    await tester.pump();

    expectAnchoredTo(tester, calls, second);
  });

  testWidgets('onboarding demo anchors to its Share button', (tester) async {
    final calls = captureShares(tester);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: OnboardingDemoPage(
            type: MeetingType.workMeeting,
            onNext: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    final button = find.ancestor(
      of: find.text('Share'),
      matching: find.byWidgetPredicate((w) => w is TextButton),
    );
    await tester.tap(button);
    await tester.pump();

    expectAnchoredTo(tester, calls, button);
  });
}
