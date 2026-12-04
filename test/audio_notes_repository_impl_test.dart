import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/data/datasources/audio_notes_remote_data_source.dart';
import 'package:sample/features/audio_notes/data/datasources/audio_storage_data_source.dart';
import 'package:sample/features/audio_notes/data/repositories/audio_notes_repository_impl.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/note_search_hit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockRemote extends Mock implements AudioNotesRemoteDataSource {}

class _MockStorage extends Mock implements AudioStorageDataSource {}

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoTrue extends Mock implements GoTrueClient {}

void main() {
  setUpAll(() {
    registerFallbackValue(File('fallback.m4a'));
    registerFallbackValue(AudioNoteStatus.draft);
  });

  late _MockRemote remote;
  late _MockStorage storage;
  late _MockSupabaseClient client;
  late _MockGoTrue auth;
  late AudioNotesRepositoryImpl repo;

  const testUser = User(
    id: 'user-1',
    appMetadata: {},
    userMetadata: null,
    aud: 'authenticated',
    createdAt: '2025-01-01T00:00:00Z',
  );

  AudioNote noteForId(String id) => AudioNote(
    id: id,
    userId: 'user-1',
    title: 't',
    audioPath: 'user-1/$id/audio.m4a',
    durationSeconds: 10,
    status: AudioNoteStatus.uploaded,
    createdAt: DateTime.utc(2025),
    updatedAt: DateTime.utc(2025),
  );

  setUp(() {
    remote = _MockRemote();
    storage = _MockStorage();
    client = _MockSupabaseClient();
    auth = _MockGoTrue();
    when(() => client.auth).thenReturn(auth);
    repo = AudioNotesRepositoryImpl(
      remote: remote,
      storage: storage,
      client: client,
      pending: PendingRecordingsLocalDataSource(
        recordingsDir: () async => Directory.systemTemp,
        currentUserId: () => null,
      ),
    );
  });

  group('saveRecording', () {
    test('uploads to storage and invokes edge function', () async {
      when(() => auth.currentUser).thenReturn(testUser);
      final dir = Directory.systemTemp.createTempSync('audio_notes_test_');
      final file = File('${dir.path}/rec.m4a')..writeAsStringSync('x');
      final label = File('${dir.path}/rec.json')..writeAsStringSync('{}');

      when(
        () => storage.uploadObject(
          objectPath: any(named: 'objectPath'),
          file: any(named: 'file'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => remote.insertDraft(
          id: any(named: 'id'),
          userId: any(named: 'userId'),
          title: any(named: 'title'),
          audioPath: any(named: 'audioPath'),
          durationSeconds: any(named: 'durationSeconds'),
          templateId: any(named: 'templateId'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => remote.updateStatus(
          any(),
          any(),
          clearLastProcessingError: any(named: 'clearLastProcessingError'),
        ),
      ).thenAnswer((_) async {});

      when(() => remote.invokeProcessing(any())).thenAnswer((_) async {});

      when(() => remote.fetchById(any())).thenAnswer((invocation) async {
        final id = invocation.positionalArguments[0] as String;
        return noteForId(id);
      });

      final result = await repo.saveRecording(
        localFilePath: file.path,
        durationSeconds: 10,
        templateId: 'founder_pitch',
      );

      expect(result.isRight(), true);
      expect(await file.exists(), false);
      expect(await label.exists(), false);
      verify(
        () => storage.uploadObject(
          objectPath: any(named: 'objectPath'),
          file: any(named: 'file'),
        ),
      ).called(1);
      verify(() => remote.invokeProcessing(any())).called(1);

      await dir.delete(recursive: true);
    });

    test(
      'holds the take while uploading, keeps it when upload fails',
      () async {
        when(() => auth.currentUser).thenReturn(testUser);
        final dir = Directory.systemTemp.createTempSync('audio_notes_pending_');
        addTearDown(() => dir.deleteSync(recursive: true));
        final pending = PendingRecordingsLocalDataSource(
          recordingsDir: () async => dir,
          currentUserId: () => testUser.id,
        );
        final repo = AudioNotesRepositoryImpl(
          remote: remote,
          storage: storage,
          client: client,
          pending: pending,
        );
        final path = '${dir.path}/rec.m4a';
        await pending.register(path, templateId: 'founder_pitch');
        File(path).writeAsStringSync('x');
        // The recording page closed mid-upload and let go of the take.
        pending.release(path);

        final started = Completer<void>();
        final finish = Completer<void>();
        when(
          () => storage.uploadObject(
            objectPath: any(named: 'objectPath'),
            file: any(named: 'file'),
          ),
        ).thenAnswer((_) async {
          started.complete();
          await finish.future;
          throw Exception('offline');
        });

        final result = repo.processLocalAudioNote(
          localFilePath: path,
          durationSeconds: 10,
          templateId: 'founder_pitch',
        );
        await started.future;
        expect(await pending.list(), isEmpty);

        finish.complete();
        expect((await result).isLeft(), true);
        expect((await pending.list()).single.path, path);
      },
    );

    test('marks failed when edge function throws', () async {
      when(() => auth.currentUser).thenReturn(testUser);
      final dir = Directory.systemTemp.createTempSync('audio_notes_test_fail_');
      final file = File('${dir.path}/rec.m4a')..writeAsStringSync('x');

      when(
        () => storage.uploadObject(
          objectPath: any(named: 'objectPath'),
          file: any(named: 'file'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => remote.insertDraft(
          id: any(named: 'id'),
          userId: any(named: 'userId'),
          title: any(named: 'title'),
          audioPath: any(named: 'audioPath'),
          durationSeconds: any(named: 'durationSeconds'),
          templateId: any(named: 'templateId'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => remote.updateStatus(
          any(),
          any(),
          clearLastProcessingError: any(named: 'clearLastProcessingError'),
          lastProcessingError: any(named: 'lastProcessingError'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => remote.invokeProcessing(any()),
      ).thenThrow(Exception('edge function error'));

      final result = await repo.saveRecording(
        localFilePath: file.path,
        durationSeconds: 5,
        templateId: 'founder_pitch',
      );

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ServerFailure>()),
        (_) => fail('expected Left'),
      );
      expect(await file.exists(), false);
      verify(
        () => remote.updateStatus(
          any(),
          AudioNoteStatus.failed,
          lastProcessingError: any(named: 'lastProcessingError'),
        ),
      ).called(1);

      await dir.delete(recursive: true);
    });

    test('returns AuthFailure when not signed in', () async {
      when(() => auth.currentUser).thenReturn(null);
      final result = await repo.saveRecording(
        localFilePath: '/tmp/missing.m4a',
        durationSeconds: 1,
        templateId: 'founder_pitch',
      );
      expect(
        result,
        const Left<Failure, AudioNote>(AuthFailure('Authentication required')),
      );
    });
  });

  group('processLocalAudioNote keeps the recording until the row exists', () {
    late Directory dir;
    late File file;

    setUp(() {
      when(() => auth.currentUser).thenReturn(testUser);
      dir = Directory.systemTemp.createTempSync('audio_notes_keep_');
      file = File('${dir.path}/rec.m4a')..writeAsStringSync('x');
      when(
        () => storage.uploadObject(
          objectPath: any(named: 'objectPath'),
          file: any(named: 'file'),
        ),
      ).thenAnswer((_) async {});
      when(() => storage.removeObject(any())).thenAnswer((_) async {});
      when(
        () => remote.insertDraft(
          id: any(named: 'id'),
          userId: any(named: 'userId'),
          title: any(named: 'title'),
          audioPath: any(named: 'audioPath'),
          durationSeconds: any(named: 'durationSeconds'),
          templateId: any(named: 'templateId'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => remote.updateStatus(
          any(),
          any(),
          clearLastProcessingError: any(named: 'clearLastProcessingError'),
          lastProcessingError: any(named: 'lastProcessingError'),
        ),
      ).thenAnswer((_) async {});
      when(() => remote.invokeProcessing(any())).thenAnswer((_) async {});
    });

    tearDown(() => dir.deleteSync(recursive: true));

    Future<Either<Failure, AudioNote>> process() => repo.processLocalAudioNote(
      localFilePath: file.path,
      durationSeconds: 5,
      templateId: 'meeting',
    );

    test('upload failure keeps the file and creates no row', () async {
      when(
        () => storage.uploadObject(
          objectPath: any(named: 'objectPath'),
          file: any(named: 'file'),
        ),
      ).thenThrow(const SocketException('offline'));

      final result = await process();

      expect(result.isLeft(), isTrue);
      expect(file.existsSync(), isTrue);
      verifyNever(
        () => remote.insertDraft(
          id: any(named: 'id'),
          userId: any(named: 'userId'),
          title: any(named: 'title'),
          audioPath: any(named: 'audioPath'),
          durationSeconds: any(named: 'durationSeconds'),
          templateId: any(named: 'templateId'),
        ),
      );
    });

    test('insertDraft failure keeps the file and removes the blob', () async {
      when(
        () => remote.insertDraft(
          id: any(named: 'id'),
          userId: any(named: 'userId'),
          title: any(named: 'title'),
          audioPath: any(named: 'audioPath'),
          durationSeconds: any(named: 'durationSeconds'),
          templateId: any(named: 'templateId'),
        ),
      ).thenThrow(Exception('insert failed'));

      final result = await process();

      expect(result.isLeft(), isTrue);
      expect(file.existsSync(), isTrue);
      verify(() => storage.removeObject(any())).called(1);
    });

    test(
      'failure after processing started does not mark the note failed',
      () async {
        when(
          () => remote.fetchById(any()),
        ).thenThrow(Exception('fetch failed'));

        final result = await process();

        expect(result.isLeft(), isTrue);
        expect(file.existsSync(), isFalse);
        verifyNever(
          () => remote.updateStatus(
            any(),
            AudioNoteStatus.failed,
            lastProcessingError: any(named: 'lastProcessingError'),
          ),
        );
      },
    );
  });

  group('searchNotes', () {
    test('returns hits from remote data source', () async {
      final note = noteForId('note-search');
      final hit = NoteSearchHit(
        note: note,
        matchType: NoteSearchMatchType.transcript,
        excerpt: '…found in transcript…',
      );

      when(
        () => remote.searchNotes(query: 'found', limit: 20),
      ).thenAnswer((_) async => [hit]);

      final result = await repo.searchNotes(query: 'found');

      expect(result.isRight(), true);
      result.fold((_) => fail('expected Right'), (hits) => expect(hits, [hit]));
      verify(() => remote.searchNotes(query: 'found', limit: 20)).called(1);
    });

    test('maps remote errors to UnexpectedFailure', () async {
      when(
        () => remote.searchNotes(
          query: any(named: 'query'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(Exception('rpc failed'));

      final result = await repo.searchNotes(query: 'test');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<UnexpectedFailure>()),
        (_) => fail('expected Left'),
      );
    });
  });

  group('deleteNote', () {
    test('removes storage object then row', () async {
      final n = noteForId('note-1');
      when(() => remote.fetchById('note-1')).thenAnswer((_) async => n);
      when(() => storage.removeObject(n.audioPath!)).thenAnswer((_) async {});
      when(() => remote.deleteRow('note-1')).thenAnswer((_) async {});

      final result = await repo.deleteNote('note-1');

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => remote.fetchById('note-1')).called(1);
      verify(() => storage.removeObject(n.audioPath!)).called(1);
      verify(() => remote.deleteRow('note-1')).called(1);
    });
  });

  group('changeMeetingType', () {
    test('invokes processing with the type id', () async {
      when(
        () => remote.invokeProcessing('n1', meetingType: 'client_meeting'),
      ).thenAnswer((_) async {});

      final result = await repo.changeMeetingType(
        noteId: 'n1',
        type: MeetingType.clientMeeting,
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => remote.invokeProcessing('n1', meetingType: 'client_meeting'),
      ).called(1);
    });

    test('server error → ServerFailure, status untouched', () async {
      when(
        () => remote.invokeProcessing('n1', meetingType: 'pitch'),
      ).thenThrow(Exception('NO_TRANSCRIPT'));

      final result = await repo.changeMeetingType(
        noteId: 'n1',
        type: MeetingType.pitch,
      );

      expect(result, const Left<Failure, Unit>(ServerFailure('NO_TRANSCRIPT')));
      verifyNever(
        () => remote.updateStatus(
          any(),
          any(),
          lastProcessingError: any(named: 'lastProcessingError'),
        ),
      );
    });
  });
}
