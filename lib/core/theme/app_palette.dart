import 'package:flutter/material.dart';

/// The only place raw brand colors live, for both themes.
///
/// [AppTokens] and the [ThemeData] built in `obsidian_theme.dart` read from
/// here; widgets read tokens, never the palette. Contrast targets (WCAG) are
/// pinned by `test/app_palette_contrast_test.dart`:
/// - card ([surfaceContainerLowest]) vs page ([surface]) ≥ 1.1;
/// - accent and semantic text on page, card and containers ≥ 4.5;
/// - every `on*` color on its pair ≥ 4.5.
@immutable
class AppPalette {
  const AppPalette({
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceBright,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.scrim,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.primaryGradientStart,
    required this.primaryGradientEnd,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.warning,
    required this.onWarning,
    required this.success,
    required this.onSuccess,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.info,
    required this.onInfo,
    required this.favorite,
    required this.onFavorite,
    required this.heroBlob,
  });

  // ── Surface ladder ────────────────────────────────────────────────────
  /// Page background.
  final Color surface;

  /// Cards and main containers.
  final Color surfaceContainerLowest;

  /// Inputs and blocks nested in a card.
  final Color surfaceContainerLow;
  final Color surfaceContainer;

  /// Pill tracks, selected and pressed states.
  final Color surfaceContainerHigh;

  /// Dialogs and other top-level floating surfaces.
  final Color surfaceBright;

  final Color onSurface;
  final Color onSurfaceVariant;

  /// Base for ghost borders and progress tracks. Never equal to a surface.
  final Color outlineVariant;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color scrim;

  // ── Brand ─────────────────────────────────────────────────────────────
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color primaryGradientStart;
  final Color primaryGradientEnd;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;

  // ── Semantic ──────────────────────────────────────────────────────────
  final Color warning;
  final Color onWarning;
  final Color success;
  final Color onSuccess;
  final Color danger;
  final Color onDanger;
  final Color dangerContainer;
  final Color onDangerContainer;
  final Color info;
  final Color onInfo;
  final Color favorite;
  final Color onFavorite;

  /// Radial hero backdrop stops: indigo → violet → transparent cyan.
  final List<Color> heroBlob;

  static const AppPalette dark = AppPalette(
    surface: Color(0xFF0B0E1A),
    surfaceContainerLowest: Color(0xFF171C33),
    surfaceContainerLow: Color(0xFF1E2441),
    surfaceContainer: Color(0xFF252C4D),
    surfaceContainerHigh: Color(0xFF2E365C),
    surfaceBright: Color(0xFF37406B),
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFF94A3B8),
    outlineVariant: Color(0xFF4A5687),
    inverseSurface: Color(0xFF37406B),
    onInverseSurface: Color(0xFFF8FAFC),
    scrim: Color(0x8A000000),
    primary: Color(0xFF818CF8),
    onPrimary: Color(0xFF0B0E1A),
    primaryContainer: Color(0xFF232168),
    onPrimaryContainer: Color(0xFFE0E7FF),
    primaryGradientStart: Color(0xFF818CF8),
    primaryGradientEnd: Color(0xFFC084FC),
    secondary: Color(0xFF2DD4BF),
    onSecondary: Color(0xFF002B27),
    secondaryContainer: Color(0xFF134E4A),
    onSecondaryContainer: Color(0xFFB2F5EA),
    tertiary: Color(0xFF22D3EE),
    onTertiary: Color(0xFF00363D),
    tertiaryContainer: Color(0xFF155E75),
    onTertiaryContainer: Color(0xFFA5F3FC),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF1C1507),
    success: Color(0xFF34D399),
    onSuccess: Color(0xFF052E1F),
    danger: Color(0xFFFCA5A5),
    onDanger: Color(0xFF450A0A),
    dangerContainer: Color(0xFF93000A),
    onDangerContainer: Color(0xFFFFDAD6),
    info: Color(0xFF22D3EE),
    onInfo: Color(0xFF00363D),
    favorite: Color(0xFFFB7185),
    onFavorite: Color(0xFF4C0519),
    heroBlob: [Color(0x66818CF8), Color(0x33C084FC), Color(0x0022D3EE)],
  );

  static const AppPalette light = AppPalette(
    surface: Color(0xFFF1F2F7),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEBEDF4),
    surfaceContainer: Color(0xFFE4E7F0),
    surfaceContainerHigh: Color(0xFFDCE0EB),
    surfaceBright: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF556072),
    outlineVariant: Color(0xFFC3C9D9),
    inverseSurface: Color(0xFF1E1B4B),
    onInverseSurface: Color(0xFFFFFFFF),
    scrim: Color(0x73000000),
    primary: Color(0xFF4338CA),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE0E7FF),
    onPrimaryContainer: Color(0xFF1E1B4B),
    primaryGradientStart: Color(0xFF4F46E5),
    primaryGradientEnd: Color(0xFF7C3AED),
    secondary: Color(0xFF0F726B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCCFBF1),
    onSecondaryContainer: Color(0xFF134E4A),
    tertiary: Color(0xFF0D6F8A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFCFFAFE),
    onTertiaryContainer: Color(0xFF155E75),
    warning: Color(0xFFA05107),
    onWarning: Color(0xFFFFFFFF),
    success: Color(0xFF047454),
    onSuccess: Color(0xFFFFFFFF),
    danger: Color(0xFFB91C1C),
    onDanger: Color(0xFFFFFFFF),
    dangerContainer: Color(0xFFFFDAD6),
    onDangerContainer: Color(0xFF410002),
    info: Color(0xFF0D6F8A),
    onInfo: Color(0xFFFFFFFF),
    favorite: Color(0xFFBE123C),
    onFavorite: Color(0xFFFFFFFF),
    heroBlob: [Color(0x33818CF8), Color(0x1FC084FC), Color(0x0022D3EE)],
  );
}
