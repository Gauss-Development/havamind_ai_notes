import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';

/// One list item with a primary-colored marker: `•` or `1.`.
class AppBullet extends StatelessWidget {
  const AppBullet(this.text, {super.key}) : number = null;

  const AppBullet.numbered(int this.number, this.text, {super.key});

  final String text;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(height: 1.5, color: t.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number == null ? '•' : '$number.',
            style: style?.copyWith(
              color: t.primary,
              fontWeight: number == null ? null : FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
