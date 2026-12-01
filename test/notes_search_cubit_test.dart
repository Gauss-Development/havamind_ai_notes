import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/note_search_hit.dart';
import 'package:sample/features/audio_notes/domain/repositories/audio_notes_repository.dart';
import 'package:sample/features/audio_notes/domain/usecases/search_notes_usecase.dart';
import 'package:sample/features/search/presentation/cubit/notes_search_cubit.dart';

class _MockRepo extends Mock implements AudioNotesRepository {}

NoteSearchHit _hit(String id) => NoteSearchHit(
  note: AudioNote(
    id: id,
    userId: 'u1',
    title: id,
    audioPath: null,
    durationSeconds: 1,
    status: AudioNoteStatus.completed,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  matchType: NoteSearchMatchType.title,
);

void main() {
  late _MockRepo repo;
  late NotesSearchCubit cubit;
  final replies = <String, Completer<Either<Failure, List<NoteSearchHit>>>>{};

  setUp(() {
    repo = _MockRepo();
    replies.clear();
    when(
      () => repo.searchNotes(
        query: any(named: 'query'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((inv) {
      final q = inv.namedArguments[#query] as String;
      return replies.putIfAbsent(q, Completer.new).future;
    });
    cubit = NotesSearchCubit(SearchNotesUseCase(repo));
  });

  tearDown(() => cubit.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('trimmed query goes loading → results', () async {
    final done = cubit.search('  sync ');
    expect(cubit.state, const NotesSearchState.loading('sync'));
    replies['sync']!.complete(Right([_hit('a')]));
    await done;
    expect(cubit.state, NotesSearchState.results('sync', [_hit('a')]));
  });

  test('a reply to a replaced query is dropped', () async {
    unawaited(cubit.search('sy'));
    unawaited(cubit.search('sync'));
    replies['sync']!.complete(Right([_hit('new')]));
    await settle();
    replies['sy']!.complete(Right([_hit('old')]));
    await settle();
    expect(cubit.state, NotesSearchState.results('sync', [_hit('new')]));
  });

  test('empty query goes idle and drops the pending reply', () async {
    unawaited(cubit.search('sync'));
    await cubit.search('   ');
    replies['sync']!.complete(Right([_hit('a')]));
    await settle();
    expect(cubit.state, const NotesSearchState.idle());
  });

  test('failure, then retry reruns the same query', () async {
    unawaited(cubit.search('sync'));
    replies['sync']!.complete(const Left(UnexpectedFailure('down')));
    await settle();
    expect(cubit.state, const NotesSearchState.failure('sync', 'down'));

    replies.clear();
    final retry = cubit.retry();
    replies['sync']!.complete(Right([_hit('a')]));
    await retry;
    expect(cubit.state, NotesSearchState.results('sync', [_hit('a')]));
  });
}
