import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_option_tile.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Onboarding step 2: which meetings the user has. Several can be picked;
/// "Continue" stays disabled until at least one is.
class OnboardingMeetingKindsPage extends StatelessWidget {
  const OnboardingMeetingKindsPage({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.onNext,
  });

  final Set<OnboardingMeetingKind> selected;
  final ValueChanged<Set<OnboardingMeetingKind>> onChanged;
  final VoidCallback onNext;

  void _toggle(OnboardingMeetingKind kind) => onChanged(
    selected.contains(kind)
        ? ({...selected}..remove(kind))
        : {...selected, kind},
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.appTokens;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
            children: [
              Text(l10n.onbQuizKindsTitle, style: text.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.onbQuizKindsHint,
                style: text.bodyMedium?.copyWith(color: t.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xl),
              for (final kind in OnboardingMeetingKind.values) ...[
                OnboardingOptionTile(
                  icon: _icon(kind),
                  label: _label(kind, l10n),
                  selected: selected.contains(kind),
                  onTap: () => _toggle(kind),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppGradientButton(
          onPressed: selected.isEmpty ? null : onNext,
          label: l10n.onbQuizContinue,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.base),
      ],
    );
  }
}

IconData _icon(OnboardingMeetingKind kind) => switch (kind) {
  OnboardingMeetingKind.standups => Icons.groups_outlined,
  OnboardingMeetingKind.oneOnOne => Icons.people_outline_rounded,
  OnboardingMeetingKind.clients => Icons.handshake_outlined,
  OnboardingMeetingKind.pitches => Icons.trending_up_rounded,
  OnboardingMeetingKind.other => Icons.school_outlined,
};

String _label(OnboardingMeetingKind kind, AppLocalizations l10n) =>
    switch (kind) {
      OnboardingMeetingKind.standups => l10n.onbQuizKindStandups,
      OnboardingMeetingKind.oneOnOne => l10n.onbQuizKindOneOnOne,
      OnboardingMeetingKind.clients => l10n.onbQuizKindClients,
      OnboardingMeetingKind.pitches => l10n.onbQuizKindPitches,
      OnboardingMeetingKind.other => l10n.onbQuizKindOther,
    };
