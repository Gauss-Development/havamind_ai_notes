import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Full-screen host for RevenueCat [CustomerCenterView] with app chrome and
/// Obsidian styling. Replaces the default modal `presentCustomerCenter` flow.
class CustomerCenterPage extends StatelessWidget {
  const CustomerCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: t.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.sm,
              top + AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Material(
                  color: t.surfaceContainerHigh.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: t.onSurface,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.subscriptionCenterTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.25,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.subscriptionCenterSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: t.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: AppBanner(text: l10n.subscriptionCenterIntro),
          ),

          const SizedBox(height: AppSpacing.md),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
              ),
              child: Container(
                // Embedded surface: tonal fill, no border, no shadow.
                decoration: BoxDecoration(
                  color: t.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                ),
                clipBehavior: Clip.antiAlias,
                child: CustomerCenterView(
                  shouldShowCloseButton: false,
                  onDismiss: () => Navigator.of(context).maybePop(),
                  onRestoreCompleted: (_) {
                    context.read<SubscriptionCubit>().loadStatus();
                  },
                  onPromotionalOfferSucceeded:
                      (customerInfo, transaction, offerId) {
                        context.read<SubscriptionCubit>().loadStatus();
                      },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
