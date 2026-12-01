import 'package:equatable/equatable.dart';

/// Meeting kind chosen by the AI (user can change it). Ids match
/// `audio_notes.meeting_type` / `meeting_summary.meeting_type`.
enum MeetingType {
  workMeeting('work_meeting'),
  pitch('pitch'),
  clientMeeting('client_meeting'),
  other('other');

  const MeetingType(this.id);

  final String id;

  static MeetingType? fromId(Object? id) {
    for (final t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

/// A titled list: used both for `topics` (title + points) and for the
/// type-specific `blocks` (title + items), which the client renders generically.
class MeetingSection extends Equatable {
  const MeetingSection({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  List<Object?> get props => [title, items];
}

/// `startup_analyses.meeting_summary` jsonb.
class MeetingSummary extends Equatable {
  const MeetingSummary({
    this.meetingType,
    this.title = '',
    this.summary = '',
    this.takeaways = const [],
    this.topics = const [],
    this.blocks = const [],
  });

  final MeetingType? meetingType;
  final String title;
  final String summary;
  final List<String> takeaways;
  final List<MeetingSection> topics;
  final List<MeetingSection> blocks;

  @override
  List<Object?> get props => [
    meetingType,
    title,
    summary,
    takeaways,
    topics,
    blocks,
  ];
}
