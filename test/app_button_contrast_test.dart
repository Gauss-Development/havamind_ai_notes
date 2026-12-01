import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/obsidian_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  Future<void> pump(WidgetTester tester, ThemeData theme, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Color surfaceOf(WidgetTester tester, Finder owner) => tester
      .widget<Material>(
        find.descendant(of: owner, matching: find.byType(Material)).first,
      )
      .color!;

  Color textColor(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

  for (final (name, theme) in [
    ('light', buildObsidianLightTheme()),
    ('dark', buildObsidianTheme()),
  ]) {
    testWidgets('$name: FilledButton text reads AA on its fill', (
      tester,
    ) async {
      await pump(
        tester,
        theme,
        FilledButton(onPressed: () {}, child: const Text('Go')),
      );

      final fill = surfaceOf(tester, find.byType(FilledButton));
      expect(fill, theme.colorScheme.primary);
      expect(
        _contrast(textColor(tester, 'Go'), fill),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('$name: FilledButton.tonal text reads AA on its fill', (
      tester,
    ) async {
      await pump(
        tester,
        theme,
        FilledButton.tonal(onPressed: () {}, child: const Text('Go')),
      );

      final fill = surfaceOf(tester, find.byType(FilledButton));
      expect(fill, theme.colorScheme.secondaryContainer);
      expect(textColor(tester, 'Go'), theme.colorScheme.onSecondaryContainer);
      expect(
        _contrast(textColor(tester, 'Go'), fill),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
