import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/recording_template.dart';

class AudioNoteMapper {
  static AudioNote fromRow(Map<String, dynamic> row) {
    return AudioNote(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      title: row['title'] as String,
      audioPath: row['audio_path'] as String?,
      durationSeconds: (row['duration_seconds'] as num).toInt(),
      status: AudioNoteStatus.fromDb(row['status'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
      templateId: RecordingTemplateIds.normalize(row['template_id'] as String?),
      lastProcessingError: row['last_processing_error'] as String?,
      meetingType: MeetingType.fromId(row['meeting_type']),
      summaryPreview: summaryPreviewFromEmbed(row['startup_analyses']),
    );
  }

  /// `startup_analyses(short_summary)` embed → first non-empty line.
  /// PostgREST returns one-to-one embeds as an object, older setups as a list.
  static String? summaryPreviewFromEmbed(Object? embed) {
    final row = switch (embed) {
      final Map<dynamic, dynamic> m => m,
      [final Map<dynamic, dynamic> m, ...] => m,
      _ => null,
    };
    final text = row?['short_summary'];
    if (text is! String) return null;
    for (final line in text.split('\n')) {
      if (line.trim().isNotEmpty) return line.trim();
    }
    return null;
  }
}
