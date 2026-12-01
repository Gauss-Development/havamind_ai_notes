import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';

/// Semantic tone of an [AppStatusPill].
enum AppStatusPillTone { neutral, brand, accent, success, warning, error }

/// Small non-interactive pill for a status or label ("Active", "CURRENT").
///
/// Tonal fill only: no border (No-Line Rule). The tone picks the color,
/// the fill is that color at low alpha.
class AppStatusPill extends StatelessWidget {
  const AppStatusPill({
    super.key,
    required this.label,
    this.tone = AppStatusPillTone.neutral,
    this.icon,
  });

  final String label;
  final AppStatusPillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final fg = switch (tone) {
      AppStatusPillTone.neutral => t.onSurfaceVariant,
      AppStatusPillTone.brand => t.primary,
      AppStatusPillTone.accent => t.tertiary,
      AppStatusPillTone.success => t.secondary,
      AppStatusPillTone.warning => t.warning,
      AppStatusPillTone.error => Theme.of(context).colorScheme.error,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
