import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/l10n/generated/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  // In the app GlobalMaterialLocalizations loads date symbols.
  setUpAll(() => initializeDateFormatting('en'));

  AudioNote note({MeetingType? type, int duration = 754}) => AudioNote(
    id: 'n1',
    userId: 'u1',
    title: 'Weekly sync',
    audioPath: null,
    durationSeconds: duration,
    status: AudioNoteStatus.completed,
    // Local time so toLocal() keeps the date in any TZ.
    createdAt: DateTime(2026, 11, 29, 10),
    updatedAt: DateTime(2026, 11, 29, 10),
    meetingType: type,
  );

  test('full summary follows the spec template', () {
    final text = MeetingShareFormatter.format(
      note: note(type: MeetingType.workMeeting),
      summary: const MeetingSummary(
        meetingType: MeetingType.pitch, // note column wins
        title: 'ignored, note.title is used',
        summary: 'Team agreed on the release date.',
        takeaways: ['Ship on Friday', 'QA owns the checklist'],
        topics: [
          MeetingSection(title: 'Release', items: ['Friday', 'No new scope']),
          MeetingSection(title: 'Hiring', items: []),
        ],
        blocks: [
          MeetingSection(title: 'Decisions', items: ['Freeze on Wed']),
          MeetingSection(title: 'Empty block', items: []),
        ],
      ),
      l10n: l10n,
    );

    expect(text, '''
Weekly sync
Work meeting · Nov 29, 2026 10:00 · 12:34

Summary
Team agreed on the release date.

Takeaways
• Ship on Friday
• QA owns the checklist

What was discussed
1. Release
   • Friday
   • No new scope
2. Hiring

Decisions
• Freeze on Wed''');
  });

  test('empty sections and zero duration are left out', () {
    final text = MeetingShareFormatter.format(
      note: note(duration: 0),
      summary: const MeetingSummary(summary: 'Quick chat.'),
      l10n: l10n,
    );

    expect(
      text,
      'Weekly sync\nOther · Nov 29, 2026 10:00\n\nSummary\nQuick chat.',
    );
  });

  test('no summary: header and transcript, type only if the note has one', () {
    final transcript = AudioNoteTranscript(
      id: 't1',
      audioNoteId: 'n1',
      userId: 'u1',
      transcriptText: '  Anna: ship it on Friday.  ',
      createdAt: DateTime(2026, 11, 29),
    );
    expect(
      MeetingShareFormatter.format(
        note: note(),
        summary: null,
        transcript: transcript,
        l10n: l10n,
      ),
      'Weekly sync\nNov 29, 2026 10:00 · 12:34\n\n'
      'Transcript\nAnna: ship it on Friday.',
    );
    expect(
      MeetingShareFormatter.format(
        note: note(type: MeetingType.pitch),
        summary: null,
        l10n: l10n,
      ),
      'Weekly sync\nPitch · Nov 29, 2026 10:00 · 12:34',
    );
  });
}
