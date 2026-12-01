import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/app_palette.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (name, p) in [
    ('dark', AppPalette.dark),
    ('light', AppPalette.light),
  ]) {
    group('$name palette', () {
      final surfaces = {
        'surface': p.surface,
        'lowest': p.surfaceContainerLowest,
        'low': p.surfaceContainerLow,
        'container': p.surfaceContainer,
        'high': p.surfaceContainerHigh,
        'bright': p.surfaceBright,
      };

      test('card stands off the page by at least 1.1:1', () {
        expect(
          _contrast(p.surfaceContainerLowest, p.surface),
          greaterThanOrEqualTo(1.1),
        );
      });

      test('outlineVariant is not any surface', () {
        expect(surfaces.values, isNot(contains(p.outlineVariant)));
      });

      test('text colors read AA on page, card, low and container', () {
        final texts = {
          'onSurface': p.onSurface,
          'onSurfaceVariant': p.onSurfaceVariant,
          'primary': p.primary,
          'secondary': p.secondary,
          'tertiary': p.tertiary,
          'warning': p.warning,
          'success': p.success,
          'danger': p.danger,
          'info': p.info,
          'favorite': p.favorite,
        };
        for (final fg in texts.entries) {
          for (final bg in ['surface', 'lowest', 'low', 'container']) {
            expect(
              _contrast(fg.value, surfaces[bg]!),
              greaterThanOrEqualTo(4.5),
              reason: '${fg.key} on $bg',
            );
          }
        }
      });

      test('every on-color reads AA on its pair', () {
        final pairs = {
          'onPrimary/primary': (p.onPrimary, p.primary),
          'onPrimary/gradientStart': (p.onPrimary, p.primaryGradientStart),
          'onPrimary/gradientEnd': (p.onPrimary, p.primaryGradientEnd),
          'primary/primaryContainer': (p.primary, p.primaryContainer),
          'onPrimaryContainer': (p.onPrimaryContainer, p.primaryContainer),
          'onSecondary': (p.onSecondary, p.secondary),
          'onSecondaryContainer': (
            p.onSecondaryContainer,
            p.secondaryContainer,
          ),
          'onTertiary': (p.onTertiary, p.tertiary),
          'onTertiaryContainer': (p.onTertiaryContainer, p.tertiaryContainer),
          'onWarning': (p.onWarning, p.warning),
          'onSuccess': (p.onSuccess, p.success),
          'onDanger': (p.onDanger, p.danger),
          'onDangerContainer': (p.onDangerContainer, p.dangerContainer),
          'onInfo': (p.onInfo, p.info),
          'onFavorite': (p.onFavorite, p.favorite),
          'onInverseSurface': (p.onInverseSurface, p.inverseSurface),
        };
        for (final pair in pairs.entries) {
          expect(
            _contrast(pair.value.$1, pair.value.$2),
            greaterThanOrEqualTo(4.5),
            reason: pair.key,
          );
        }
      });
    });
  }

  for (final (name, theme) in [
    ('light', buildObsidianLightTheme()),
    ('dark', buildObsidianTheme()),
  ]) {
    testWidgets('$name: AppCard stands off the page by at least 1.1:1', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: AppCard(child: Text('card'))),
        ),
      );

      final card = tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(AppCard),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
      expect(
        _contrast(card, theme.extension<AppTokens>()!.surface),
        greaterThanOrEqualTo(1.1),
      );
    });
  }

  test('Manrope ships in the bundle; every theme style uses a bundled weight '
      '(no runtime font fetching)', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final manrope =
        manifest.firstWhere((f) => f['family'] == kAppFontFamily) as Map;
    final weights = {
      for (final f in manrope['fonts'] as List) (f['weight'] as int?) ?? 400,
    };
    expect(weights, containsAll(<int>[400, 500, 600, 700, 800]));

    for (final theme in [buildObsidianTheme(), buildObsidianLightTheme()]) {
      final t = theme.textTheme;
      final styles = [
        t.displayLarge, t.displayMedium, t.displaySmall, //
        t.headlineLarge, t.headlineMedium, t.headlineSmall,
        t.titleLarge, t.titleMedium, t.titleSmall,
        t.bodyLarge, t.bodyMedium, t.bodySmall,
        t.labelLarge, t.labelMedium, t.labelSmall,
        t.eyebrow, t.timer,
      ];
      for (final style in styles) {
        expect(style!.fontFamily, kAppFontFamily, reason: style.debugLabel);
        expect(weights, contains(style.fontWeight!.value));
      }
    }
  });
}
