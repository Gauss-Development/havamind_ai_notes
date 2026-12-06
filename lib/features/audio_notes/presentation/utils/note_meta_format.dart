import 'dart:math';

import 'package:intl/intl.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/audio_note_status_ui.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// The one date format for notes: localized date + 24h time, local zone.
String formatNoteDate(DateTime at, AppLocalizations l10n) =>
    DateFormat.yMMMd(l10n.localeName).add_Hm().format(at.toLocal());

/// Duration in words: "18 min", "1 h", "1 h 5 min". Rounded to the minute,
/// at least 1, so a meta line never reads like a time range.
String formatNoteDuration(int seconds, AppLocalizations l10n) {
  final minutes = max(1, (seconds / 60).round());
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return [
    if (h > 0) l10n.noteDurationHours(h),
    if (m > 0) l10n.noteDurationMinutes(m),
  ].join(' ');
}

/// "[type · ]date time[ · duration]" — duration only when recorded.
String formatNoteMeta(
  AudioNote note,
  AppLocalizations l10n, {
  MeetingType? type,
}) => [
  if (type != null) meetingTypeLabel(l10n, type),
  formatNoteDate(note.createdAt, l10n),
  if (note.durationSeconds > 0) formatNoteDuration(note.durationSeconds, l10n),
].join(' · ');

/// List row subtitle: meta, plus the status in words until the note is ready
/// (the tile already shows a check icon for ready notes).
String formatNoteListSubtitle(AudioNote note, AppLocalizations l10n) => [
  formatNoteMeta(note, l10n),
  if (note.status != AudioNoteStatus.completed)
    audioNoteStatusLabel(l10n, note.status),
].join(' · ');
