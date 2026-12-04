import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/widgets/app_status_pill.dart';
import 'package:sample/core/widgets/app_note_list_tile.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/note_search_hit.dart';
import 'package:sample/features/audio_notes/domain/repositories/audio_notes_repository.dart';
import 'package:sample/features/audio_notes/domain/usecases/search_notes_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/audio_notes_list_bloc.dart';
import 'package:sample/features/audio_notes/presentation/cubit/notes_count_cubit.dart';
import 'package:sample/features/audio_notes/presentation/cubit/pending_recordings_cubit.dart';
import 'package:sample/features/audio_notes/presentation/pages/notes_list_page.dart';
import 'package:sample/features/audio_notes/presentation/widgets/notes_filter_bar.dart';
import 'package:sample/features/auth/domain/entities/user_profile.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/features/search/presentation/widgets/notes_search_field.dart';
import 'package:sample/features/tags/domain/entities/note_tag.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class _MockRepo extends Mock implements AudioNotesRepository {}

class _MockListBloc extends Mock implements AudioNotesListBloc {}

class _MockTagsCubit extends Mock implements TagsCubit {}

class _MockCountCubit extends Mock implements NotesCountCubit {}

class _MockFavoritesBloc extends Mock implements FavoritesBloc {}

class _MockPendingCubit extends Mock implements PendingRecordingsCubit {}

AudioNote _note(
  String id, {
  AudioNoteStatus status = AudioNoteStatus.completed,
  MeetingType? type,
  String? summary,
}) => AudioNote(
  id: id,
  userId: 'u1',
  title: 'Title $id',
  audioPath: null,
  durationSeconds: 754,
  status: status,
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
  meetingType: type,
  summaryPreview: summary,
);

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);

void main() {
  group('AppNoteListTile', () {
    Widget tile(AudioNoteStatus status, {String? type, String? summary}) =>
        AppNoteListTile(
          title: 'Weekly sync',
          subtitle: 'Nov 29, 2026 14:05 · 12:34',
          status: status,
          index: 0,
          typeLabel: type,
          summary: summary,
          onTap: () {},
        );

    testWidgets('type pill and summary line, nothing for a ready note', (
      tester,
    ) async {
      await _pump(
        tester,
        tile(
          AudioNoteStatus.completed,
          type: 'Pitch',
          summary: 'Agreed on Friday.',
        ),
      );
      expect(find.widgetWithText(AppStatusPill, 'Pitch'), findsOneWidget);
      expect(find.text('Agreed on Friday.'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('spinner while processing, alert on failure', (tester) async {
      await _pump(tester, tile(AudioNoteStatus.processingAnalysis));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(AppStatusPill), findsNothing);

      final semantics = tester.ensureSemantics();
      await _pump(tester, tile(AudioNoteStatus.failed));
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Failed')), findsOneWidget);
      semantics.dispose();
    });
  });

  group('NotesFilterBar', () {
    testWidgets('type, favorites, tags and All', (tester) async {
      var filter = const NotesFilter();
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => NotesFilterBar(
            filter: filter,
            tags: [
              NoteTag(
                id: 't1',
                userId: 'u1',
                name: 'design',
                createdAt: DateTime(2026),
              ),
            ],
            onChanged: (f) => setState(() => filter = f),
          ),
        ),
      );
      FilterChip chip(String label) =>
          tester.widget<FilterChip>(find.widgetWithText(FilterChip, label));

      expect(chip('All').selected, isTrue);
      await tester.tap(find.text('Pitch'));
      await tester.pump();
      expect(filter.meetingType, MeetingType.pitch);
      expect(chip('All').selected, isFalse);

      await tester.ensureVisible(find.text('design'));
      await tester.tap(find.text('design'));
      await tester.pump();
      await tester.ensureVisible(find.text('Favorites'));
      await tester.tap(find.text('Favorites'));
      await tester.pump();
      expect(
        filter,
        const NotesFilter(
          favoritesOnly: true,
          meetingType: MeetingType.pitch,
          tagIds: {'t1'},
        ),
      );

      await tester.ensureVisible(find.text('All'));
      await tester.tap(find.text('All'));
      await tester.pump();
      expect(filter.isAll, isTrue);
    });
  });

  group('NotesSearchField', () {
    testWidgets('debounces typing, clears at once', (tester) async {
      final queries = <String>[];
      await _pump(tester, NotesSearchField(onQueryChanged: queries.add));

      await tester.enterText(find.byType(TextField), 'sy');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'sync');
      await tester.pump(const Duration(milliseconds: 349));
      expect(queries, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(queries, ['sync']);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(queries, ['sync', '']);
    });
  });

  group('NotesListPage', () {
    late _MockRepo repo;
    late _MockPendingCubit pending;

    setUp(() {
      repo = _MockRepo();
      pending = _MockPendingCubit();
      when(
        () => pending.state,
      ).thenReturn((recordings: const [], uploadingPath: null));
      when(() => pending.stream).thenAnswer((_) => const Stream.empty());
      when(() => pending.scan()).thenAnswer((_) async {});
      when(() => pending.close()).thenAnswer((_) async {});
      getIt
        ..registerFactory(() => SearchNotesUseCase(repo))
        ..registerFactory<PendingRecordingsCubit>(() => pending);
    });

    tearDown(() => getIt.reset());

    testWidgets('looks for takes left on the device and offers them', (
      tester,
    ) async {
      when(() => pending.state).thenReturn((
        recordings: [
          PendingRecording(
            path: '/r/a.m4a',
            createdAt: DateTime(2026, 12, 4, 14, 30),
            templateId: 'meeting',
            durationSeconds: 42 * 60,
          ),
        ],
        uploadingPath: null,
      ));
      await _pumpListPage(tester, repo);
      verify(() => pending.scan()).called(1);
      expect(find.textContaining('(42:00) wasn\'t uploaded'), findsOneWidget);
      expect(find.text('Upload'), findsOneWidget);
    });

    testWidgets('a query swaps the list for search results', (tester) async {
      await _pumpListPage(tester, repo);

      expect(find.text('Meetings'), findsOneWidget);
      expect(find.text('Title listed'), findsOneWidget);
      expect(find.text('Plan Q1.'), findsOneWidget);
      expect(find.byType(NotesFilterBar), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'pricing');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(find.text('Title found'), findsOneWidget);
      expect(find.text('In transcript: …the pricing slide…'), findsOneWidget);
      expect(find.text('Title listed'), findsNothing);
      expect(find.byType(NotesFilterBar), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.text('Title listed'), findsOneWidget);
    });
  });
}

/// NotesListPage over mocked app-level blocs: one listed note, and search
/// that finds another.
Future<void> _pumpListPage(WidgetTester tester, _MockRepo repo) async {
  final listBloc = _MockListBloc();
  when(() => listBloc.state).thenReturn(
    AudioNotesListState.loaded([
      _note('listed', type: MeetingType.workMeeting, summary: 'Plan Q1.'),
    ], hasReachedEnd: true),
  );
  when(() => listBloc.stream).thenAnswer((_) => const Stream.empty());
  final tags = _MockTagsCubit();
  when(() => tags.state).thenReturn(const TagsState());
  when(() => tags.stream).thenAnswer((_) => const Stream.empty());
  final count = _MockCountCubit();
  when(() => count.state).thenReturn(1);
  when(() => count.stream).thenAnswer((_) => const Stream.empty());
  final favorites = _MockFavoritesBloc();
  when(
    () => favorites.state,
  ).thenReturn(const FavoritesState.loaded(notes: [], favoriteIds: {}));
  when(() => favorites.stream).thenAnswer((_) => const Stream.empty());
  when(
    () => repo.searchNotes(
      query: any(named: 'query'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer(
    (_) async => Right([
      NoteSearchHit(
        note: _note('found', type: MeetingType.pitch),
        matchType: NoteSearchMatchType.transcript,
        excerpt: '…the pricing slide…',
      ),
    ]),
  );

  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AudioNotesListBloc>.value(value: listBloc),
          BlocProvider<TagsCubit>.value(value: tags),
          BlocProvider<NotesCountCubit>.value(value: count),
          BlocProvider<FavoritesBloc>.value(value: favorites),
        ],
        child: NotesListPage(
          profile: UserProfile(
            id: 'u1',
            email: 'u1@example.com',
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        ),
      ),
    ),
  );
}
