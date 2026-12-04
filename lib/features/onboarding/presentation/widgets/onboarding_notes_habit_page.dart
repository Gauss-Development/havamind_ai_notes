import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_option_tile.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Onboarding step 3: how the user keeps meeting outcomes today. One answer;
/// a tap reports it and the container moves on, so there is no CTA.
class OnboardingNotesHabitPage extends StatelessWidget {
  const OnboardingNotesHabitPage({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final NotesHabit? selected;
  final ValueChanged<NotesHabit> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
      children: [
        Text(
          l10n.onbQuizHabitTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final habit in NotesHabit.values) ...[
          OnboardingOptionTile(
            icon: switch (habit) {
              NotesHabit.handwritten => Icons.edit_outlined,
              NotesHabit.phoneNotes => Icons.sticky_note_2_outlined,
              NotesHabit.memory => Icons.psychology_outlined,
              NotesHabit.none => Icons.block_rounded,
            },
            label: switch (habit) {
              NotesHabit.handwritten => l10n.onbQuizHabitHandwritten,
              NotesHabit.phoneNotes => l10n.onbQuizHabitPhoneNotes,
              NotesHabit.memory => l10n.onbQuizHabitMemory,
              NotesHabit.none => l10n.onbQuizHabitNone,
            },
            selected: habit == selected,
            onTap: () => onSelected(habit),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
