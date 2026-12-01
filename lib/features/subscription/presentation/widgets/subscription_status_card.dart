import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_state.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_detail_sheet.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_labels.dart';
import 'package:sample/features/subscription/presentation/widgets/usage_circular_indicator.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class SubscriptionStatusCard extends StatelessWidget {
  const SubscriptionStatusCard({
    super.key,
    this.accountDisplayName,
    this.accountEmail,
    this.memberSince,
  });

  /// Shown in the subscription detail sheet (not raw user / product ids).
  final String? accountDisplayName;
  final String? accountEmail;
  final DateTime? memberSince;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubscriptionCubit, SubscriptionState>(
      listenWhen: (prev, curr) =>
          curr is SubscriptionError ||
          (prev is SubscriptionLoading && curr is SubscriptionLoaded),
      listener: (context, state) {
        if (state is SubscriptionError) {
          debugPrint('Subscription error: ${state.message}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.subscriptionLoadError,
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is SubscriptionLoading) {
          return const _CardShell(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        if (state is SubscriptionLoaded) {
          return state.isPaidPlan
              ? _ProActiveCard(
                  status: state.status,
                  usageInfo: state.usageInfo,
                  accountDisplayName: accountDisplayName,
                  accountEmail: accountEmail,
                  memberSince: memberSince,
                )
              : _FreeCard(usageInfo: state.usageInfo);
        }

        if (state is SubscriptionError) {
          return const _ErrorCard();
        }

        return const SizedBox.shrink();
      },
    );
  }
}

// ── Card shell ────────────────────────────────────────────────────────────────

/// Tonal surface, no border or shadow (No-Line Rule, shadows only on
/// floating elements).
class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appTokens.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

// ── Pro active card ───────────────────────────────────────────────────────────

class _ProActiveCard extends StatelessWidget {
  const _ProActiveCard({
    required this.status,
    this.usageInfo,
    this.accountDisplayName,
    this.accountEmail,
    this.memberSince,
  });

  final SubscriptionStatus status;
  final UsageInfo? usageInfo;
  final String? accountDisplayName;
  final String? accountEmail;
  final DateTime? memberSince;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final tierGradient = status.tier == SubscriptionTier.basic
        ? LinearGradient(
            colors: [t.secondary, t.secondary.withValues(alpha: 0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : LinearGradient(
            colors: [t.primary, t.primary.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
    final tierIcon = status.tier == SubscriptionTier.basic
        ? Icons.record_voice_over_rounded
        : Icons.workspace_premium_rounded;
    final billing = status.billingLabel(l10n);
    final banner = status.banner(context);
    final expires = status.expirationDate;

    return _CardShell(
      child: Column(
        children: [
          // ── Main info ──
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: tierGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(tierIcon, color: t.onPrimaryButton, size: 24),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status.marketingProductName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (billing != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          billing,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: t.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                status.statusPill(l10n),
              ],
            ),
          ),

          // ── Usage indicator ──
          if (usageInfo != null) UsageCircularIndicator(usageInfo: usageInfo!),

          // ── Billing issue / cancelled / trial banner ──
          if (banner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: banner,
            ),

          // ── Renewal info ──
          if (banner == null && !status.isLifetime && expires != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.autorenew_rounded,
                    size: 16,
                    color: t.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.subscriptionRenewsOn(
                      formatSubscriptionDate(context, expires),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

          // ── Actions ──
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              0,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                AppListRow(
                  icon: Icons.info_outline_rounded,
                  title: l10n.subscriptionDetails,
                  onTap: () => _openDetails(context),
                ),
                AppListRow(
                  icon: Icons.settings_rounded,
                  title: status.isCancelled
                      ? l10n.subscriptionResubscribe
                      : l10n.subscriptionManage,
                  onTap: () {
                    context.read<SubscriptionCubit>().showCustomerCenter(
                      context,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDetails(BuildContext context) async {
    final cubit = context.read<SubscriptionCubit>();
    final action = await showSubscriptionDetailSheet(
      context: context,
      status: status,
      usageInfo: usageInfo,
      accountDisplayName: accountDisplayName,
      accountEmail: accountEmail,
      memberSince: memberSince,
    );
    if (!context.mounted) return;
    if (action == null) return;
    switch (action) {
      case SubscriptionSheetAction.changePlan:
        cubit.showPaywall(context);
      case SubscriptionSheetAction.customerCenter:
        cubit.showCustomerCenter(context);
    }
  }
}

// ── Free user card ────────────────────────────────────────────────────────────

class _FreeCard extends StatelessWidget {
  const _FreeCard({this.usageInfo});

  final UsageInfo? usageInfo;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return _CardShell(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: t.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.workspace_premium_outlined,
                    color: t.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SubscriptionStatus.inactive.marketingProductName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.subscriptionFreeSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: t.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (usageInfo != null) UsageCircularIndicator(usageInfo: usageInfo!),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: () {
                    context.read<SubscriptionCubit>().showPaywall(context);
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                    ),
                  ),
                  child: Text(l10n.subscriptionUpgrade),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: () {
                    context.read<SubscriptionCubit>().restore();
                  },
                  child: Text(
                    l10n.paywallRestore,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error card ────────────────────────────────────────────────────────────────

class _ErrorCard extends StatelessWidget {
  const _ErrorCard();

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return _CardShell(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: theme.colorScheme.error),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.subscriptionLoadError,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: t.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<SubscriptionCubit>().loadStatus();
              },
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
