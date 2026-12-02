// Gallery section owned by dan: onboarding step 4, one entry per sample
// type. Phone height; the gallery's own padding stands in for the onboarding
// container's. CTA and share are live but do nothing visible here.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_demo_page.dart';

List<Widget> onboardingDemoGallery(BuildContext context) => [
  for (final (type, habit) in [
    (MeetingType.workMeeting, NotesHabit.handwritten),
    (MeetingType.clientMeeting, null),
    (MeetingType.pitch, NotesHabit.phoneNotes),
  ])
    Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'OnboardingDemoPage: ${type.id}, habit ${habit?.name ?? 'null'}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 667,
            child: OnboardingDemoPage(type: type, habit: habit, onNext: () {}),
          ),
        ],
      ),
    ),
];
