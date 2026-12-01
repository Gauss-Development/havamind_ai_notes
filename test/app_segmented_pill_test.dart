import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_segmented_pill.dart';
import 'package:sample/core/widgets/obsidian_floating_nav_bar.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required ThemeData theme,
    required String selected,
    required ValueChanged<String> onChanged,
    bool enabled = true,
    bool icons = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: AppSegmentedPill<String>(
                selected: selected,
                enabled: enabled,
                onChanged: onChanged,
                segmentWidth: icons ? AppTapTarget.minSize : null,
                height: icons ? AppTapTarget.minSize : 56,
                segments: [
                  AppPillSegment(
                    value: 'a',
                    label: 'Alpha',
                    icon: icons ? Icons.light_mode_outlined : null,
                  ),
                  AppPillSegment(
                    value: 'b',
                    label: 'Beta',
                    icon: icons ? Icons.dark_mode_outlined : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final (name, theme) in [
    ('light', buildObsidianLightTheme()),
    ('dark', buildObsidianTheme()),
  ]) {
    testWidgets('$name: tapping another segment reports its value', (
      tester,
    ) async {
      final taps = <String>[];
      await pump(tester, theme: theme, selected: 'a', onChanged: taps.add);

      await tester.tap(find.text('Beta'));
      await tester.tap(find.text('Alpha')); // already selected: no callback
      expect(taps, ['b']);
    });
  }

  testWidgets('disabled pill ignores taps', (tester) async {
    final taps = <String>[];
    await pump(
      tester,
      theme: buildObsidianTheme(),
      selected: 'a',
      onChanged: taps.add,
      enabled: false,
    );

    await tester.tap(find.text('Beta'));
    expect(taps, isEmpty);
  });

  testWidgets('disabled pill fades to half opacity, enabled stays opaque', (
    tester,
  ) async {
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(AppSegmentedPill<String>),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;

    await pump(
      tester,
      theme: buildObsidianTheme(),
      selected: 'a',
      onChanged: (_) {},
      enabled: false,
    );
    expect(opacity(), 0.5);

    await pump(
      tester,
      theme: buildObsidianTheme(),
      selected: 'a',
      onChanged: (_) {},
    );
    expect(opacity(), 1);
  });

  testWidgets('nav bar shows a visible label on every tab', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildObsidianLightTheme(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: AppFloatingNavBar(
              currentIndex: index,
              onTap: (i) => setState(() => index = i),
              items: const [
                AppNavItem(
                  icon: Icons.description_outlined,
                  activeIcon: Icons.description_rounded,
                  label: 'Meetings',
                ),
                AppNavItem(
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: 'Favorites',
                ),
                AppNavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    for (final label in ['Meetings', 'Favorites', 'Profile']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(index, 2);
  });

  testWidgets('icon segments are 48dp targets labelled for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final taps = <String>[];
    await pump(
      tester,
      theme: buildObsidianLightTheme(),
      selected: 'b',
      onChanged: taps.add,
      icons: true,
    );

    final alpha = find.bySemanticsLabel('Alpha');
    expect(tester.getSize(alpha).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(alpha).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Beta')),
      matchesSemantics(
        label: 'Beta',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(alpha);
    expect(taps, ['a']);
    handle.dispose();
  });
}
