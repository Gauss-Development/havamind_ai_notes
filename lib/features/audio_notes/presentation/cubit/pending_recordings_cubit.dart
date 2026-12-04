import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';

/// Takes left on this device, newest first, and the one uploading now.
typedef PendingRecordingsState = ({
  List<PendingRecording> recordings,
  String? uploadingPath,
});

/// Offers meeting takes that never reached the server: upload or delete.
class PendingRecordingsCubit extends Cubit<PendingRecordingsState> {
  PendingRecordingsCubit({
    required PendingRecordingsLocalDataSource pendingRecordings,
    required ProcessLocalAudioNoteUseCase processLocalAudioNote,
  }) : _pending = pendingRecordings,
       _processLocalAudioNote = processLocalAudioNote,
       super((recordings: const [], uploadingPath: null));

  final PendingRecordingsLocalDataSource _pending;
  final ProcessLocalAudioNoteUseCase _processLocalAudioNote;

  Future<void> scan() async {
    // The take being uploaded is held, so a scan now would drop it from
    // the banner mid-upload; upload() rescans when it is done.
    if (state.uploadingPath != null) return;
    final found = await _pending.list();
    if (isClosed || state.uploadingPath != null) return;
    emit((recordings: found, uploadingPath: null));
  }

  /// Uploads [take] like the recording page's retry does. Returns false
  /// when the take is still only on this device.
  Future<bool> upload(PendingRecording take) async {
    if (state.uploadingPath != null || take.isDamaged) return false;
    emit((recordings: state.recordings, uploadingPath: take.path));
    final result = await _processLocalAudioNote(
      ProcessLocalAudioNoteParams(
        localFilePath: take.path,
        // The server re-reads the length from the file; this is a fallback.
        durationSeconds: math.min(
          take.durationSeconds!,
          kMaxRecordingDurationSeconds,
        ),
        templateId: take.templateId,
      ),
    );
    if (isClosed) return result.isRight();
    emit((recordings: state.recordings, uploadingPath: null));
    // The repository deletes the file once a note row exists (even when
    // processing then fails), so whatever is on disk is still pending.
    await scan();
    return result.isRight();
  }

  Future<void> discard(PendingRecording take) async {
    if (state.uploadingPath == take.path) return;
    await _pending.discard(take.path);
    if (isClosed) return;
    emit((
      recordings: [
        for (final r in state.recordings)
          if (r.path != take.path) r,
      ],
      uploadingPath: state.uploadingPath,
    ));
  }
}
