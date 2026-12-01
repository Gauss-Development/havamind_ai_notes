import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_section_header.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/core/widgets/obsidian_gradient_button.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_labels.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

enum SubscriptionSheetAction { changePlan, customerCenter, restore }

Future<SubscriptionSheetAction?> showSubscriptionDetailSheet({
  required BuildContext context,
  required SubscriptionStatus status,
  UsageInfo? usageInfo,
  String? accountDisplayName,
  String? accountEmail,
  DateTime? memberSince,
}) {
  return showModalBottomSheet<SubscriptionSheetAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SubscriptionDetailSheet(
      status: status,
      usageInfo: usageInfo,
      accountDisplayName: accountDisplayName,
      accountEmail: accountEmail,
      memberSince: memberSince,
    ),
  );
}

class _SubscriptionDetailSheet extends StatelessWidget {
  const _SubscriptionDetailSheet({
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
    final locale = Localizations.localeOf(context).toString();
    final bottom = MediaQuery.paddingOf(context).bottom;
    final paid = status.isActive;
    final billing = paid ? status.billingLabel(l10n) : null;
    final banner = status.banner(context);
    final usage = usageInfo;

    final primaryLabel = accountDisplayName?.trim();
    final emailLabel = accountEmail?.trim();
    final hasAccountBlock =
        (primaryLabel != null && primaryLabel.isNotEmpty) ||
        (emailLabel != null && emailLabel.isNotEmpty) ||
        memberSince != null;

    final ctaLabel = !paid
        ? l10n.subscriptionUpgrade
        : status.isLifetime
        ? null
        : l10n.subscriptionChangePlan;

    return AppSheetScaffold(
      title: (paid ? status : SubscriptionStatus.inactive).marketingProductName,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg + bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  subscriptionTierPill(
                    paid ? status.tier : SubscriptionTier.free,
                    l10n,
                  ),
                  if (paid) status.statusPill(l10n),
                  if (billing != null)
                    Text(
                      billing,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: t.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              if (hasAccountBlock) ...[
                _Header(l10n.subscriptionYourAccount),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (primaryLabel != null && primaryLabel.isNotEmpty)
                        Text(
                          primaryLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (emailLabel != null &&
                          emailLabel.isNotEmpty &&
                          emailLabel != primaryLabel) ...[
                        if (primaryLabel != null && primaryLabel.isNotEmpty)
                          const SizedBox(height: AppSpacing.xs),
                        Text(
                          emailLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: t.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (memberSince != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.subscriptionMemberSince(
                            DateFormat.yMMMM(
                              locale,
                            ).format(memberSince!.toLocal()),
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: t.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              if (usage != null) ...[
                _Header(l10n.subscriptionQuotaTitle),
                AppCard(
                  child: Row(
                    children: [
                      SubscriptionQuotaRing(usage: usage),
                      const SizedBox(width: AppSpacing.base),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.subscriptionUsageOf(
                                usage.usedMinutes,
                                usage.limitMinutes,
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              usage.isExhausted
                                  ? l10n.subscriptionQuotaExhausted
                                  : l10n.subscriptionQuotaPeriod(
                                      _periodRange(usage, locale),
                                    ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: usage.isExhausted
                                    ? t.danger
                                    : t.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              if (banner != null) ...[
                banner,
                const SizedBox(height: AppSpacing.xl),
              ],

              ..._subscriptionDetailSection(context, t, l10n),

              AppCard(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  children: [
                    if (paid) ...[
                      AppListRow(
                        icon: Icons.manage_accounts_rounded,
                        title: l10n.subscriptionManage,
                        subtitle: status.isCancelled
                            ? l10n.subscriptionManageSubtitleCancelled
                            : l10n.subscriptionManageSubtitle,
                        onTap: () => Navigator.pop(
                          context,
                          SubscriptionSheetAction.customerCenter,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    AppListRow(
                      icon: Icons.restore_rounded,
                      title: l10n.paywallRestore,
                      onTap: () => Navigator.pop(
                        context,
                        SubscriptionSheetAction.restore,
                      ),
                    ),
                  ],
                ),
              ),

              if (ctaLabel != null) ...[
                const SizedBox(height: AppSpacing.xl),
                AppGradientButton(
                  label: ctaLabel,
                  expand: true,
                  onPressed: () => Navigator.pop(
                    context,
                    SubscriptionSheetAction.changePlan,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _subscriptionDetailSection(
    BuildContext context,
    AppTokens t,
    AppLocalizations l10n,
  ) {
    final store = status.storeLabel(l10n);
    final rows = <Widget>[
      if (status.expirationDate != null && !status.isLifetime)
        _DetailRow(
          label: status.willRenew
              ? l10n.subscriptionNextRenewal
              : l10n.subscriptionExpires,
          value: formatSubscriptionDate(context, status.expirationDate!),
        ),
      if (status.isLifetime)
        _DetailRow(
          label: l10n.subscriptionDuration,
          value: l10n.subscriptionForever,
        ),
      if (status.originalPurchaseDate != null)
        _DetailRow(
          label: l10n.subscriptionSince,
          value: formatSubscriptionDate(context, status.originalPurchaseDate!),
        ),
      if (store != null)
        _DetailRow(label: l10n.subscriptionPurchasedVia, value: store),
      if (status.isTrial)
        _DetailRow(
          label: l10n.subscriptionPeriod,
          value: l10n.subscriptionFreeTrial,
        ),
      if (status.isIntroOffer)
        _DetailRow(
          label: l10n.subscriptionPeriod,
          value: l10n.subscriptionIntroOffer,
        ),
      if (status.isSandbox)
        _DetailRow(
          label: l10n.subscriptionEnvironment,
          value: l10n.subscriptionSandbox,
          valueColor: t.warning,
        ),
    ];
    if (rows.isEmpty) return const [];
    // No-Divider Rule: rows are separated by their own vertical padding.
    return [
      _Header(l10n.subscriptionSection),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(children: rows),
      ),
      const SizedBox(height: AppSpacing.xl),
    ];
  }

  String _periodRange(UsageInfo u, String locale) {
    final f = DateFormat.MMMd(locale);
    return '${f.format(u.periodStart.toLocal())} – ${f.format(u.periodEnd.toLocal())}';
  }
}

/// Eyebrow above a sheet section.
class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => AppSectionHeader(
    eyebrow: text,
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: t.onSurfaceVariant,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor ?? t.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
