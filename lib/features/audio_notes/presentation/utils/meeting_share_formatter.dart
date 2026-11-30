import 'package:intl/intl.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

String meetingTypeLabel(AppLocalizations l10n, MeetingType type) =>
    switch (type) {
      MeetingType.workMeeting => l10n.meetingTypeWorkMeeting,
      MeetingType.pitch => l10n.meetingTypePitch,
      MeetingType.clientMeeting => l10n.meetingTypeClientMeeting,
      MeetingType.other => l10n.meetingTypeOther,
    };

/// The note's type: the row column wins (it is what the user picked last),
/// the summary's copy is the fallback.
MeetingType effectiveMeetingType(AudioNote note, MeetingSummary summary) =>
    note.meetingType ?? summary.meetingType ?? MeetingType.other;

/// Plain-text "share" body for a meeting note (template in spec-meetings.md).
/// Empty sections are left out.
class MeetingShareFormatter {
  const MeetingShareFormatter._();

  static String format({
    required AudioNote note,
    required MeetingSummary summary,
    required AppLocalizations l10n,
  }) {
    final meta = [
      meetingTypeLabel(l10n, effectiveMeetingType(note, summary)),
      DateFormat.yMMMd(l10n.localeName).format(note.createdAt.toLocal()),
      if (note.durationSeconds > 0)
        AudioNoteDurationFormatter.mmSs(note.durationSeconds),
    ].join(' · ');

    final sections = <String>[
      '${note.title}\n$meta',
      if (summary.summary.isNotEmpty)
        '${l10n.meetingSummary}\n${summary.summary}',
      if (summary.takeaways.isNotEmpty)
        '${l10n.meetingTakeaways}\n${_bullets(summary.takeaways, '')}',
      if (summary.topics.isNotEmpty)
        [
          l10n.meetingTopics,
          for (var i = 0; i < summary.topics.length; i++) ...[
            '${i + 1}. ${summary.topics[i].title}',
            if (summary.topics[i].items.isNotEmpty)
              _bullets(summary.topics[i].items, '   '),
          ],
        ].join('\n'),
      for (final block in summary.blocks)
        if (block.items.isNotEmpty)
          [
            if (block.title.isNotEmpty) block.title,
            _bullets(block.items, ''),
          ].join('\n'),
    ];
    return sections.join('\n\n');
  }

  static String _bullets(List<String> items, String indent) =>
      items.map((e) => '$indent• $e').join('\n');
}
