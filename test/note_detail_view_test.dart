import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/constants/store_links.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';
import 'package:sample/features/audio_notes/presentation/bloc/note_detail_bloc.dart';
import 'package:sample/features/audio_notes/presentation/pages/note_detail_page.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:sample/l10n/generated/app_localizations_en.dart';

class _MockDetailBloc extends Mock implements NoteDetailBloc {}

class _MockTagsCubit extends Mock implements TagsCubit {}

class _MockFavoritesBloc extends Mock implements FavoritesBloc {}

final _created = DateTime(2026, 11, 29, 14, 5);

AudioNote _note({
  AudioNoteStatus status = AudioNoteStatus.completed,
  MeetingType? type = MeetingType.workMeeting,
  String? error,
}) => AudioNote(
  id: 'n1',
  userId: 'u1',
  title: 'Weekly sync',
  audioPath: null,
  durationSeconds: 754,
  status: status,
  createdAt: _created,
  updatedAt: _created,
  meetingType: type,
  lastProcessingError: error,
);

final _transcript = AudioNoteTranscript(
  id: 't1',
  audioNoteId: 'n1',
  userId: 'u1',
  transcriptText: 'Anna: ship it on Friday.',
  createdAt: _created,
);

const _summary = MeetingSummary(
  meetingType: MeetingType.workMeeting,
  summary: 'Team agreed on the release date.',
  takeaways: ['Ship on Friday'],
);

StartupAnalysis _analysis({MeetingSummary? meeting}) => StartupAnalysis(
  id: 'a1',
  audioNoteId: 'n1',
  userId: 'u1',
  shortSummary: 'Legacy pitch summary.',
  problem: 'Founders lose notes.',
  createdAt: _created,
  meetingSummary: meeting,
);

void main() {
  late _MockDetailBloc bloc;

  setUpAll(() async {
    registerFallbackValue(const NoteDetailEvent.retryProcessing());
    await initializeDateFormatting('en');
  });

  setUp(() {
    bloc = _MockDetailBloc();
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  });

  /// Pushes the detail on top of a home route so "Back" has somewhere to go.
  Future<void> pump(WidgetTester tester, NoteDetailState state) async {
    when(() => bloc.state).thenReturn(state);
    final tags = _MockTagsCubit();
    when(() => tags.state).thenReturn(const TagsState());
    when(() => tags.stream).thenAnswer((_) => const Stream.empty());
    when(() => tags.getTagIdsForNote(any())).thenAnswer((_) async => []);
    final favorites = _MockFavoritesBloc();
    when(
      () => favorites.state,
    ).thenReturn(const FavoritesState.loaded(notes: [], favoriteIds: {}));
    when(() => favorites.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<NoteDetailBloc>.value(value: bloc),
            BlocProvider<TagsCubit>.value(value: tags),
            BlocProvider<FavoritesBloc>.value(value: favorites),
          ],
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider<NoteDetailBloc>.value(value: bloc),
                      BlocProvider<TagsCubit>.value(value: tags),
                      BlocProvider<FavoritesBloc>.value(value: favorites),
                    ],
                    child: const NoteDetailView(noteId: 'n1'),
                  ),
                ),
              ),
              child: const Text('home'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    // Fixed frames, not pumpAndSettle: a spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  NoteDetailState loaded(AudioNote note, {StartupAnalysis? analysis}) =>
      NoteDetailState.loaded(
        note: note,
        transcript: _transcript,
        analysis: analysis,
      );

  group('picks the body', () {
    testWidgets('meeting summary → meeting view with edit pencil', (
      tester,
    ) async {
      await pump(
        tester,
        loaded(_note(), analysis: _analysis(meeting: _summary)),
      );

      expect(find.text('Team agreed on the release date.'), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      expect(find.byTooltip('Version history'), findsNothing);
    });

    testWidgets('analysis without meeting summary → legacy, three tabs', (
      tester,
    ) async {
      await pump(tester, loaded(_note(type: null), analysis: _analysis()));

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Summary'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Analysis'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Transcript'), findsOneWidget);
      expect(find.text('Legacy pitch summary.'), findsOneWidget);
      expect(find.byTooltip('Version history'), findsOneWidget);
    });

    testWidgets('no analysis at all → fallback, not the pitch tabs', (
      tester,
    ) async {
      await pump(tester, loaded(_note()));

      expect(find.byType(TabBar), findsNothing);
      expect(
        find.text('Summary unavailable for this meeting.'),
        findsOneWidget,
      );
      expect(find.text('Anna: ship it on Friday.'), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('processing → spinner and status', (tester) async {
      await pump(
        tester,
        loaded(_note(status: AudioNoteStatus.processingAnalysis)),
      );
      expect(find.text('Analyzing...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  group('errors', () {
    testWidgets('failed note: retry processing and back', (tester) async {
      await pump(
        tester,
        loaded(_note(status: AudioNoteStatus.failed, error: 'Timeout')),
      );

      expect(find.text('Processing failed'), findsOneWidget);
      expect(find.textContaining('Timeout'), findsOneWidget);
      await tester.tap(find.text('Retry processing'));
      verify(() => bloc.add(const NoteDetailEvent.retryProcessing())).called(1);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(find.text('Processing failed'), findsNothing);
    });

    testWidgets('load failure: retry reloads, back pops', (tester) async {
      await pump(tester, const NoteDetailState.failure('Network down'));

      expect(find.text('Network down'), findsWidgets);
      await tester.tap(find.text('Retry'));
      verify(
        () => bloc.add(const NoteDetailEvent.loadRequested('n1')),
      ).called(1);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('meeting actions from T-2', () {
    testWidgets('type change sends the picked type, same type sends nothing', (
      tester,
    ) async {
      await pump(
        tester,
        loaded(_note(), analysis: _analysis(meeting: _summary)),
      );

      await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Work meeting'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));

      await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Pitch'));
      await tester.pumpAndSettle();
      verify(
        () => bloc.add(
          const NoteDetailEvent.meetingTypeChangeRequested(MeetingType.pitch),
        ),
      ).called(1);
    });

    testWidgets('share → copy puts the meeting text on the clipboard', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      final note = _note();
      await pump(tester, loaded(note, analysis: _analysis(meeting: _summary)));

      await tester.tap(find.byTooltip('Share'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy to clipboard'));
      await tester.pumpAndSettle();

      expect(
        copied,
        MeetingShareFormatter.format(
          note: note,
          summary: _summary,
          l10n: AppLocalizationsEn(),
          storeUrl: kPlayStoreUrl,
        ),
      );
      expect(copied, startsWith('Weekly sync\nWork meeting · '));
      // Tests run as Android: the page passes the Play link.
      expect(
        copied,
        endsWith('\n\nSummary made with Hava Mind\n$kPlayStoreUrl'),
      );
    });
  });
}
