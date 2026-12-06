import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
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
/// Empty sections are left out. Without a [summary] (analysis missing) it
/// shares the header and the [transcript] instead. Section headings are upper
/// case; every text ends with the Hava Mind signature and, when the sender's
/// platform has one, the [storeUrl] (see storeUrlFor).
class MeetingShareFormatter {
  const MeetingShareFormatter._();

  static String format({
    required AudioNote note,
    required MeetingSummary? summary,
    required AppLocalizations l10n,
    required String? storeUrl,
    AudioNoteTranscript? transcript,
  }) {
    final type = summary == null
        ? note.meetingType
        : effectiveMeetingType(note, summary);
    final header = '${note.title}\n${formatNoteMeta(note, l10n, type: type)}';
    final signature = [l10n.shareSignature, ?storeUrl].join('\n');

    if (summary == null) {
      final text = transcript?.transcriptText.trim() ?? '';
      return [
        header,
        if (text.isNotEmpty) '${l10n.meetingTranscript.toUpperCase()}\n$text',
        signature,
      ].join('\n\n');
    }

    final sections = <String>[
      header,
      if (summary.summary.isNotEmpty)
        '${l10n.meetingSummary.toUpperCase()}\n${summary.summary}',
      if (summary.takeaways.isNotEmpty)
        '${l10n.meetingTakeaways.toUpperCase()}\n'
            '${_bullets(summary.takeaways, '')}',
      if (summary.topics.isNotEmpty)
        [
          l10n.meetingTopics.toUpperCase(),
          for (var i = 0; i < summary.topics.length; i++) ...[
            '${i + 1}. ${summary.topics[i].title}',
            if (summary.topics[i].items.isNotEmpty)
              _bullets(summary.topics[i].items, '   '),
          ],
        ].join('\n'),
      for (final block in summary.blocks)
        if (block.items.isNotEmpty)
          [
            if (block.title.isNotEmpty) block.title.toUpperCase(),
            _bullets(block.items, ''),
          ].join('\n'),
      signature,
    ];
    return sections.join('\n\n');
  }

  static String _bullets(List<String> items, String indent) =>
      items.map((e) => '$indent• $e').join('\n');
}
