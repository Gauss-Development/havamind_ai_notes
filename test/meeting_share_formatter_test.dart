import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sample/core/constants/store_links.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/l10n/generated/app_localizations_en.dart';
import 'package:sample/l10n/generated/app_localizations_ru.dart';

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
      storeUrl: kPlayStoreUrl,
    );

    expect(text, '''
Weekly sync
Work meeting · Nov 29, 2026 10:00 · 13 min

SUMMARY
Team agreed on the release date.

TAKEAWAYS
• Ship on Friday
• QA owns the checklist

WHAT WAS DISCUSSED
1. Release
   • Friday
   • No new scope
2. Hiring

DECISIONS
• Freeze on Wed

Summary made with Hava Mind
https://play.google.com/store/apps/details?id=com.havamind.app''');
  });

  test('ru: headings upper case, Ё kept, signature in Russian', () async {
    await initializeDateFormatting('ru');
    final text = MeetingShareFormatter.format(
      note: note(),
      summary: const MeetingSummary(
        summary: 'Договорились.',
        takeaways: ['Релиз в пятницу'],
        topics: [MeetingSection(title: 'Рост', items: [])],
        blocks: [
          MeetingSection(title: 'Следующие шаги', items: ['Анна: чек-лист']),
        ],
      ),
      l10n: AppLocalizationsRu(),
      storeUrl: null,
    );

    expect(text, contains('КРАТКО\nДоговорились.'));
    expect(text, contains('ВЫВОДЫ\n• Релиз в пятницу'));
    expect(text, contains('О ЧЁМ ГОВОРИЛИ\n1. Рост'));
    expect(text, contains('СЛЕДУЮЩИЕ ШАГИ\n• Анна: чек-лист'));
    expect(text, endsWith('\n\nКонспект сделан в Hava Mind'));
  });

  test('empty sections and zero duration are left out', () {
    final text = MeetingShareFormatter.format(
      note: note(duration: 0),
      summary: const MeetingSummary(summary: 'Quick chat.'),
      l10n: l10n,
      storeUrl: null,
    );

    expect(
      text,
      'Weekly sync\nOther · Nov 29, 2026 10:00\n\nSUMMARY\nQuick chat.\n\n'
      'Summary made with Hava Mind',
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
        storeUrl: kPlayStoreUrl,
      ),
      'Weekly sync\nNov 29, 2026 10:00 · 13 min\n\n'
      'TRANSCRIPT\nAnna: ship it on Friday.\n\n'
      'Summary made with Hava Mind\n$kPlayStoreUrl',
    );
    expect(
      MeetingShareFormatter.format(
        note: note(type: MeetingType.pitch),
        summary: null,
        l10n: l10n,
        storeUrl: null,
      ),
      'Weekly sync\nPitch · Nov 29, 2026 10:00 · 13 min\n\n'
      'Summary made with Hava Mind',
    );
  });

  test(
    'store link: Play on Android, none on iOS until the Apple ID is set',
    () {
      expect(storeUrlFor(TargetPlatform.android), kPlayStoreUrl);
      expect(storeUrlFor(TargetPlatform.iOS), isNull);
      expect(storeUrlFor(TargetPlatform.macOS), isNull);
    },
  );
}
