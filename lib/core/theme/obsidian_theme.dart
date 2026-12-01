import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_palette.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';

/// Font family bundled in `assets/fonts` and declared in `pubspec.yaml`.
const kAppFontFamily = 'Manrope';

/// "Obsidian Bold" Manrope expressive type scale.
///
/// Pushes Manrope's weight contrast (400 → 700 → 800) and tightens
/// tracking on display/headline so hero numerals and section titles read as
/// confidently bold. Body keeps a calm 400 for legibility.
TextTheme _buildTextTheme({
  required Color onSurface,
  required Color onSurfaceVariant,
}) {
  final m = ThemeData.light().textTheme.apply(fontFamily: kAppFontFamily);

  return m.copyWith(
    // ── Display — hero numerals, marquee text ────────────────────────────
    displayLarge: m.displayLarge?.copyWith(
      fontSize: 56,
      height: 1.05,
      letterSpacing: -1.6,
      // Manrope tops out at 800.
      fontWeight: FontWeight.w800,
      color: onSurface,
    ),
    displayMedium: m.displayMedium?.copyWith(
      fontSize: 44,
      height: 1.1,
      letterSpacing: -1.2,
      fontWeight: FontWeight.w800,
      color: onSurface,
    ),
    displaySmall: m.displaySmall?.copyWith(
      fontSize: 36,
      height: 1.15,
      letterSpacing: -1.0,
      fontWeight: FontWeight.w800,
      color: onSurface,
    ),
    // ── Headline — page + section ────────────────────────────────────────
    headlineLarge: m.headlineLarge?.copyWith(
      fontSize: 28,
      height: 1.2,
      letterSpacing: -0.6,
      fontWeight: FontWeight.w800,
      color: onSurface,
    ),
    headlineMedium: m.headlineMedium?.copyWith(
      fontSize: 22,
      height: 1.25,
      letterSpacing: -0.4,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    headlineSmall: m.headlineSmall?.copyWith(
      fontSize: 18,
      height: 1.3,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    // ── Title — sheet/card/dialog headings ───────────────────────────────
    titleLarge: m.titleLarge?.copyWith(
      fontSize: 18,
      height: 1.3,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    titleMedium: m.titleMedium?.copyWith(
      fontSize: 16,
      height: 1.35,
      letterSpacing: -0.1,
      fontWeight: FontWeight.w600,
      color: onSurface,
    ),
    titleSmall: m.titleSmall?.copyWith(
      fontSize: 14,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
      color: onSurface,
    ),
    // ── Body — long-form reading ─────────────────────────────────────────
    bodyLarge: m.bodyLarge?.copyWith(
      fontSize: 16,
      height: 1.5,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: onSurface,
    ),
    bodyMedium: m.bodyMedium?.copyWith(
      fontSize: 14,
      height: 1.5,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: onSurface,
    ),
    bodySmall: m.bodySmall?.copyWith(
      fontSize: 13,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: onSurfaceVariant,
    ),
    // ── Label — buttons, tabs, micro CAPS ────────────────────────────────
    labelLarge: m.labelLarge?.copyWith(
      fontSize: 14,
      height: 1.2,
      letterSpacing: 0.2,
      fontWeight: FontWeight.w700,
      color: onSurface,
    ),
    labelMedium: m.labelMedium?.copyWith(
      fontSize: 12,
      height: 1.2,
      letterSpacing: 0.6,
      fontWeight: FontWeight.w700,
      color: onSurfaceVariant,
    ),
    labelSmall: m.labelSmall?.copyWith(
      fontSize: 11,
      height: 1.2,
      letterSpacing: 0.8,
      fontWeight: FontWeight.w700,
      color: onSurfaceVariant,
    ),
  );
}

const _kCardRadius = ObsidianUiTokens.radiusXl;
const _kInputRadius = ObsidianUiTokens.radiusXl;
const _kGhost = 0.15;

ThemeData _buildTheme({
  required AppPalette palette,
  required ObsidianUiTokens tokens,
  required Brightness brightness,
}) {
  final p = palette;
  final isDark = brightness == Brightness.dark;
  final textTheme = _buildTextTheme(
    onSurface: tokens.onSurface,
    onSurfaceVariant: tokens.onSurfaceVariant,
  );

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    primaryContainer: p.primaryContainer,
    onPrimaryContainer: p.onPrimaryContainer,
    secondary: p.secondary,
    onSecondary: p.onSecondary,
    secondaryContainer: p.secondaryContainer,
    onSecondaryContainer: p.onSecondaryContainer,
    tertiary: p.tertiary,
    onTertiary: p.onTertiary,
    tertiaryContainer: p.tertiaryContainer,
    onTertiaryContainer: p.onTertiaryContainer,
    error: p.danger,
    onError: p.onDanger,
    errorContainer: p.dangerContainer,
    onErrorContainer: p.onDangerContainer,
    surface: p.surface,
    onSurface: p.onSurface,
    surfaceContainerHighest: p.surfaceContainerHigh,
    surfaceContainerHigh: p.surfaceContainerHigh,
    surfaceContainer: p.surfaceContainer,
    surfaceContainerLow: p.surfaceContainerLow,
    surfaceContainerLowest: p.surfaceContainerLowest,
    surfaceBright: p.surfaceBright,
    onSurfaceVariant: p.onSurfaceVariant,
    outline: tokens.ghostBorder(_kGhost),
    outlineVariant: tokens.ghostBorder(_kGhost),
    shadow: p.primary.withValues(alpha: isDark ? 0.20 : 0.08),
    scrim: p.scrim,
    inverseSurface: p.inverseSurface,
    onInverseSurface: p.onInverseSurface,
    inversePrimary: p.primaryContainer,
    surfaceTint: Colors.transparent,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: kAppFontFamily,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: tokens.surface,
    textTheme: textTheme,
    splashFactory: InkRipple.splashFactory,
    extensions: [tokens],
    dividerTheme: DividerThemeData(
      color: tokens.ghostBorder(0.08),
      thickness: 0,
      space: 0,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      foregroundColor: tokens.onSurface,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: tokens.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_kCardRadius),
      ),
      margin: EdgeInsets.zero,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.surfaceBright.withValues(
        alpha: isDark ? 0.92 : 0.98,
      ),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusLg),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: tokens.surfaceContainer,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.onSurface),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      // No foregroundColor here: it would also paint FilledButton.tonal,
      // which must keep onSecondaryContainer. Filled gets onPrimary.
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, AppTapTarget.minSize),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.onSurface,
        minimumSize: const Size(0, AppTapTarget.minSize),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: BorderSide(color: tokens.ghostBorder(_kGhost)),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: tokens.secondary,
        minimumSize: const Size(0, AppTapTarget.minSize),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_kInputRadius),
        borderSide: BorderSide(color: tokens.ghostBorder(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_kInputRadius),
        borderSide: BorderSide(color: tokens.ghostBorder(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_kInputRadius),
        borderSide: BorderSide(
          color: tokens.primary.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      labelStyle: textTheme.bodyLarge,
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        final base = textTheme.bodySmall!;
        if (states.contains(WidgetState.focused)) {
          return base.copyWith(color: tokens.primary);
        }
        return base;
      }),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: tokens.primary,
      unselectedLabelColor: tokens.onSurfaceVariant,
      labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: textTheme.labelLarge,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: tokens.primary, width: 2.5),
        borderRadius: BorderRadius.circular(2),
      ),
      indicatorSize: TabBarIndicatorSize.label,
      dividerHeight: 0,
      overlayColor: WidgetStateProperty.all(
        tokens.primary.withValues(alpha: 0.08),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: tokens.primary,
      linearTrackColor: tokens.surfaceContainerLow,
    ),
    listTileTheme: ListTileThemeData(
      tileColor: Colors.transparent,
      minTileHeight: AppTapTarget.minSize,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: tokens.primary,
      foregroundColor: tokens.onPrimaryButton,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AppTapTarget.minSize),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const CircleBorder(),
      side: BorderSide(color: tokens.ghostBorder(0.4), width: 2),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ObsidianUiTokens.radiusXxl),
        ),
      ),
    ),
  );
}

/// Dark theme.
ThemeData buildObsidianTheme() => _buildTheme(
  palette: AppPalette.dark,
  tokens: ObsidianUiTokens.dark,
  brightness: Brightness.dark,
);

/// Light theme.
ThemeData buildObsidianLightTheme() => _buildTheme(
  palette: AppPalette.light,
  tokens: ObsidianUiTokens.light,
  brightness: Brightness.light,
);

/// Text roles that have no slot in Material's [TextTheme].
extension AppTextRoles on TextTheme {
  /// Small caps label above a title. Callers uppercase the string and pick
  /// the color (usually `primary`).
  TextStyle get eyebrow =>
      labelSmall!.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.4);

  /// Ticking numbers (recording timer, durations): digits keep one width so
  /// the text does not jitter while it counts.
  TextStyle get timer => displayMedium!.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
