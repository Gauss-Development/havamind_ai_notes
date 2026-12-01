import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/core/widgets/app_status_pill.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Localized labels shared by the subscription card and detail sheet.
extension SubscriptionStatusLabels on SubscriptionStatus {
  AppStatusPill statusPill(AppLocalizations l10n) {
    if (hasBillingIssue) {
      return AppStatusPill(
        label: l10n.subscriptionStatusBillingIssue,
        tone: AppStatusPillTone.error,
      );
    }
    if (isTrial) {
      return AppStatusPill(
        label: l10n.subscriptionStatusTrial,
        tone: AppStatusPillTone.success,
      );
    }
    if (isCancelled) {
      return AppStatusPill(
        label: l10n.subscriptionStatusCancelled,
        tone: AppStatusPillTone.warning,
      );
    }
    return AppStatusPill(
      label: l10n.subscriptionStatusActive,
      tone: AppStatusPillTone.brand,
    );
  }

  /// "Billed monthly" etc.; null when the store did not report a period.
  String? billingLabel(AppLocalizations l10n) => switch (period) {
    SubscriptionPeriod.monthly => l10n.subscriptionBilledMonthly,
    SubscriptionPeriod.yearly => l10n.subscriptionBilledYearly,
    SubscriptionPeriod.lifetime => l10n.subscriptionLifetime,
    SubscriptionPeriod.unknown => null,
  };

  /// Store names are brands and stay untranslated.
  String? storeLabel(AppLocalizations l10n) => switch (store) {
    SubscriptionStore.appStore => 'App Store',
    SubscriptionStore.playStore => 'Google Play',
    SubscriptionStore.amazon => 'Amazon',
    SubscriptionStore.stripe => l10n.subscriptionStoreWeb,
    SubscriptionStore.promotional => l10n.subscriptionStorePromotional,
    SubscriptionStore.unknown => null,
  };

  /// At most one banner: billing issue beats cancelled beats trial.
  AppBanner? banner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final expires = expirationDate;
    if (hasBillingIssue) {
      return AppBanner(
        text: l10n.subscriptionBannerBillingIssue,
        tone: AppBannerTone.error,
      );
    }
    if (isCancelled) {
      return AppBanner(
        text: expires == null
            ? l10n.subscriptionBannerCancelled
            : l10n.subscriptionBannerAccessUntil(
                formatSubscriptionDate(context, expires),
              ),
        tone: AppBannerTone.warning,
      );
    }
    if (isTrial) {
      return AppBanner(
        text: expires == null
            ? l10n.subscriptionBannerTrialActive
            : l10n.subscriptionBannerTrialEnds(
                formatSubscriptionDate(context, expires),
              ),
      );
    }
    return null;
  }
}

/// Medium date in the app's locale ("Dec 2, 2026" / "2 дек. 2026 г.").
String formatSubscriptionDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).format(date.toLocal());
