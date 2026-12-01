// Gallery section owned by vas. Add one labelled entry per core widget.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_progress_ring.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/core/widgets/app_status_pill.dart';

List<Widget> recordingGallery(BuildContext context) {
  final t = context.appTokens;
  final error = Theme.of(context).colorScheme.error;

  return [
    _entry(
      context,
      'AppProgressRing',
      Wrap(
        spacing: AppSpacing.base,
        runSpacing: AppSpacing.base,
        children: [
          for (final (value, color) in [
            (0.0, t.primary),
            (0.3, t.primary),
            (0.6, t.secondary),
            (0.9, t.warning),
            (1.0, error),
          ])
            AppProgressRing(
              value: value,
              color: color,
              child: Text(
                '${(value * 100).round()}%',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          AppProgressRing(value: 0.45, color: t.tertiary, size: 40),
        ],
      ),
    ),
    _entry(
      context,
      'AppStatusPill',
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final tone in AppStatusPillTone.values)
            AppStatusPill(label: tone.name.toUpperCase(), tone: tone),
          const AppStatusPill(
            label: 'With icon',
            tone: AppStatusPillTone.brand,
            icon: Icons.workspace_premium_rounded,
          ),
        ],
      ),
    ),
    _entry(
      context,
      'AppBanner',
      Column(
        children: [
          for (final tone in AppBannerTone.values) ...[
            AppBanner(
              text:
                  'AppBannerTone.${tone.name}: short inline message that '
                  'can wrap onto a second line.',
              tone: tone,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const AppBanner(
            text: 'Custom icon',
            icon: Icons.star_outline_rounded,
          ),
        ],
      ),
    ),
    _entry(
      context,
      'AppListRow (on a tonal section)',
      Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: t.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        ),
        child: Column(
          children: [
            AppListRow(
              icon: Icons.info_outline_rounded,
              title: 'Title only',
              onTap: () {},
            ),
            AppListRow(
              icon: Icons.manage_accounts_rounded,
              title: 'Title and subtitle',
              subtitle: 'Cancel, update payment, or get help',
              onTap: () {},
            ),
          ],
        ),
      ),
    ),
    _entry(
      context,
      'AppSheetScaffold',
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          FilledButton.tonal(
            onPressed: () => _showSheet(context, title: 'Sheet title'),
            child: const Text('With title'),
          ),
          FilledButton.tonal(
            onPressed: () => _showSheet(context),
            child: const Text('Without title'),
          ),
        ],
      ),
    ),
  ];
}

void _showSheet(BuildContext context, {String? title}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => AppSheetScaffold(
      title: title,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          for (var i = 1; i <= 12; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text('Scrollable content line $i'),
            ),
        ],
      ),
    ),
  );
}

Widget _entry(BuildContext context, String label, Widget child) {
  return Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}
