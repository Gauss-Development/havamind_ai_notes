import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/widgets/app_list_row.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget row) => tester.pumpWidget(
    MaterialApp(
      theme: buildObsidianTheme(),
      home: Scaffold(body: row),
    ),
  );

  testWidgets('trailing replaces the chevron', (tester) async {
    await pump(
      tester,
      AppListRow(
        icon: Icons.description_outlined,
        title: 'Privacy',
        trailing: const Icon(Icons.open_in_new_rounded),
        onTap: () {},
      ),
    );

    expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('without onTap the row is static: no ripple, no chevron', (
    tester,
  ) async {
    await pump(
      tester,
      const AppListRow(icon: Icons.palette_rounded, title: 'Appearance'),
    );

    expect(find.byType(InkWell), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('with onTap the row ripples, shows a chevron and taps', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      AppListRow(
        icon: Icons.gavel_outlined,
        title: 'Terms',
        onTap: () => taps++,
      ),
    );

    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('Terms'));
    expect(taps, 1);
  });
}
