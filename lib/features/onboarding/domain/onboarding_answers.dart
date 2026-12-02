import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';

/// Onboarding question 2: which meetings the user has. Several can be picked.
enum OnboardingMeetingKind {
  standups,
  oneOnOne,
  clients,
  pitches,
  other;

  MeetingType get meetingType => switch (this) {
    standups || oneOnOne => MeetingType.workMeeting,
    clients => MeetingType.clientMeeting,
    pitches => MeetingType.pitch,
    other => MeetingType.other,
  };
}

/// Onboarding question 3: how the user keeps meeting outcomes today.
enum NotesHabit { handwritten, phoneNotes, memory, none }
