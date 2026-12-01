import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_state.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_detail_sheet.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_labels.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Profile entry point for the subscription: wires [SubscriptionSummaryCard]
/// to [SubscriptionCubit] and runs what the detail sheet asks for.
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
        final cubit = context.read<SubscriptionCubit>();
        return SubscriptionSummaryCard(
          state: state,
          onTap: state is SubscriptionLoaded
              ? () => _openDetails(context, state)
              : null,
          onUpgrade: () => cubit.showPaywall(context),
          onRetry: cubit.loadStatus,
        );
      },
    );
  }

  Future<void> _openDetails(
    BuildContext context,
    SubscriptionLoaded state,
  ) async {
    final cubit = context.read<SubscriptionCubit>();
    final action = await showSubscriptionDetailSheet(
      context: context,
      status: state.status,
      usageInfo: state.usageInfo,
      accountDisplayName: accountDisplayName,
      accountEmail: accountEmail,
      memberSince: memberSince,
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case SubscriptionSheetAction.changePlan:
        cubit.showPaywall(context);
      case SubscriptionSheetAction.customerCenter:
        cubit.showCustomerCenter(context);
      case SubscriptionSheetAction.restore:
        cubit.restore();
    }
  }
}

/// Compact subscription summary: quota ring, plan pill, minutes left and a
/// chevron. Tapping opens the detail sheet; free users also get a direct
/// upgrade link. Pure view, no cubit, so the gallery and tests can drive it.
class SubscriptionSummaryCard extends StatelessWidget {
  const SubscriptionSummaryCard({
    super.key,
    required this.state,
    this.onTap,
    this.onUpgrade,
    this.onRetry,
  });

  final SubscriptionState state;
  final VoidCallback? onTap;
  final VoidCallback? onUpgrade;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = state;
    return switch (s) {
      SubscriptionLoading() => const AppCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      SubscriptionError() => _ErrorBody(onRetry: onRetry),
      SubscriptionLoaded() => _LoadedBody(
        state: s,
        onTap: onTap,
        onUpgrade: onUpgrade,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({required this.state, this.onTap, this.onUpgrade});

  final SubscriptionLoaded state;
  final VoidCallback? onTap;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = state.status;
    final usage = state.usageInfo;
    final paid = state.isPaidPlan;

    final line = usage != null
        ? l10n.subscriptionMinutesLeft(usage.remainingMinutes)
        : paid
        ? status.billingLabel(l10n)
        : l10n.subscriptionFreeSubtitle;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (usage != null) ...[
                SubscriptionQuotaRing(
                  usage: usage,
                  size: 56,
                  showCaption: false,
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        subscriptionTierPill(
                          paid ? status.tier : SubscriptionTier.free,
                          l10n,
                        ),
                        if (paid && status.hasStatusNotice)
                          status.statusPill(l10n),
                      ],
                    ),
                    if (line != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        line,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: usage?.isExhausted ?? false
                              ? t.danger
                              : t.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: t.onSurfaceVariant),
            ],
          ),
          if (!paid && onUpgrade != null)
            TextButton.icon(
              onPressed: onUpgrade,
              style: TextButton.styleFrom(
                foregroundColor: t.primary,
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(
                Icons.workspace_premium_rounded,
                size: AppIconSize.md,
              ),
              label: Text(l10n.subscriptionUpgrade),
            ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AppCard(
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: t.danger),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.subscriptionLoadError,
              style: theme.textTheme.bodySmall?.copyWith(
                color: t.onSurfaceVariant,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: t.primary),
              child: Text(l10n.retry),
            ),
        ],
      ),
    );
  }
}
