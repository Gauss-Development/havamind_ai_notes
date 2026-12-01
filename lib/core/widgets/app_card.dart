import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';

/// Base content surface: a tonal shift off the page (`surfaceContainerLowest`)
/// with `radiusXl` corners. No border, no shadow (No-Line rule).
/// With [onTap] the whole card ripples.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.base),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final content = Padding(padding: padding, child: child);

    return Material(
      color: t.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              splashColor: t.primary.withValues(alpha: 0.10),
              highlightColor: t.primary.withValues(alpha: 0.05),
              child: content,
            ),
    );
  }
}
