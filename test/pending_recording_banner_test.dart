import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/usecases/process_local_audio_note_usecase.dart';
import 'package:sample/features/audio_notes/presentation/cubit/pending_recordings_cubit.dart';
import 'package:sample/features/audio_notes/presentation/widgets/pending_recording_banner.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class _MockProcessLocalAudioNote extends Mock
    implements ProcessLocalAudioNoteUseCase {}

Uint8List _box(String type, List<int> payload) =>
    (BytesBuilder()
          ..add(
            (ByteData(
              4,
            )..setUint32(0, 8 + payload.length)).buffer.asUint8List(),
          )
          ..add(ascii.encode(type))
          ..add(payload))
        .toBytes();

/// A finished 42-minute take: ftyp, mdat, moov → mvhd (timescale 1).
List<int> _m4a() => [
  ..._box('ftyp', ascii.encode('M4A isom')),
  ..._box('mdat', List.filled(8, 0)),
  ..._box(
    'moov',
    _box(
      'mvhd',
      (ByteData(20)
            ..setUint32(12, 1)
            ..setUint32(16, 42 * 60))
          .buffer
          .asUint8List(),
    ),
  ),
];

void main() {
  late Directory dir;
  late _MockProcessLocalAudioNote process;
  late PendingRecordingsCubit cubit;
  late int uploaded;

  setUpAll(() {
    registerFallbackValue(
      const ProcessLocalAudioNoteParams(localFilePath: '', durationSeconds: 1),
    );
  });

  setUp(() {
    dir = Directory.systemTemp.createTempSync('pending_banner_test_');
    process = _MockProcessLocalAudioNote();
    uploaded = 0;
    cubit = PendingRecordingsCubit(
      pendingRecordings: PendingRecordingsLocalDataSource(
        recordingsDir: () async => dir,
        currentUserId: () => 'u1',
      ),
      processLocalAudioNote: process,
    );
  });

  tearDown(() async {
    await cubit.close();
    dir.deleteSync(recursive: true);
  });

  void take(String name, List<int> bytes, DateTime createdAt) {
    final path = '${dir.path}/$name.m4a';
    File(path).writeAsBytesSync(bytes);
    File(PendingRecordingsLocalDataSource.labelPath(path)).writeAsStringSync(
      jsonEncode({
        'userId': 'u1',
        'templateId': 'meeting',
        'createdAt': createdAt.toIso8601String(),
      }),
    );
  }

  Future<void> pump(WidgetTester tester, {String locale = 'en'}) async {
    tester.view
      ..physicalSize = const Size(375, 667)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // File IO needs real async; the cubit then emits inside the test zone.
    await tester.runAsync(cubit.scan);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PendingRecordingBanner(onUploaded: () => uploaded++),
          ),
        ),
      ),
    );
  }

  /// File IO completes on the real event loop, but its continuations run
  /// in the fake-async zone: alternate the two until [done].
  Future<void> settleIo(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 50 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  }

  testWidgets('nothing pending shows nothing', (tester) async {
    await pump(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Upload'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('offers the newest take with its length and a count', (
    tester,
  ) async {
    take('old', _m4a(), DateTime(2026, 12, 1, 9));
    take('new', _m4a(), DateTime(2026, 12, 4, 14, 30));
    await pump(tester);
    expect(
      find.textContaining('Dec 4, 2026 14:30 (42:00) wasn\'t uploaded'),
      findsOneWidget,
    );
    expect(find.textContaining('One more is waiting.'), findsOneWidget);
    expect(find.text('Upload'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('a cut-off take can only be deleted', (tester) async {
    take('cut', [..._box('ftyp', ascii.encode('M4A isom'))], DateTime(2026));
    await pump(tester);
    expect(find.textContaining('can\'t be recovered'), findsOneWidget);
    expect(find.text('Upload'), findsNothing);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('delete asks first; cancel keeps the take', (tester) async {
    take('a', _m4a(), DateTime(2026));
    await pump(tester);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(dir.listSync(), hasLength(2));

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await settleIo(tester, () => cubit.state.recordings.isEmpty);
    await tester.pumpAndSettle();
    expect(dir.listSync(), isEmpty);
    expect(find.text('Upload'), findsNothing);
  });

  testWidgets('failed upload says so and refreshes the list', (tester) async {
    take('a', _m4a(), DateTime(2026));
    when(
      () => process(any()),
    ).thenAnswer((_) async => const Left(ServerFailure('offline')));
    await pump(tester);

    await tester.tap(find.text('Upload'));
    await settleIo(tester, () => uploaded > 0);
    await tester.pump();
    expect(
      find.text('Couldn\'t upload. Check the connection and try again.'),
      findsOneWidget,
    );
    expect(uploaded, 1);
    expect(find.text('Upload'), findsOneWidget);
  });

  testWidgets('fits 375 wide in ru with two takes', (tester) async {
    take('a', _m4a(), DateTime(2026, 12, 1));
    take('b', _m4a(), DateTime(2026, 12, 4));
    await pump(tester, locale: 'ru');
    expect(find.text('Загрузить'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
