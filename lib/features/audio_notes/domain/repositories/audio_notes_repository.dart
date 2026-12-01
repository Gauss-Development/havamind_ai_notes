import 'package:dartz/dartz.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/note_search_hit.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/plan_version.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';

abstract class AudioNotesRepository {
  /// Newest first. Filters combine with AND; [tagIds] match any tag.
  Future<Either<Failure, List<AudioNote>>> listNotes({
    int limit = 20,
    int offset = 0,
    List<String>? tagIds,
    MeetingType? meetingType,
    bool favoritesOnly = false,
  });

  Future<Either<Failure, List<AudioNote>>> searchNotesByTitle({
    required String query,
    int limit = 20,
  });

  Future<Either<Failure, List<NoteSearchHit>>> searchNotes({
    required String query,
    int limit = 20,
  });

  Future<Either<Failure, int>> countNotes();

  Future<Either<Failure, AudioNote>> getNote(String id);

  Future<Either<Failure, AudioNote>> saveRecording({
    required String localFilePath,
    required int durationSeconds,
    required String templateId,
  });

  Future<Either<Failure, AudioNote>> processLocalAudioNote({
    required String localFilePath,
    required int durationSeconds,
    required String templateId,
  });

  Future<Either<Failure, Unit>> deleteNote(String id);

  Future<Either<Failure, Unit>> requestProcessing(String noteId);

  /// Re-analyses the stored transcript as [type]; status goes
  /// `processing_analysis` → `completed` and is picked up by [watchNote].
  Future<Either<Failure, Unit>> changeMeetingType({
    required String noteId,
    required MeetingType type,
  });

  Future<Either<Failure, AudioNoteTranscript?>> getTranscript(String noteId);

  Future<Either<Failure, StartupAnalysis?>> getAnalysis(String noteId);

  Future<Either<Failure, Unit>> updateAnalysisField({
    required String noteId,
    required StartupAnalysisEditableField field,
    required String value,
  });

  Future<Either<Failure, Unit>> updateNoteTitle({
    required String noteId,
    required String title,
  });

  Future<Either<Failure, int>> getTotalUsageSeconds({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, List<PlanVersion>>> listPlanVersions(String planId);

  /// Refinement-round count for an `audio_notes.id`. Used by the client
  /// to short-circuit the refinement UI before the server enforces the
  /// authoritative `kMaxRefinementRounds` cap.
  Future<Either<Failure, int>> countRefinementRoundsForNote(String audioNoteId);

  Future<Either<Failure, Map<String, dynamic>>> restorePlanVersion(
    String versionId,
  );

  Future<Either<Failure, Map<String, dynamic>>> refinePlanByVoice({
    required String noteId,
    required String localFilePath,
    String? followUpQuestionId,
    String? followUpQuestionText,
  });

  /// Emits `null` once when the watched note has been deleted remotely.
  Stream<AudioNote?> watchNote(String noteId);
}
