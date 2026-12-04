import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/favorites/data/datasources/favorites_remote_data_source.dart';
import 'package:sample/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:sample/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:sample/features/favorites/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:sample/features/favorites/domain/usecases/list_favorites_usecase.dart';
import 'package:sample/features/favorites/domain/usecases/toggle_favorite_usecase.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';

class _MockRepo extends Mock implements FavoritesRepository {}

class _MockRemote extends Mock implements FavoritesRemoteDataSource {}

AudioNote _note(String id) => AudioNote(
  id: id,
  userId: 'u1',
  title: id,
  audioPath: null,
  durationSeconds: 60,
  status: AudioNoteStatus.completed,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

void main() {
  group('FavoritesBloc', () {
    late _MockRepo repo;
    late FavoritesBloc bloc;
    late List<FavoritesState> states;

    /// Server state the next fetch returns.
    void givenServer(List<String> ids) {
      when(
        () => repo.getFavoriteNoteIds(),
      ).thenAnswer((_) async => Right(ids.toSet()));
      when(
        () => repo.listFavorites(),
      ).thenAnswer((_) async => Right(ids.map(_note).toList()));
    }

    FavoritesState loaded(List<String> noteIds, Set<String> favoriteIds) =>
        FavoritesState.loaded(
          notes: noteIds.map(_note).toList(),
          favoriteIds: favoriteIds,
        );

    setUp(() {
      repo = _MockRepo();
      givenServer(['a']);
      bloc = FavoritesBloc(
        listFavorites: ListFavoritesUseCase(repo),
        getFavoriteIds: GetFavoriteIdsUseCase(repo),
        toggleFavorite: ToggleFavoriteUseCase(repo),
      );
      states = [];
      bloc.stream.listen(states.add);
    });

    tearDown(() => bloc.close());

    Future<void> start() async {
      bloc.add(const FavoritesEvent.started());
      await pumpEventQueue();
      states.clear();
    }

    test('started: loading → loaded notes and ids', () async {
      bloc.add(const FavoritesEvent.started());
      await pumpEventQueue();
      expect(states, [
        const FavoritesState.loading(),
        loaded(['a'], {'a'}),
      ]);
    });

    test('started: list failure → failure with message', () async {
      when(
        () => repo.listFavorites(),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      bloc.add(const FavoritesEvent.started());
      await pumpEventQueue();
      expect(states, [
        const FavoritesState.loading(),
        const FavoritesState.failure('offline'),
      ]);
    });

    test(
      'started: ids failure does not show favorites as unfavorited',
      () async {
        when(
          () => repo.getFavoriteNoteIds(),
        ).thenAnswer((_) async => const Left(UnexpectedFailure('offline')));
        bloc.add(const FavoritesEvent.started());
        await pumpEventQueue();
        final heartsMatchNotes = bloc.state.maybeWhen(
          loaded: (notes, ids) => notes.every((n) => ids.contains(n.id)),
          orElse: () => true,
        );
        expect(heartsMatchNotes, isTrue, reason: '${bloc.state}');
      },
    );

    test('refreshed: reloads without a loading state', () async {
      await start();
      givenServer(['a', 'b']);
      bloc.add(const FavoritesEvent.refreshed());
      await pumpEventQueue();
      expect(states, [
        loaded(['a', 'b'], {'a', 'b'}),
      ]);
    });

    test('refreshed: failure replaces the list', () async {
      await start();
      when(
        () => repo.listFavorites(),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      bloc.add(const FavoritesEvent.refreshed());
      await pumpEventQueue();
      expect(states, [const FavoritesState.failure('offline')]);
    });

    test('toggle on: heart fills at once, then the server list', () async {
      await start();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => repo.toggleFavorite('b')).thenAnswer((_) => reply.future);

      bloc.add(const FavoritesEvent.toggled('b'));
      await pumpEventQueue();
      expect(states, [
        loaded(['a'], {'a', 'b'}),
      ]);

      givenServer(['a', 'b']);
      reply.complete(const Right(unit));
      await pumpEventQueue();
      expect(states.last, loaded(['a', 'b'], {'a', 'b'}));
      verify(() => repo.toggleFavorite('b')).called(1);
    });

    test('toggle off: heart empties at once', () async {
      await start();
      when(() => repo.toggleFavorite('a')).thenAnswer((_) async {
        givenServer([]);
        return const Right(unit);
      });

      bloc.add(const FavoritesEvent.toggled('a'));
      await pumpEventQueue();
      expect(states, [
        loaded(['a'], {}),
        loaded([], {}),
      ]);
    });

    test('toggle failure: reverts to the server state', () async {
      await start();
      when(
        () => repo.toggleFavorite('b'),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));

      bloc.add(const FavoritesEvent.toggled('b'));
      await pumpEventQueue();
      expect(states, [
        loaded(['a'], {'a', 'b'}),
        loaded(['a'], {'a'}),
      ]);
    });

    test('toggle before load: no server call, loads instead', () async {
      bloc.add(const FavoritesEvent.toggled('a'));
      await pumpEventQueue();
      expect(states, [
        loaded(['a'], {'a'}),
      ]);
      verifyNever(() => repo.toggleFavorite(any()));
    });

    test('toggle while loading: no server call', () async {
      final reply = Completer<Either<Failure, List<AudioNote>>>();
      when(() => repo.listFavorites()).thenAnswer((_) => reply.future);
      bloc.add(const FavoritesEvent.started());
      await pumpEventQueue();
      expect(bloc.state, const FavoritesState.loading());

      bloc.add(const FavoritesEvent.toggled('a'));
      await pumpEventQueue();
      reply.complete(Right([_note('a')]));
      await pumpEventQueue();
      verifyNever(() => repo.toggleFavorite(any()));
      expect(bloc.state, loaded(['a'], {'a'}));
    });

    test('toggle after a failed load: no server call, retries', () async {
      when(
        () => repo.listFavorites(),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      await start();
      expect(bloc.state, const FavoritesState.failure('offline'));

      givenServer(['a']);
      bloc.add(const FavoritesEvent.toggled('a'));
      await pumpEventQueue();
      verifyNever(() => repo.toggleFavorite(any()));
      expect(states, [
        loaded(['a'], {'a'}),
      ]);
    });
  });

  group('FavoritesRepositoryImpl.toggleFavorite', () {
    late _MockRemote remote;
    late FavoritesRepositoryImpl repo;

    setUp(() {
      remote = _MockRemote();
      when(() => remote.addFavorite(any())).thenAnswer((_) async {});
      when(() => remote.removeFavorite(any())).thenAnswer((_) async {});
      repo = FavoritesRepositoryImpl(remote: remote);
    });

    test('not a favorite yet → add', () async {
      when(() => remote.isFavorite('n1')).thenAnswer((_) async => false);
      expect(await repo.toggleFavorite('n1'), const Right<Failure, Unit>(unit));
      verify(() => remote.addFavorite('n1')).called(1);
      verifyNever(() => remote.removeFavorite(any()));
    });

    test('already a favorite → remove', () async {
      when(() => remote.isFavorite('n1')).thenAnswer((_) async => true);
      expect(await repo.toggleFavorite('n1'), const Right<Failure, Unit>(unit));
      verify(() => remote.removeFavorite('n1')).called(1);
      verifyNever(() => remote.addFavorite(any()));
    });

    test('remote error → ServerFailure', () async {
      when(() => remote.isFavorite(any())).thenThrow(Exception('offline'));
      final failure = (await repo.toggleFavorite(
        'n1',
      )).fold((f) => f, (_) => null);
      expect(failure, isA<ServerFailure>());
    });

    test('list and ids errors → UnexpectedFailure', () async {
      when(() => remote.listFavoriteNotes()).thenThrow(Exception('x'));
      when(() => remote.getFavoriteNoteIds()).thenThrow(Exception('x'));
      expect(
        (await repo.listFavorites()).fold((f) => f, (_) => null),
        isA<UnexpectedFailure>(),
      );
      expect(
        (await repo.getFavoriteNoteIds()).fold((f) => f, (_) => null),
        isA<UnexpectedFailure>(),
      );
    });
  });
}
