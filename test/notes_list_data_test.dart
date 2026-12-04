import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/features/audio_notes/data/datasources/audio_notes_local_data_source.dart';
import 'package:sample/features/audio_notes/data/datasources/audio_notes_remote_data_source.dart';
import 'package:sample/features/audio_notes/data/datasources/audio_storage_data_source.dart';
import 'package:sample/features/audio_notes/data/models/audio_note_mapper.dart';
import 'package:sample/features/audio_notes/data/repositories/audio_notes_repository_impl.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/bloc/notes_filter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockRemote extends Mock implements AudioNotesRemoteDataSource {}

class _MockStorage extends Mock implements AudioStorageDataSource {}

class _MockSupabaseClient extends Mock implements SupabaseClient {}

Map<String, dynamic> _row({Object? embed, String? type}) => {
  'id': 'n1',
  'user_id': 'u1',
  'title': 'Weekly sync',
  'audio_path': null,
  'duration_seconds': 754,
  'status': 'completed',
  'created_at': '2026-11-29T10:00:00Z',
  'updated_at': '2026-11-29T10:00:00Z',
  'meeting_type': type,
  'startup_analyses': embed,
};

AudioNote _note(String id, {MeetingType? type, String? summary}) => AudioNote(
  id: id,
  userId: 'u1',
  title: id,
  audioPath: null,
  durationSeconds: 60,
  status: AudioNoteStatus.completed,
  createdAt: DateTime.utc(2026, 11, 29),
  updatedAt: DateTime.utc(2026, 11, 29),
  meetingType: type,
  summaryPreview: summary,
);

void main() {
  group('AudioNoteMapper summary embed', () {
    test('one-to-one object, list and missing embed', () {
      final note = AudioNoteMapper.fromRow(
        _row(embed: {'short_summary': 'Agreed on Friday.'}, type: 'pitch'),
      );
      expect(note.summaryPreview, 'Agreed on Friday.');
      expect(note.meetingType, MeetingType.pitch);
      expect(
        AudioNoteMapper.summaryPreviewFromEmbed([
          {'short_summary': 'From a list'},
        ]),
        'From a list',
      );
      expect(AudioNoteMapper.summaryPreviewFromEmbed(null), isNull);
      expect(AudioNoteMapper.summaryPreviewFromEmbed(const []), isNull);
      expect(
        AudioNoteMapper.summaryPreviewFromEmbed({'short_summary': null}),
        isNull,
      );
    });

    test('takes the first non-empty line, trimmed', () {
      expect(
        AudioNoteMapper.summaryPreviewFromEmbed({
          'short_summary': '\n  First line.  \nSecond line.',
        }),
        'First line.',
      );
      expect(
        AudioNoteMapper.summaryPreviewFromEmbed({'short_summary': '  \n '}),
        isNull,
      );
    });
  });

  group('NotesFilter', () {
    test('toggles and the All state', () {
      const all = NotesFilter();
      expect(all.isAll, isTrue);

      final pitch = all.toggleType(MeetingType.pitch);
      expect(pitch.meetingType, MeetingType.pitch);
      expect(pitch.toggleType(MeetingType.pitch).isAll, isTrue);
      expect(
        pitch.toggleType(MeetingType.other).meetingType,
        MeetingType.other,
      );

      final combined = pitch.toggleFavorites().toggleTag('t1');
      expect(combined.favoritesOnly, isTrue);
      expect(combined.tagIds, {'t1'});
      expect(combined.toggleTag('t1').tagIds, isEmpty);
      expect(combined, pitch.toggleTag('t1').toggleFavorites());
    });

    test('params carry every part, empty tags as null', () {
      final p = const NotesFilter(
        favoritesOnly: true,
        meetingType: MeetingType.clientMeeting,
        tagIds: {'t1'},
      ).params(limit: 20, offset: 40);
      expect(p.limit, 20);
      expect(p.offset, 40);
      expect(p.favoritesOnly, isTrue);
      expect(p.meetingType, MeetingType.clientMeeting);
      expect(p.tagIds, ['t1']);
      expect(const NotesFilter().params(limit: 20).tagIds, isNull);
    });
  });

  group('offline cache', () {
    late _MockRemote remote;
    late AudioNotesLocalDataSource local;
    late AudioNotesRepositoryImpl repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      remote = _MockRemote();
      local = AudioNotesLocalDataSource(await SharedPreferences.getInstance());
      repo = AudioNotesRepositoryImpl(
        remote: remote,
        storage: _MockStorage(),
        client: _MockSupabaseClient(),
        pending: PendingRecordingsLocalDataSource(
          recordingsDir: () async => Directory.systemTemp,
          currentUserId: () => null,
        ),
        local: local,
      );
    });

    void stubList(Future<List<AudioNote>> Function() answer) => when(
      () => remote.listForCurrentUser(
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
        tagIds: any(named: 'tagIds'),
        meetingType: any(named: 'meetingType'),
        favoritesOnly: any(named: 'favoritesOnly'),
      ),
    ).thenAnswer((_) => answer());

    test('keeps meeting type and summary across a round trip', () async {
      final note = _note('n1', type: MeetingType.pitch, summary: 'Short.');
      await local.cacheNotes([note]);
      expect(local.getCachedNotes(), [note]);
    });

    test('a filtered page is neither cached nor served from cache', () async {
      final unfiltered = _note('all');
      await local.cacheNotes([unfiltered]);

      stubList(() async => [_note('pitch', type: MeetingType.pitch)]);
      await repo.listNotes(meetingType: MeetingType.pitch);
      expect(local.getCachedNotes(), [unfiltered]);

      stubList(() async => throw Exception('offline'));
      final offlineFiltered = await repo.listNotes(favoritesOnly: true);
      expect(offlineFiltered.isLeft(), isTrue);
      final offlineAll = await repo.listNotes();
      expect(offlineAll.getOrElse(() => []), [unfiltered]);
    });
  });
}
