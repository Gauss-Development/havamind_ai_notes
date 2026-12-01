import 'package:intl/intl.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/utils/audio_note_status_ui.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// The one date format for notes: localized date + 24h time, local zone.
String formatNoteDate(DateTime at, AppLocalizations l10n) =>
    DateFormat.yMMMd(l10n.localeName).add_Hm().format(at.toLocal());

/// "[type · ]date time[ · mm:ss]" — duration only when recorded.
String formatNoteMeta(
  AudioNote note,
  AppLocalizations l10n, {
  MeetingType? type,
}) => [
  if (type != null) meetingTypeLabel(l10n, type),
  formatNoteDate(note.createdAt, l10n),
  if (note.durationSeconds > 0)
    AudioNoteDurationFormatter.mmSs(note.durationSeconds),
].join(' · ');

/// List row subtitle: meta, plus the status in words until the note is ready
/// (the tile already shows a check icon for ready notes).
String formatNoteListSubtitle(AudioNote note, AppLocalizations l10n) => [
  formatNoteMeta(note, l10n),
  if (note.status != AudioNoteStatus.completed)
    audioNoteStatusLabel(l10n, note.status),
].join(' · ');
