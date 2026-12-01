import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';

/// Semantic tone of an [AppBanner].
enum AppBannerTone { info, warning, error }

/// Inline message on a tonal surface: icon in the tone color, body text
/// in onSurface. No border (No-Line Rule); the tint carries the meaning.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.text,
    this.tone = AppBannerTone.info,
    this.icon,
  });

  final String text;
  final AppBannerTone tone;

  /// Overrides the tone's default icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final (color, defaultIcon) = switch (tone) {
      AppBannerTone.info => (t.primary, Icons.info_outline_rounded),
      AppBannerTone.warning => (t.warning, Icons.warning_amber_rounded),
      AppBannerTone.error => (
        theme.colorScheme.error,
        Icons.error_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: t.onSurface,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
