import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/repositories/audio_notes_repository.dart';
import 'package:sample/features/audio_notes/domain/usecases/list_audio_notes_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/audio_notes_list_bloc.dart';

class _MockRepo extends Mock implements AudioNotesRepository {}

void main() {
  late _MockRepo repo;
  late AudioNotesListBloc bloc;

  final note = AudioNote(
    id: 'n1',
    userId: 'u1',
    title: 't',
    audioPath: 'p',
    durationSeconds: 1,
    status: AudioNoteStatus.uploaded,
    createdAt: DateTime.utc(2025),
    updatedAt: DateTime.utc(2025),
  );

  setUp(() {
    repo = _MockRepo();
    bloc = AudioNotesListBloc(listAudioNotes: ListAudioNotesUseCase(repo));
  });

  tearDown(() async {
    await bloc.close();
  });

  test('started loads notes', () async {
    when(
      () => repo.listNotes(
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => Right([note]));
    bloc.add(const AudioNotesListEvent.started());
    await expectLater(
      bloc.stream,
      emitsInOrder(<AudioNotesListState>[
        const AudioNotesListState.loading(),
        AudioNotesListState.loaded([note], hasReachedEnd: true),
      ]),
    );
  });

  test('started failure emits failure', () async {
    when(
      () => repo.listNotes(
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer(
      (_) async => const Left<Failure, List<AudioNote>>(UnexpectedFailure('x')),
    );
    bloc.add(const AudioNotesListEvent.started());
    await expectLater(
      bloc.stream,
      emitsInOrder(<AudioNotesListState>[
        const AudioNotesListState.loading(),
        const AudioNotesListState.failure('x'),
      ]),
    );
  });

  group('loadMore', () {
    AudioNote n(int i) => AudioNote(
      id: 'n$i',
      userId: 'u1',
      title: 't',
      audioPath: 'p',
      durationSeconds: 1,
      status: AudioNoteStatus.completed,
      createdAt: DateTime.utc(2025),
      updatedAt: DateTime.utc(2025),
    );
    List<AudioNote> page(int from, int count) => [
      for (var i = from; i < from + count; i++) n(i),
    ];
    Either<Failure, List<AudioNote>> ok(List<AudioNote> notes) => Right(notes);

    /// Answers every listNotes call through [answer] by offset; counts calls.
    final calls = <int>[];
    void stub(Future<Either<Failure, List<AudioNote>>> Function(int) answer) {
      calls.clear();
      when(
        () => repo.listNotes(
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
          tagIds: any(named: 'tagIds'),
        ),
      ).thenAnswer((inv) {
        final offset = inv.namedArguments[#offset] as int;
        calls.add(offset);
        return answer(offset);
      });
    }

    Future<List<AudioNote>> loaded(bool Function(List<AudioNote>) test) => bloc
        .stream
        .map(
          (s) => s.maybeWhen(
            loaded: (notes, _, more) => more ? null : notes,
            orElse: () => null,
          ),
        )
        .firstWhere((notes) => notes != null && test(notes))
        .then((notes) => notes!);

    Future<void> startWithFullPage() async {
      bloc.add(const AudioNotesListEvent.started());
      await loaded((notes) => notes.length == 20);
    }

    test('appends the next page and stops when it comes back short', () async {
      stub((offset) async => ok(page(offset, offset == 0 ? 20 : 5)));
      await startWithFullPage();

      bloc.add(const AudioNotesListEvent.loadMore());
      final notes = await loaded((notes) => notes.length == 25);
      expect(notes.map((e) => e.id), [for (var i = 0; i < 25; i++) 'n$i']);
      expect(
        bloc.state,
        AudioNotesListState.loaded(notes, hasReachedEnd: true),
      );

      bloc.add(const AudioNotesListEvent.loadMore());
      await Future<void>.delayed(Duration.zero);
      expect(calls, [0, 20]);
    });

    test('two loadMore in a row send one request', () async {
      final second = Completer<Either<Failure, List<AudioNote>>>();
      stub(
        (offset) => offset == 0 ? Future.value(ok(page(0, 20))) : second.future,
      );
      await startWithFullPage();

      bloc
        ..add(const AudioNotesListEvent.loadMore())
        ..add(const AudioNotesListEvent.loadMore());
      await Future<void>.delayed(Duration.zero);
      second.complete(ok(page(20, 20)));
      await loaded((notes) => notes.length == 40);
      expect(calls, [0, 20]);
    });

    test('a page that lands after refresh is dropped', () async {
      final second = Completer<Either<Failure, List<AudioNote>>>();
      stub(
        (offset) => offset == 0 ? Future.value(ok(page(0, 20))) : second.future,
      );
      await startWithFullPage();

      bloc.add(const AudioNotesListEvent.loadMore());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AudioNotesListEvent.refreshed());
      await loaded((notes) => notes.length == 20);
      second.complete(ok(page(20, 20)));
      await Future<void>.delayed(Duration.zero);

      expect(
        bloc.state,
        AudioNotesListState.loaded(page(0, 20), hasReachedEnd: false),
      );
    });

    test('rows repeated across pages are kept once', () async {
      // A note recorded meanwhile shifts the offset by one.
      stub((offset) async => ok(offset == 0 ? page(0, 20) : page(19, 5)));
      await startWithFullPage();

      bloc.add(const AudioNotesListEvent.loadMore());
      final notes = await loaded((notes) => notes.length > 20);
      expect(notes.map((e) => e.id), [for (var i = 0; i < 24; i++) 'n$i']);
    });

    test('failure clears the spinner and keeps the notes', () async {
      stub(
        (offset) async =>
            offset == 0 ? ok(page(0, 20)) : const Left(UnexpectedFailure('x')),
      );
      await startWithFullPage();

      bloc.add(const AudioNotesListEvent.loadMore());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state,
        AudioNotesListState.loaded(page(0, 20), hasReachedEnd: false),
      );
    });
  });
}
