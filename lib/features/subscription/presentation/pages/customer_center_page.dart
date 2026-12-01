import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_section_header.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Full-screen host for RevenueCat [CustomerCenterView]: themed app bar,
/// section header, intro banner and the view on an [AppCard]. Replaces the
/// default modal `presentCustomerCenter` flow.
class CustomerCenterPage extends StatelessWidget {
  const CustomerCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: t.surface,
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(
              title: l10n.subscriptionCenterTitle,
              subtitle: l10n.subscriptionCenterSubtitle,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
              ),
              child: AppBanner(text: l10n.subscriptionCenterIntro),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  0,
                  AppSpacing.pagePadding,
                  AppSpacing.lg,
                ),
                child: AppCard(
                  padding: EdgeInsets.zero,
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
      ),
    );
  }
}
