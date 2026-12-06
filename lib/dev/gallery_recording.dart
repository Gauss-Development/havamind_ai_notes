// Gallery section owned by vas. Add one labelled entry per core widget.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_progress_ring.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/core/widgets/app_status_pill.dart';
import 'package:sample/features/audio_notes/presentation/widgets/ai_consent_sheet.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_mic_action_button.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_waveform.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_first_recording_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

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
    _entry(
      context,
      'RecordingWaveform (static history)',
      Column(
        children: [
          for (final (name, levels) in _waveSamples) ...[
            Align(alignment: Alignment.centerLeft, child: Text(name)),
            RecordingWaveform(color: t.primary, initialLevels: levels),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    ),
    _entry(
      context,
      'RecordingMicActionButton + progress ring',
      Wrap(
        spacing: AppSpacing.base,
        runSpacing: AppSpacing.base,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (name, progress, icon, color) in [
            ('Idle', 0.0, Icons.mic_rounded, t.primary),
            ('Halfway', 0.5, Icons.pause_rounded, t.primary),
            ('≤ 5 min left', 0.95, Icons.pause_rounded, t.warning),
            ('Paused', 0.3, Icons.mic_rounded, t.primary),
          ])
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RecordingMicActionButton(
                  color: t.primary,
                  iconColor: t.onPrimaryButton,
                  icon: icon,
                  semanticLabel: name,
                  scale: RecordingMicScale.small,
                  progress: progress,
                  progressColor: color,
                  onPressed: () {},
                ),
                Text(name),
              ],
            ),
        ],
      ),
    ),
    _entry(
      context,
      'RecordingPage hint (onboarding, idle and recording only)',
      AppBanner(
        text: AppLocalizations.of(context)!.onbRecHint,
        icon: Icons.tips_and_updates_outlined,
      ),
    ),
    _entry(
      context,
      'OnboardingFirstRecordingPage (height 667)',
      ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        child: SizedBox(
          height: 667,
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            removeBottom: true,
            child: OnboardingFirstRecordingPage(
              onRecord: () {},
              onLater: () {},
            ),
          ),
        ),
      ),
    ),
    _entry(
      context,
      'AiConsentSheet (inline; buttons open the real sheet)',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: t.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTokens.radiusXxl),
            ),
            child: AiConsentSheet(
              privacyPolicyUrl: _samplePrivacyUrl,
              onAgree: () {},
              onLater: () {},
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.tonal(
                onPressed: () => _showConsentSheet(context, _samplePrivacyUrl),
                child: const Text('Open as sheet'),
              ),
              FilledButton.tonal(
                onPressed: () => _showConsentSheet(context, ''),
                child: const Text('Without link (dev)'),
              ),
            ],
          ),
        ],
      ),
    ),
  ];
}

const _samplePrivacyUrl = 'https://example.com/privacy';

void _showConsentSheet(BuildContext context, String privacyPolicyUrl) {
  showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => AiConsentSheet(
      privacyPolicyUrl: privacyPolicyUrl,
      onAgree: () => Navigator.of(ctx).pop(true),
      onLater: () => Navigator.of(ctx).pop(false),
    ),
  );
}

/// Fixed level histories (0..1, oldest first) for the static waveform.
final _waveSamples = <(String, List<double>)>[
  ('Silence', List.filled(RecordingWaveform.barCount, 0.0)),
  (
    'Speech',
    [
      for (var i = 0; i < RecordingWaveform.barCount; i++)
        0.25 + 0.35 * ((i * 7) % 5) / 4,
    ],
  ),
  (
    'Loud',
    [
      for (var i = 0; i < RecordingWaveform.barCount; i++)
        0.6 + 0.4 * ((i * 3) % 4) / 3,
    ],
  ),
];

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
