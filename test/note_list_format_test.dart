import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/group_notes_by_day.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/l10n/generated/app_localizations_en.dart';
import 'package:sample/l10n/generated/app_localizations_ru.dart';

AudioNote _note(
  String id,
  DateTime createdAt, {
  int duration = 754,
  AudioNoteStatus status = AudioNoteStatus.completed,
}) => AudioNote(
  id: id,
  userId: 'u1',
  title: id,
  audioPath: null,
  durationSeconds: duration,
  status: status,
  createdAt: createdAt,
  updatedAt: createdAt,
);

void main() {
  group('groupNotesByDay', () {
    // A user in UTC+5 (Tashkent). Injected so the test doesn't depend on
    // the host time zone: in UTC the server timestamp below is still Dec 1.
    DateTime tashkent(DateTime at) => at.toUtc().add(const Duration(hours: 5));
    final now = DateTime(2026, 12, 2, 10); // local wall clock

    /// "today: a, b" per non-empty day.
    List<String> group(List<AudioNote> notes) => [
      for (final (day, dayNotes) in groupNotesByDay(
        notes,
        now: now,
        toLocal: tashkent,
      ))
        '${day.name}: ${dayNotes.map((n) => n.id).join(', ')}',
    ];

    test('a night recording lands on the local day, not the UTC one', () {
      // 01:30 on Dec 2 in Tashkent = 20:30 on Dec 1 in UTC.
      final night = _note('night', DateTime.utc(2026, 12, 1, 20, 30));
      expect(group([night]), ['today: night']);
    });

    test('buckets keep note order and skip empty days', () {
      final notes = [
        _note('today', DateTime.utc(2026, 12, 2, 4)),
        _note('yesterday', DateTime.utc(2026, 12, 1, 4)),
        _note('week', DateTime.utc(2026, 11, 27, 4)),
        _note('old', DateTime.utc(2026, 11, 20, 4)),
        _note('today2', DateTime.utc(2026, 12, 2, 1)),
      ];
      expect(group(notes), [
        'today: today, today2',
        'yesterday: yesterday',
        'thisWeek: week',
        'earlier: old',
      ]);
    });
  });

  group('formatNoteMeta', () {
    setUpAll(() async {
      await initializeDateFormatting('en');
      await initializeDateFormatting('ru');
    });

    // Local time so toLocal() keeps the date in any TZ.
    final at = DateTime(2026, 11, 29, 14, 5);

    test('date and time follow the locale', () {
      expect(
        formatNoteMeta(_note('n', at), AppLocalizationsEn()),
        'Nov 29, 2026 14:05 · 13 min',
      );
      expect(
        formatNoteMeta(_note('n', at), AppLocalizationsRu()),
        startsWith('29 нояб. 2026'),
      );
    });

    test('duration in words, not a time range (ru)', () {
      expect(
        formatNoteMeta(_note('n', at, duration: 1120), AppLocalizationsRu()),
        endsWith('14:05 · 19 мин'),
      );
    });

    test('type goes first, zero duration is left out', () {
      expect(
        formatNoteMeta(
          _note('n', at, duration: 0),
          AppLocalizationsEn(),
          type: MeetingType.pitch,
        ),
        'Pitch · Nov 29, 2026 14:05',
      );
    });

    test('list subtitle names the status only until the note is ready', () {
      final l10n = AppLocalizationsEn();
      expect(
        formatNoteListSubtitle(_note('n', at), l10n),
        'Nov 29, 2026 14:05 · 13 min',
      );
      expect(
        formatNoteListSubtitle(
          _note('n', at, status: AudioNoteStatus.processingAnalysis),
          l10n,
        ),
        'Nov 29, 2026 14:05 · 13 min · Analyzing...',
      );
    });
  });

  group('formatNoteDuration', () {
    // seconds → (en, ru)
    const cases = {
      45: ('1 min', '1 мин'),
      18 * 60 + 40: ('19 min', '19 мин'),
      60 * 60: ('1 h', '1 ч'),
      65 * 60: ('1 h 5 min', '1 ч 5 мин'),
    };
    for (final MapEntry(key: seconds, value: (en, ru)) in cases.entries) {
      test('$seconds s → $en / $ru', () {
        expect(formatNoteDuration(seconds, AppLocalizationsEn()), en);
        expect(formatNoteDuration(seconds, AppLocalizationsRu()), ru);
      });
    }
  });
}
