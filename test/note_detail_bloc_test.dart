import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';
import 'package:sample/features/audio_notes/domain/repositories/audio_notes_repository.dart';
import 'package:sample/features/audio_notes/domain/usecases/change_meeting_type_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/delete_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/get_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/get_note_analysis_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/get_note_transcript_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/request_processing_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/update_analysis_field_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/update_note_title_usecase.dart';
import 'package:sample/features/audio_notes/domain/usecases/watch_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/note_detail_bloc.dart';

class _MockRepo extends Mock implements AudioNotesRepository {}

void main() {
  late _MockRepo repo;
  late NoteDetailBloc bloc;

  final note = AudioNote(
    id: 'n1',
    userId: 'u1',
    title: 't',
    audioPath: 'u1/n1/f.m4a',
    durationSeconds: 5,
    status: AudioNoteStatus.uploaded,
    createdAt: DateTime.utc(2025),
    updatedAt: DateTime.utc(2025),
  );

  setUp(() {
    repo = _MockRepo();
    when(() => repo.getNote('n1')).thenAnswer((_) async => Right(note));
    when(
      () => repo.watchNote('n1'),
    ).thenAnswer((_) => const Stream<AudioNote>.empty());
    bloc = NoteDetailBloc(
      getAudioNote: GetAudioNoteUseCase(repo),
      deleteAudioNote: DeleteAudioNoteUseCase(repo),
      getTranscript: GetNoteTranscriptUseCase(repo),
      getAnalysis: GetNoteAnalysisUseCase(repo),
      updateAnalysisField: UpdateAnalysisFieldUseCase(repo),
      updateNoteTitle: UpdateNoteTitleUseCase(repo),
      requestProcessing: RequestProcessingUseCase(repo),
      watchNote: WatchAudioNoteUseCase(repo),
      changeMeetingType: ChangeMeetingTypeUseCase(repo),
      noteId: 'n1',
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('loads note on create', () async {
    final state = await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        loaded: (note, transcript, analysis) => true,
        orElse: () => false,
      ),
    );
    expect(
      state,
      NoteDetailState.loaded(note: note, transcript: null, analysis: null),
    );
  });

  test('delete success emits deleted', () async {
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        loaded: (note, transcript, analysis) => true,
        orElse: () => false,
      ),
    );
    when(
      () => repo.deleteNote('n1'),
    ).thenAnswer((_) async => const Right(unit));
    bloc.add(const NoteDetailEvent.deleteRequested());
    await expectLater(
      bloc.stream,
      emitsInOrder(<NoteDetailState>[
        const NoteDetailState.loading(),
        const NoteDetailState.deleted(),
      ]),
    );
  });

  test('retry failure restores loaded note with processing error', () async {
    await bloc.stream.firstWhere(
      (s) => s.maybeWhen(
        loaded: (note, transcript, analysis) => true,
        orElse: () => false,
      ),
    );
    when(() => repo.requestProcessing('n1')).thenAnswer(
      (_) async => const Left(ServerFailure('Audio file not found')),
    );

    bloc.add(const NoteDetailEvent.retryProcessing());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<NoteDetailState>(
          (state) => state.maybeWhen(
            loaded: (note, _, _) =>
                note.status == AudioNoteStatus.processingTranscription &&
                note.lastProcessingError == null,
            orElse: () => false,
          ),
        ),
        predicate<NoteDetailState>(
          (state) => state.maybeWhen(
            loaded: (note, _, _) =>
                note.status == AudioNoteStatus.failed &&
                note.lastProcessingError == 'Audio file not found',
            orElse: () => false,
          ),
        ),
      ]),
    );
  });

  group('meeting type change', () {
    final completed = AudioNote(
      id: 'n1',
      userId: 'u1',
      title: 't',
      audioPath: null,
      durationSeconds: 5,
      status: AudioNoteStatus.completed,
      createdAt: DateTime.utc(2025),
      updatedAt: DateTime.utc(2025),
      meetingType: MeetingType.workMeeting,
    );
    final analysis = StartupAnalysis(
      id: 'a1',
      audioNoteId: 'n1',
      userId: 'u1',
      createdAt: DateTime.utc(2025),
      meetingSummary: const MeetingSummary(summary: 's'),
    );

    setUpAll(() {
      registerFallbackValue(MeetingType.other);
    });

    Future<void> loadCompleted() async {
      await bloc.close();
      when(() => repo.getNote('n1')).thenAnswer((_) async => Right(completed));
      when(
        () => repo.getTranscript('n1'),
      ).thenAnswer((_) async => const Right(null));
      when(
        () => repo.getAnalysis('n1'),
      ).thenAnswer((_) async => Right(analysis));
      bloc = NoteDetailBloc(
        getAudioNote: GetAudioNoteUseCase(repo),
        deleteAudioNote: DeleteAudioNoteUseCase(repo),
        getTranscript: GetNoteTranscriptUseCase(repo),
        getAnalysis: GetNoteAnalysisUseCase(repo),
        updateAnalysisField: UpdateAnalysisFieldUseCase(repo),
        updateNoteTitle: UpdateNoteTitleUseCase(repo),
        requestProcessing: RequestProcessingUseCase(repo),
        watchNote: WatchAudioNoteUseCase(repo),
        changeMeetingType: ChangeMeetingTypeUseCase(repo),
        noteId: 'n1',
      );
      await bloc.stream.firstWhere(
        (s) => s.maybeWhen(loaded: (_, _, _) => true, orElse: () => false),
      );
    }

    bool isLoadedWith(NoteDetailState s, AudioNoteStatus status) => s.maybeWhen(
      loaded: (note, _, a) =>
          note.status == status &&
          note.meetingType == MeetingType.workMeeting &&
          a == analysis,
      orElse: () => false,
    );

    test(
      'success: shows processing and calls the server with the type',
      () async {
        await loadCompleted();
        when(
          () => repo.changeMeetingType(noteId: 'n1', type: MeetingType.pitch),
        ).thenAnswer((_) async => const Right(unit));

        bloc.add(
          const NoteDetailEvent.meetingTypeChangeRequested(MeetingType.pitch),
        );

        await expectLater(
          bloc.stream,
          emits(
            predicate<NoteDetailState>(
              (s) => isLoadedWith(s, AudioNoteStatus.processingAnalysis),
            ),
          ),
        );
        verify(
          () => repo.changeMeetingType(noteId: 'n1', type: MeetingType.pitch),
        ).called(1);
      },
    );

    test(
      'failure: snackbar failure, then the original note is restored',
      () async {
        await loadCompleted();
        when(
          () => repo.changeMeetingType(noteId: 'n1', type: MeetingType.pitch),
        ).thenAnswer((_) async => const Left(ServerFailure('NO_TRANSCRIPT')));

        bloc.add(
          const NoteDetailEvent.meetingTypeChangeRequested(MeetingType.pitch),
        );

        await expectLater(
          bloc.stream,
          emitsInOrder([
            predicate<NoteDetailState>(
              (s) => isLoadedWith(s, AudioNoteStatus.processingAnalysis),
            ),
            const NoteDetailState.failure('NO_TRANSCRIPT'),
            predicate<NoteDetailState>(
              (s) => isLoadedWith(s, AudioNoteStatus.completed),
            ),
          ]),
        );
      },
    );
  });
}
