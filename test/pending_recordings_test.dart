import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/constants/audio_notes_constants.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/cubit/pending_recordings_cubit.dart';

class _MockProcessLocalAudioNote extends Mock
    implements ProcessLocalAudioNoteUseCase {}

/// One ISO-BMFF box: 32-bit size, 4-char type, payload.
Uint8List _box(String type, List<int> payload) {
  final b = BytesBuilder()
    ..add((ByteData(4)..setUint32(0, 8 + payload.length)).buffer.asUint8List())
    ..add(ascii.encode(type))
    ..add(payload);
  return b.toBytes();
}

/// mvhd payload: version, flags, times, timescale, duration.
List<int> _mvhd({required int timescale, required int duration, int v = 0}) {
  final d = ByteData(v == 1 ? 32 : 20)..setUint8(0, v);
  if (v == 1) {
    d
      ..setUint32(20, timescale)
      ..setUint64(24, duration);
  } else {
    d
      ..setUint32(12, timescale)
      ..setUint32(16, duration);
  }
  return d.buffer.asUint8List();
}

/// ftyp, mdat, then moov at the end, as the recorders write on stop.
List<int> _m4a({int timescale = 16000, int duration = 16000 * 90, int v = 0}) =>
    [
      ..._box('ftyp', ascii.encode('M4A isom')),
      ..._box('mdat', List.filled(64, 7)),
      ..._box('moov', [
        ..._box('mvhd', _mvhd(timescale: timescale, duration: duration, v: v)),
        ..._box('trak', List.filled(16, 0)),
      ]),
    ];

/// Killed mid-recording: mdat still open (declared bigger), no moov.
List<int> _cutOff() => [
  ..._box('ftyp', ascii.encode('M4A isom')),
  ...(ByteData(4)..setUint32(0, 1 << 20)).buffer.asUint8List(),
  ...ascii.encode('mdat'),
  ...List.filled(64, 7),
];

void main() {
  late Directory dir;
  late String? userId;
  late PendingRecordingsLocalDataSource pending;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('pending_recordings_test_');
    userId = 'u1';
    pending = PendingRecordingsLocalDataSource(
      recordingsDir: () async => dir,
      currentUserId: () => userId,
    );
  });

  tearDown(() => dir.deleteSync(recursive: true));

  /// A take written by [PendingRecordingsLocalDataSource.register] and
  /// then finished with [bytes]; the label's date is set explicitly.
  Future<String> take(
    String name,
    List<int> bytes, {
    DateTime? createdAt,
    String template = 'meeting',
    String owner = 'u1',
  }) async {
    final path = '${dir.path}/$name.m4a';
    File(path).writeAsBytesSync(bytes);
    File(PendingRecordingsLocalDataSource.labelPath(path)).writeAsStringSync(
      jsonEncode({
        'userId': owner,
        'templateId': template,
        'createdAt': (createdAt ?? DateTime.utc(2026, 12, 4)).toIso8601String(),
      }),
    );
    return path;
  }

  group('readMp4DurationSeconds', () {
    Future<int?> read(List<int> bytes) {
      final f = File('${dir.path}/x.m4a')..writeAsBytesSync(bytes);
      return readMp4DurationSeconds(f);
    }

    test('reads mvhd v0 at the end of the file', () async {
      expect(await read(_m4a()), 90);
    });

    test('reads mvhd v1 and rounds', () async {
      expect(await read(_m4a(v: 1, timescale: 1000, duration: 2700400)), 2700);
    });

    test('no moov (cut off mid-recording) is null', () async {
      expect(await read(_cutOff()), isNull);
    });

    test('empty file is null', () async {
      expect(await read(const []), isNull);
    });
  });

  group('list', () {
    test('only the current user\'s labelled takes, newest first', () async {
      final older = await take('a', _m4a(), createdAt: DateTime.utc(2026, 1));
      final newer = await take('b', _m4a(), createdAt: DateTime.utc(2026, 2));
      await take('c', _m4a(), owner: 'someone-else');
      // Unlabelled: a plan-refinement take.
      File('${dir.path}/refine.m4a').writeAsBytesSync(_m4a());

      final found = await pending.list();
      expect(found.map((r) => r.path), [newer, older]);
      expect(found.first.durationSeconds, 90);
      expect(found.first.templateId, 'meeting');
      expect(found.first.isDamaged, isFalse);
    });

    test('a cut-off take is listed as damaged', () async {
      await take('a', _cutOff());
      final found = await pending.list();
      expect(found.single.isDamaged, isTrue);
    });

    test('held takes are hidden until every holder releases', () async {
      final path = await take('a', _m4a());
      pending
        ..hold(path)
        ..hold(path);
      expect(await pending.list(), isEmpty);
      pending.release(path);
      expect(await pending.list(), isEmpty);
      pending.release(path);
      expect((await pending.list()).single.path, path);
    });

    test('a label whose take is gone is cleaned up', () async {
      final path = await take('a', _m4a());
      File(path).deleteSync();
      expect(await pending.list(), isEmpty);
      expect(
        File(PendingRecordingsLocalDataSource.labelPath(path)).existsSync(),
        isFalse,
      );
    });

    test('signed out lists nothing', () async {
      await take('a', _m4a());
      userId = null;
      expect(await pending.list(), isEmpty);
    });
  });

  test('register labels and holds; discard removes take and label', () async {
    final path = '${dir.path}/new.m4a';
    await pending.register(path, templateId: 'pitch');
    File(path).writeAsBytesSync(_m4a());
    expect(await pending.list(), isEmpty);

    pending.release(path);
    final found = await pending.list();
    expect(found.single.templateId, 'pitch');

    await pending.discard(path);
    expect(dir.listSync(), isEmpty);
  });

  group('PendingRecordingsCubit', () {
    late _MockProcessLocalAudioNote process;
    late PendingRecordingsCubit cubit;

    final note = AudioNote(
      id: 'n1',
      userId: 'u1',
      title: 't',
      audioPath: 'u1/n1/audio.m4a',
      durationSeconds: 90,
      status: AudioNoteStatus.uploaded,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

    setUpAll(() {
      registerFallbackValue(
        const ProcessLocalAudioNoteParams(
          localFilePath: '',
          durationSeconds: 1,
        ),
      );
    });

    setUp(() {
      process = _MockProcessLocalAudioNote();
      cubit = PendingRecordingsCubit(
        pendingRecordings: pending,
        processLocalAudioNote: process,
      );
    });

    tearDown(() => cubit.close());

    test('upload sends the take and drops it once the note exists', () async {
      final path = await take('a', _m4a(), template: 'pitch');
      await cubit.scan();
      when(() => process(any())).thenAnswer((_) async {
        // The repository deletes take and label once the row exists.
        await pending.discard(path);
        return Right(note);
      });

      expect(await cubit.upload(cubit.state.recordings.single), isTrue);

      final params =
          verify(() => process(captureAny())).captured.single
              as ProcessLocalAudioNoteParams;
      expect(params.localFilePath, path);
      expect(params.durationSeconds, 90);
      expect(params.templateId, 'pitch');
      expect(cubit.state.recordings, isEmpty);
      expect(cubit.state.uploadingPath, isNull);
    });

    test('failed upload keeps the take offered', () async {
      await take('a', _m4a());
      await cubit.scan();
      when(
        () => process(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));

      expect(await cubit.upload(cubit.state.recordings.single), isFalse);
      expect(cubit.state.recordings, hasLength(1));
      expect(cubit.state.uploadingPath, isNull);
    });

    test('shows the take as uploading and ignores a second tap', () async {
      final path = await take('a', _m4a());
      await cubit.scan();
      final upload = Completer<Either<Failure, AudioNote>>();
      when(() => process(any())).thenAnswer((_) => upload.future);

      final first = cubit.upload(cubit.state.recordings.single);
      expect(cubit.state.uploadingPath, path);
      expect(await cubit.upload(cubit.state.recordings.single), isFalse);
      // A scan mid-upload must not drop the take from the banner.
      await cubit.scan();
      expect(cubit.state.recordings, hasLength(1));

      upload.complete(Right(note));
      await first;
      verify(() => process(any())).called(1);
    });

    test('a damaged take is never uploaded', () async {
      await take('a', _cutOff());
      await cubit.scan();
      expect(await cubit.upload(cubit.state.recordings.single), isFalse);
      verifyNever(() => process(any()));
    });

    test('duration over the recorder cap is clamped', () async {
      await take(
        'a',
        _m4a(timescale: 1, duration: kMaxRecordingDurationSeconds + 60),
      );
      await cubit.scan();
      when(
        () => process(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      await cubit.upload(cubit.state.recordings.single);
      final params =
          verify(() => process(captureAny())).captured.single
              as ProcessLocalAudioNoteParams;
      expect(params.durationSeconds, kMaxRecordingDurationSeconds);
    });

    test('discard deletes the take and its label', () async {
      await take('a', _m4a());
      await take('b', _m4a(), createdAt: DateTime.utc(2027));
      await cubit.scan();
      await cubit.discard(cubit.state.recordings.first);
      expect(cubit.state.recordings.single.path, endsWith('a.m4a'));
      expect(dir.listSync().map((e) => e.path.split('/').last).toSet(), {
        'a.m4a',
        'a.json',
      });
    });
  });
}
