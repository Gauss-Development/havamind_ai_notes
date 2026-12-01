import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_palette.dart';

/// Design tokens that follow the active [ThemeData] (light/dark).
///
/// Colors come from [AppPalette] via [ObsidianUiTokens.fromPalette]; widgets
/// read them through `context.appTokens`.
@immutable
class ObsidianUiTokens extends ThemeExtension<ObsidianUiTokens> {
  const ObsidianUiTokens({
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceBright,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.primary,
    required this.primaryContainer,
    required this.secondary,
    required this.tertiary,
    required this.warning,
    required this.onWarning,
    required this.success,
    required this.onSuccess,
    required this.danger,
    required this.onDanger,
    required this.info,
    required this.onInfo,
    required this.favorite,
    required this.onFavorite,
    required this.outlineVariant,
    required this.onPrimaryButton,
    required this.primaryGradient,
    required this.accentGradient,
    required this.heroBackdropGradient,
  });

  // ── Radii ──────────────────────────────────────────────────────────────
  /// Tightest radius — pill chips, dense badges.
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  /// Hero card radius — sheets, large feature surfaces.
  static const double radiusXxl = 32;
  static const double radiusFull = 999;

  @Deprecated('Use radiusLg instead')
  static const double roundMd = radiusLg;
  @Deprecated('Use radiusXl instead')
  static const double roundXl = radiusXl;

  // ── Colors ─────────────────────────────────────────────────────────────
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceBright;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color primary;
  final Color primaryContainer;
  final Color secondary;

  /// Cyan accent — highlights, data viz, "fresh" surfaces.
  final Color tertiary;
  final Color warning;
  final Color onWarning;

  // ── Semantic ───────────────────────────────────────────────────────────
  /// Done, saved, positive deltas.
  final Color success;
  final Color onSuccess;

  /// Destructive actions and errors. Same as `colorScheme.error`.
  final Color danger;
  final Color onDanger;

  /// Neutral notices and hints.
  final Color info;
  final Color onInfo;

  /// Favorite heart and other "liked" marks.
  final Color favorite;
  final Color onFavorite;

  final Color outlineVariant;

  /// Text/icon on primary-colored buttons.
  final Color onPrimaryButton;

  // ── Gradients ──────────────────────────────────────────────────────────
  /// 135° indigo → violet. Primary brand gradient.
  final LinearGradient primaryGradient;

  /// 135° cyan → indigo. Accent CTAs and special chips.
  final LinearGradient accentGradient;

  /// Soft radial blob for hero backdrops (login, empty states).
  final RadialGradient heroBackdropGradient;

  Color ghostBorder([double opacity = 0.15]) =>
      outlineVariant.withValues(alpha: opacity);

  // ── Elevation presets ──────────────────────────────────────────────────
  /// 4dp — cards lifted off scroll.
  List<BoxShadow> get elevationMd => [
    BoxShadow(
      color: primary.withValues(alpha: 0.12),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  /// 12dp — sheets, prominent floating menus, with soft brand glow.
  List<BoxShadow> get elevationLg => [
    BoxShadow(
      color: primary.withValues(alpha: 0.14),
      blurRadius: 32,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: primary.withValues(alpha: 0.20),
      blurRadius: 24,
      offset: Offset.zero,
    ),
  ];

  /// Brand glow — primary CTA pressed/active state.
  List<BoxShadow> get vibrantGlow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.32),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // ── Presets ─────────────────────────────────────────────────────────────

  factory ObsidianUiTokens.fromPalette(AppPalette p) => ObsidianUiTokens(
    surface: p.surface,
    surfaceContainerLowest: p.surfaceContainerLowest,
    surfaceContainerLow: p.surfaceContainerLow,
    surfaceContainer: p.surfaceContainer,
    surfaceContainerHigh: p.surfaceContainerHigh,
    surfaceBright: p.surfaceBright,
    onSurface: p.onSurface,
    onSurfaceVariant: p.onSurfaceVariant,
    primary: p.primary,
    primaryContainer: p.primaryContainer,
    secondary: p.secondary,
    tertiary: p.tertiary,
    warning: p.warning,
    onWarning: p.onWarning,
    success: p.success,
    onSuccess: p.onSuccess,
    danger: p.danger,
    onDanger: p.onDanger,
    info: p.info,
    onInfo: p.onInfo,
    favorite: p.favorite,
    onFavorite: p.onFavorite,
    outlineVariant: p.outlineVariant,
    onPrimaryButton: p.onPrimary,
    primaryGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [p.primaryGradientStart, p.primaryGradientEnd],
    ),
    accentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [p.tertiary, p.primary],
    ),
    heroBackdropGradient: RadialGradient(
      center: const Alignment(-0.4, -0.6),
      radius: 1.2,
      colors: p.heroBlob,
      stops: const [0.0, 0.55, 1.0],
    ),
  );

  static final ObsidianUiTokens dark = ObsidianUiTokens.fromPalette(
    AppPalette.dark,
  );

  static final ObsidianUiTokens light = ObsidianUiTokens.fromPalette(
    AppPalette.light,
  );

  @override
  ObsidianUiTokens copyWith({
    Color? surface,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceBright,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? primary,
    Color? primaryContainer,
    Color? secondary,
    Color? tertiary,
    Color? warning,
    Color? onWarning,
    Color? success,
    Color? onSuccess,
    Color? danger,
    Color? onDanger,
    Color? info,
    Color? onInfo,
    Color? favorite,
    Color? onFavorite,
    Color? outlineVariant,
    Color? onPrimaryButton,
    LinearGradient? primaryGradient,
    LinearGradient? accentGradient,
    RadialGradient? heroBackdropGradient,
  }) {
    return ObsidianUiTokens(
      surface: surface ?? this.surface,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      secondary: secondary ?? this.secondary,
      tertiary: tertiary ?? this.tertiary,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      favorite: favorite ?? this.favorite,
      onFavorite: onFavorite ?? this.onFavorite,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      onPrimaryButton: onPrimaryButton ?? this.onPrimaryButton,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      accentGradient: accentGradient ?? this.accentGradient,
      heroBackdropGradient: heroBackdropGradient ?? this.heroBackdropGradient,
    );
  }

  @override
  ObsidianUiTokens lerp(ThemeExtension<ObsidianUiTokens>? other, double t) {
    if (other is! ObsidianUiTokens) return this;
    return ObsidianUiTokens(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainerLowest: Color.lerp(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
        t,
      )!,
      surfaceContainerLow: Color.lerp(
        surfaceContainerLow,
        other.surfaceContainerLow,
        t,
      )!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      )!,
      surfaceBright: Color.lerp(surfaceBright, other.surfaceBright, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      favorite: Color.lerp(favorite, other.favorite, t)!,
      onFavorite: Color.lerp(onFavorite, other.onFavorite, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      onPrimaryButton: Color.lerp(onPrimaryButton, other.onPrimaryButton, t)!,
      primaryGradient: LinearGradient.lerp(
        primaryGradient,
        other.primaryGradient,
        t,
      )!,
      accentGradient: LinearGradient.lerp(
        accentGradient,
        other.accentGradient,
        t,
      )!,
      heroBackdropGradient: RadialGradient.lerp(
        heroBackdropGradient,
        other.heroBackdropGradient,
        t,
      )!,
    );
  }
}

extension ObsidianUiTokensContext on BuildContext {
  ObsidianUiTokens get obsidian =>
      Theme.of(this).extension<ObsidianUiTokens>() ?? ObsidianUiTokens.dark;
}

/// Height of the dashboard bottom bar content (excluding safe area).
const double kObsidianNavBarHeight = 64;

/// System bottom inset (home indicator / gesture bar).
double appSystemBottomInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom;

/// Total height reserved above the physical screen bottom for the floating nav.
double appNavBarTotalHeight(BuildContext context) =>
    kObsidianNavBarHeight + appSystemBottomInset(context) + 8;

/// Extra space so scroll content and FABs clear the floating nav.
double obsidianFabBottomPadding(BuildContext context) =>
    appNavBarTotalHeight(context) + 12;

// ── Forward-looking aliases (Obsidian* → App*) ───────────────────────────
//
// Step-3 plan introduces neutral `App*` names for the design system. Both
// names live side-by-side during the migration so consumers can update
// incrementally without churn.

/// Design tokens. Prefer over [ObsidianUiTokens] in new code.
typedef AppTokens = ObsidianUiTokens;

extension AppTokensContext on BuildContext {
  /// Active design tokens for the current theme. Prefer over `obsidian`.
  AppTokens get appTokens => obsidian;
}

/// Tap-target sizing rules. Every interactive element must meet
/// [minSize] (48dp) — Material guideline + WCAG 2.5.5.
abstract final class AppTapTarget {
  /// Minimum width and height for any tappable surface.
  static const double minSize = 48;
}

/// Animation durations and curves. Pick by role, not by feel per widget.
abstract final class AppMotion {
  /// Hover/press feedback, icon swaps, small fades.
  static const Duration fast = Duration(milliseconds: 150);

  /// Selection indicators, expanding sections, most transitions.
  static const Duration normal = Duration(milliseconds: 250);

  /// Large surfaces: sheets, hero reveals.
  static const Duration slow = Duration(milliseconds: 350);

  /// Element moves between two on-screen states.
  static const Curve standard = Curves.easeInOutCubic;

  /// Element appears or arrives.
  static const Curve enter = Curves.easeOutCubic;

  /// Element leaves.
  static const Curve exit = Curves.easeInCubic;

  /// Playful overshoot for small selected marks (nav icon pop).
  static const Curve emphasized = Curves.easeOutBack;
}

/// Icon sizes.
abstract final class AppIconSize {
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 32;
}

/// Avatar diameters.
abstract final class AppAvatarSize {
  static const double sm = 32;
  static const double md = 40;

  /// Profile header.
  static const double lg = 96;
}

/// Floating bottom-nav metrics. Re-exported under the `App*` prefix.
const double kAppNavBarHeight = kObsidianNavBarHeight;

/// Extra padding for FABs so they clear the floating nav + home indicator.
double appFabBottomPadding(BuildContext context) =>
    obsidianFabBottomPadding(context);
