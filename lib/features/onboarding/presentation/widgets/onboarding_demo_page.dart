import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/meeting_note_view.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_demo_samples.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Onboarding step 4: a sample meeting note for [type] (`other` shows a work
/// meeting), headed by a line that answers [habit]. Share works for real;
/// the pinned CTA calls [onNext].
///
/// A bare page: the onboarding container adds Scaffold, SafeArea, back,
/// background and the outer padding.
class OnboardingDemoPage extends StatelessWidget {
  const OnboardingDemoPage({
    super.key,
    required this.type,
    this.habit,
    required this.onNext,
  });

  final MeetingType type;
  final NotesHabit? habit;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sample = onboardingDemoSample(
      type,
      Localizations.localeOf(context).languageCode,
    );
    final summary = sample.summary;
    // The meeting has just ended.
    final createdAt = DateTime.now().subtract(
      Duration(seconds: sample.durationSeconds),
    );
    final note = AudioNote(
      id: 'onboarding-demo',
      userId: '',
      title: sample.title,
      audioPath: null,
      durationSeconds: sample.durationSeconds,
      status: AudioNoteStatus.completed,
      createdAt: createdAt,
      updatedAt: createdAt,
      meetingType: summary.meetingType,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: MeetingNoteView(
            note: note,
            summary: summary,
            readOnly: true,
            padding: const EdgeInsets.only(
              top: AppSpacing.base,
              bottom: AppSpacing.xl,
            ),
            header: _Header(
              title: _title(l10n),
              typeLabel: meetingTypeLabel(
                l10n,
                effectiveMeetingType(note, summary),
              ),
              onShare: () => SharePlus.instance.share(
                ShareParams(
                  text: MeetingShareFormatter.format(
                    note: note,
                    summary: summary,
                    l10n: l10n,
                  ),
                ),
              ),
            ),
          ),
        ),
        AppGradientButton(
          onPressed: onNext,
          label: l10n.onbDemoCta,
          expand: true,
        ),
      ],
    );
  }

  String _title(AppLocalizations l10n) => switch (habit) {
    NotesHabit.handwritten => l10n.onbDemoTitleHandwritten,
    NotesHabit.phoneNotes => l10n.onbDemoTitlePhoneNotes,
    NotesHabit.memory => l10n.onbDemoTitleMemory,
    NotesHabit.none || null => l10n.onbDemoTitleDefault,
  };
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.typeLabel,
    required this.onShare,
  });

  final String title;
  final String typeLabel;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.onbDemoSample(typeLabel),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: t.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(l10n.share),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
