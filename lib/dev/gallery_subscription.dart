// Gallery section owned by dilshod: the subscription card in every state
// and the detail sheet it opens.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_state.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_detail_sheet.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_status_card.dart';

UsageInfo _usage(SubscriptionTier tier, int usedMin, int limitMin) {
  final now = DateTime.now();
  return UsageInfo(
    usedSeconds: usedMin * 60,
    limitSeconds: limitMin * 60,
    tier: tier,
    periodStart: DateTime(now.year, now.month),
    periodEnd: DateTime(now.year, now.month + 1),
  );
}

final _pro = SubscriptionStatus(
  isActive: true,
  tier: SubscriptionTier.pro,
  period: SubscriptionPeriod.monthly,
  willRenew: true,
  store: SubscriptionStore.appStore,
  expirationDate: DateTime.now().add(const Duration(days: 12)),
);

List<Widget> subscriptionGallery(BuildContext context) {
  final states = <(String, SubscriptionState)>[
    (
      'Free · 20%',
      SubscriptionLoaded(
        SubscriptionStatus.inactive,
        usageInfo: _usage(SubscriptionTier.free, 6, 30),
      ),
    ),
    (
      'Pro · 40%',
      SubscriptionLoaded(
        _pro,
        usageInfo: _usage(SubscriptionTier.pro, 240, 600),
      ),
    ),
    (
      'Basic, cancelled · almost out (90%)',
      SubscriptionLoaded(
        SubscriptionStatus(
          isActive: true,
          tier: SubscriptionTier.basic,
          period: SubscriptionPeriod.yearly,
          expirationDate: DateTime.now().add(const Duration(days: 5)),
        ),
        usageInfo: _usage(SubscriptionTier.basic, 270, 300),
      ),
    ),
    (
      'Free · exhausted',
      SubscriptionLoaded(
        SubscriptionStatus.inactive,
        usageInfo: _usage(SubscriptionTier.free, 30, 30),
      ),
    ),
    ('Error', const SubscriptionError('offline')),
    ('Loading', const SubscriptionLoading()),
  ];

  return [
    const _Title('SubscriptionSummaryCard'),
    for (final (label, state) in states) ...[
      Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.xs,
        ),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium),
      ),
      SubscriptionSummaryCard(
        state: state,
        onTap: state is SubscriptionLoaded
            ? () => showSubscriptionDetailSheet(
                context: context,
                status: state.status,
                usageInfo: state.usageInfo,
                accountDisplayName: 'Анна Смирнова',
                accountEmail: 'anna@example.com',
                memberSince: DateTime(2025, 3),
              )
            : null,
        onUpgrade: () {},
        onRetry: () {},
      ),
    ],
  ];
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
