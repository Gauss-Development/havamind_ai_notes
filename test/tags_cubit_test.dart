import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/tags/data/datasources/tags_remote_data_source.dart';
import 'package:sample/features/tags/data/repositories/tags_repository_impl.dart';
import 'package:sample/features/tags/domain/entities/note_tag.dart';
import 'package:sample/features/tags/domain/repositories/tags_repository.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';

class _MockRepo extends Mock implements TagsRepository {}

class _MockRemote extends Mock implements TagsRemoteDataSource {}

NoteTag _tag(String id) => NoteTag(
  id: id,
  userId: 'u1',
  name: 'tag $id',
  createdAt: DateTime.utc(2026),
);

void main() {
  group('TagsCubit', () {
    late _MockRepo repo;
    late TagsCubit cubit;

    setUp(() {
      repo = _MockRepo();
      when(
        () => repo.listTags(),
      ).thenAnswer((_) async => Right([_tag('a'), _tag('b')]));
      cubit = TagsCubit(repository: repo);
    });

    tearDown(() => cubit.close());

    Future<void> givenLoaded() => cubit.load();

    test('load: loading flag, then the tags', () async {
      final reply = Completer<Either<Failure, List<NoteTag>>>();
      when(() => repo.listTags()).thenAnswer((_) => reply.future);

      final loading = cubit.load();
      expect(cubit.state, const TagsState(isLoading: true));
      reply.complete(Right([_tag('a')]));
      await loading;
      expect(cubit.state, TagsState(tags: [_tag('a')]));
    });

    test('load failure: error, previous tags kept', () async {
      await givenLoaded();
      when(
        () => repo.listTags(),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      await cubit.load();
      expect(
        cubit.state,
        TagsState(tags: [_tag('a'), _tag('b')], error: 'offline'),
      );
    });

    test('create appends the new tag', () async {
      await givenLoaded();
      when(() => repo.createTag('c')).thenAnswer((_) async => Right(_tag('c')));
      await cubit.create('c');
      expect(cubit.state.tags, [_tag('a'), _tag('b'), _tag('c')]);
      expect(cubit.state.error, isNull);
    });

    test('create failure: error, tags unchanged', () async {
      await givenLoaded();
      when(
        () => repo.createTag(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('duplicate')));
      await cubit.create('a');
      expect(
        cubit.state,
        TagsState(tags: [_tag('a'), _tag('b')], error: 'duplicate'),
      );
    });

    test('the next successful change clears the error', () async {
      await givenLoaded();
      when(
        () => repo.createTag(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('duplicate')));
      await cubit.create('a');
      when(() => repo.createTag('c')).thenAnswer((_) async => Right(_tag('c')));
      await cubit.create('c');
      expect(cubit.state.error, isNull);
    });

    test('delete removes the tag', () async {
      await givenLoaded();
      when(
        () => repo.deleteTag('a'),
      ).thenAnswer((_) async => const Right(unit));
      await cubit.delete('a');
      expect(cubit.state.tags, [_tag('b')]);
    });

    test('delete failure: error, tag kept', () async {
      await givenLoaded();
      when(
        () => repo.deleteTag(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      await cubit.delete('a');
      expect(
        cubit.state,
        TagsState(tags: [_tag('a'), _tag('b')], error: 'offline'),
      );
    });

    test('setTagsForNote saves the ids, state unchanged', () async {
      await givenLoaded();
      final before = cubit.state;
      when(
        () => repo.setTagsForNote(any(), any()),
      ).thenAnswer((_) async => const Right(unit));
      await cubit.setTagsForNote('n1', ['a', 'b']);
      verify(() => repo.setTagsForNote('n1', ['a', 'b'])).called(1);
      expect(cubit.state, before);
    });

    test('setTagsForNote failure → error', () async {
      await givenLoaded();
      when(
        () => repo.setTagsForNote(any(), any()),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      await cubit.setTagsForNote('n1', ['a']);
      expect(cubit.state.error, 'offline');
      expect(cubit.state.tags, [_tag('a'), _tag('b')]);
    });

    test('getTagIdsForNote: ids, or empty on failure', () async {
      when(
        () => repo.getTagIdsForNote('n1'),
      ).thenAnswer((_) async => const Right(['a']));
      expect(await cubit.getTagIdsForNote('n1'), ['a']);

      when(
        () => repo.getTagIdsForNote('n2'),
      ).thenAnswer((_) async => const Left(UnexpectedFailure('offline')));
      expect(await cubit.getTagIdsForNote('n2'), isEmpty);
    });
  });

  group('TagsRepositoryImpl', () {
    late _MockRemote remote;
    late TagsRepositoryImpl repo;

    setUp(() {
      remote = _MockRemote();
      repo = TagsRepositoryImpl(remote: remote);
    });

    test('createTag trims the name', () async {
      when(() => remote.createTag('work')).thenAnswer((_) async => _tag('w'));
      expect(
        await repo.createTag('  work '),
        Right<Failure, NoteTag>(_tag('w')),
      );
    });

    test('createTag with a blank name fails without a server call', () async {
      final failure = (await repo.createTag('   ')).fold((f) => f, (_) => null);
      expect(failure, const UnexpectedFailure('Tag name cannot be empty'));
      verifyNever(() => remote.createTag(any()));
    });

    test('remote errors → Left', () async {
      when(() => remote.createTag(any())).thenThrow(Exception('x'));
      when(() => remote.deleteTag(any())).thenThrow(Exception('x'));
      when(() => remote.setTagsForNote(any(), any())).thenThrow(Exception('x'));
      when(() => remote.listTags()).thenThrow(Exception('x'));
      expect(
        (await repo.createTag('a')).fold((f) => f, (_) => null),
        isA<ServerFailure>(),
      );
      expect(
        (await repo.deleteTag('a')).fold((f) => f, (_) => null),
        isA<ServerFailure>(),
      );
      expect(
        (await repo.setTagsForNote('n', ['a'])).fold((f) => f, (_) => null),
        isA<ServerFailure>(),
      );
      expect(
        (await repo.listTags()).fold((f) => f, (_) => null),
        isA<UnexpectedFailure>(),
      );
    });
  });
}
