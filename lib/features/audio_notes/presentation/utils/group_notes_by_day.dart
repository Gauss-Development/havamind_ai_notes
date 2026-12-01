import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

enum NoteDay { today, yesterday, thisWeek, earlier }

String noteDayLabel(AppLocalizations l10n, NoteDay day) => switch (day) {
  NoteDay.today => l10n.today,
  NoteDay.yesterday => l10n.yesterday,
  NoteDay.thisWeek => l10n.thisWeek,
  NoteDay.earlier => l10n.earlier,
};

DateTime _toLocal(DateTime at) => at.toLocal();

/// Buckets [notes] (order kept) by the user's calendar day relative to the
/// local [now]. `createdAt` comes from the server in UTC, so it goes through
/// [toLocal] first; tests inject a fixed offset to stay host-TZ independent.
List<(NoteDay, List<AudioNote>)> groupNotesByDay(
  List<AudioNote> notes, {
  required DateTime now,
  DateTime Function(DateTime) toLocal = _toLocal,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final weekAgo = DateTime(now.year, now.month, now.day - 7);
  final groups = {for (final d in NoteDay.values) d: <AudioNote>[]};

  for (final note in notes) {
    final at = toLocal(note.createdAt);
    final day = DateTime(at.year, at.month, at.day);
    final bucket = day == today
        ? NoteDay.today
        : day == yesterday
        ? NoteDay.yesterday
        : day.isAfter(weekAgo)
        ? NoteDay.thisWeek
        : NoteDay.earlier;
    groups[bucket]!.add(note);
  }

  return [
    for (final e in groups.entries)
      if (e.value.isNotEmpty) (e.key, e.value),
  ];
}
