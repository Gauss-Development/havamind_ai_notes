import 'package:flutter/material.dart';

import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_progress_ring.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class UsageCircularIndicator extends StatelessWidget {
  const UsageCircularIndicator({super.key, required this.usageInfo});

  final UsageInfo usageInfo;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final ringColor = _ringColor(t, theme.colorScheme);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: t.surfaceContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AppProgressRing(
              value: usageInfo.usageRatio,
              color: ringColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${usageInfo.remainingMinutes}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: ringColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.subscriptionRingMinLeft,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: t.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.subscriptionUsageLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: t.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.subscriptionUsageOf(
                      usageInfo.usedMinutes,
                      usageInfo.limitMinutes,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _subtitle(l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(AppLocalizations l10n) {
    if (usageInfo.isExhausted) return l10n.subscriptionQuotaExhausted;
    final tier = switch (usageInfo.tier) {
      SubscriptionTier.free => l10n.paywallTierFree,
      SubscriptionTier.basic => l10n.paywallTierBasic,
      SubscriptionTier.pro => l10n.paywallTierPro,
    };
    return l10n.subscriptionUsageRemaining(tier, usageInfo.remainingMinutes);
  }

  Color _ringColor(AppTokens t, ColorScheme colorScheme) {
    final ratio = usageInfo.usageRatio;
    if (ratio >= 1.0) return colorScheme.error;
    if (ratio >= 0.85) return t.warning;
    if (ratio >= 0.55) return t.secondary;
    return t.primary;
  }
}
