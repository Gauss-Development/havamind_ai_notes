import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_labels.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

enum SubscriptionSheetAction { changePlan, customerCenter }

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
    final billing = status.billingLabel(l10n);
    final banner = status.banner(context);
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

    final primaryLabel = accountDisplayName?.trim();
    final emailLabel = accountEmail?.trim();
    final hasAccountBlock =
        (primaryLabel != null && primaryLabel.isNotEmpty) ||
        (emailLabel != null && emailLabel.isNotEmpty) ||
        memberSince != null;

    return AppSheetScaffold(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg + bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: tierGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(tierIcon, color: t.onPrimaryButton, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.base),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.marketingProductName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (billing != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            billing,
                            style: theme.textTheme.bodyMedium?.copyWith(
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

              const SizedBox(height: AppSpacing.xl),

              if (hasAccountBlock) ...[
                _SectionTitle(text: l10n.subscriptionYourAccount),
                _Section(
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
                          const SizedBox(height: 4),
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

              if (usageInfo != null) ...[
                _SectionTitle(text: l10n.subscriptionQuotaTitle),
                _Section(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.subscriptionUsageOf(
                              usageInfo!.usedMinutes,
                              usageInfo!.limitMinutes,
                            ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            l10n.subscriptionMinutesLeft(
                              usageInfo!.remainingMinutes,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: usageInfo!.isExhausted
                                  ? theme.colorScheme.error
                                  : t.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppTokens.radiusXs),
                        child: LinearProgressIndicator(
                          value: usageInfo!.usageRatio.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: t.outlineVariant.withValues(
                            alpha: 0.2,
                          ),
                          color: usageInfo!.isExhausted
                              ? theme.colorScheme.error
                              : t.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.subscriptionQuotaPeriod(
                          _periodRange(usageInfo!, locale),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: t.onSurfaceVariant,
                          height: 1.35,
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

              _Section(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  children: [
                    if (!status.isLifetime)
                      AppListRow(
                        icon: Icons.swap_horiz_rounded,
                        title: l10n.subscriptionChangePlan,
                        subtitle: l10n.subscriptionChangePlanSubtitle,
                        onTap: () => Navigator.pop(
                          context,
                          SubscriptionSheetAction.changePlan,
                        ),
                      ),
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
                  ],
                ),
              ),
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
      _SectionTitle(text: l10n.subscriptionSection),
      _Section(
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

/// Tonal section surface inside the sheet.
class _Section extends StatelessWidget {
  const _Section({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.base),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.appTokens.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          letterSpacing: 0.85,
          fontWeight: FontWeight.w700,
          color: t.onSurfaceVariant,
        ),
      ),
    );
  }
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
