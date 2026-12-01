import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_progress_ring.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/core/widgets/app_status_pill.dart';

/// Token-only themes: the widgets read colors from [AppTokens] and the
/// color scheme, so this covers light/dark without loading google_fonts.
final _themes = {
  'light': ThemeData(
    brightness: Brightness.light,
    extensions: const [AppTokens.light],
  ),
  'dark': ThemeData(
    brightness: Brightness.dark,
    extensions: const [AppTokens.dark],
  ),
};

Future<void> _pump(WidgetTester tester, ThemeData theme, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(body: Center(child: child)),
      ),
    );

/// No-Line Rule: none of these widgets may draw a border.
void _expectNoBorders(WidgetTester tester, Finder within) {
  final boxes = tester.widgetList<Container>(
    find.descendant(of: within, matching: find.byType(Container)),
  );
  for (final box in boxes) {
    final decoration = box.decoration;
    if (decoration is BoxDecoration) expect(decoration.border, isNull);
  }
}

void main() {
  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    group('$name theme', () {
      testWidgets('AppProgressRing shows its label and clamps the value', (
        tester,
      ) async {
        for (final value in [-0.5, 0.0, 0.6, 1.0, 1.7]) {
          await _pump(
            tester,
            theme,
            AppProgressRing(
              value: value,
              color: Colors.indigo,
              child: const Text('42'),
            ),
          );
          expect(find.text('42'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        expect(
          tester.getSize(find.byType(AppProgressRing)),
          const Size(76, 76),
        );
      });

      testWidgets('AppStatusPill renders every tone without a border', (
        tester,
      ) async {
        for (final tone in AppStatusPillTone.values) {
          await _pump(
            tester,
            theme,
            AppStatusPill(
              label: tone.name,
              tone: tone,
              icon: Icons.check_rounded,
            ),
          );
          expect(find.text(tone.name), findsOneWidget);
          expect(find.byIcon(Icons.check_rounded), findsOneWidget);
          _expectNoBorders(tester, find.byType(AppStatusPill));
        }
      });

      testWidgets('AppStatusPill error tone uses the scheme error color', (
        tester,
      ) async {
        await _pump(
          tester,
          theme,
          const AppStatusPill(label: 'Billing', tone: AppStatusPillTone.error),
        );
        final text = tester.widget<Text>(find.text('Billing'));
        expect(text.style?.color, theme.colorScheme.error);
      });

      testWidgets('AppBanner picks a default icon per tone', (tester) async {
        const icons = {
          AppBannerTone.info: Icons.info_outline_rounded,
          AppBannerTone.warning: Icons.warning_amber_rounded,
          AppBannerTone.error: Icons.error_outline_rounded,
        };
        for (final MapEntry(key: tone, value: icon) in icons.entries) {
          await _pump(tester, theme, AppBanner(text: 'msg', tone: tone));
          expect(find.byIcon(icon), findsOneWidget);
          _expectNoBorders(tester, find.byType(AppBanner));
        }
        await _pump(
          tester,
          theme,
          const AppBanner(text: 'msg', icon: Icons.star_outline_rounded),
        );
        expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
      });

      testWidgets('AppListRow taps, subtitle is optional', (tester) async {
        var taps = 0;
        await _pump(
          tester,
          theme,
          AppListRow(
            icon: Icons.settings_rounded,
            title: 'Manage',
            onTap: () => taps++,
          ),
        );
        expect(find.text('Manage'), findsOneWidget);
        expect(
          tester.getSize(find.byType(AppListRow)).height,
          greaterThanOrEqualTo(AppTapTarget.minSize),
        );
        await tester.tap(find.text('Manage'));
        expect(taps, 1);

        await _pump(
          tester,
          theme,
          AppListRow(
            icon: Icons.settings_rounded,
            title: 'Manage',
            subtitle: 'Cancel or update payment',
            onTap: () {},
          ),
        );
        expect(find.text('Cancel or update payment'), findsOneWidget);
      });

      testWidgets('AppSheetScaffold shows title and closes the sheet', (
        tester,
      ) async {
        await _pump(
          tester,
          theme,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => const AppSheetScaffold(
                  title: 'Details',
                  child: Text('body'),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('Details'), findsOneWidget);
        expect(find.text('body'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('body'), findsNothing);
      });

      testWidgets('AppSheetScaffold without title still has close', (
        tester,
      ) async {
        await _pump(
          tester,
          theme,
          const SizedBox(
            height: 300,
            child: AppSheetScaffold(child: Text('body')),
          ),
        );
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        expect(find.byType(Text), findsOneWidget);
      });
    });
  }
}
