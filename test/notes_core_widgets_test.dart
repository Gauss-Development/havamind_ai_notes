import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_bullet.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_section_card.dart';
import 'package:sample/core/widgets/app_section_header.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/core/widgets/obsidian_note_list_tile.dart';
import 'package:sample/dev/gallery_notes.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class _MockFavoritesBloc extends Mock implements FavoritesBloc {}

void main() {
  // Built lazily: the theme loads Manrope, which needs the test binding.
  final themes = <String, ThemeData Function()>{
    'light': buildObsidianLightTheme,
    'dark': buildObsidianTheme,
  };

  Future<void> pump(
    WidgetTester tester,
    ThemeData Function() theme,
    Widget child,
  ) => tester.pumpWidget(
    MaterialApp(
      theme: theme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );

  for (final MapEntry(key: mode, value: buildTheme) in themes.entries) {
    group(mode, () {
      testWidgets('AppCard: tonal radiusXl surface, no border, tappable', (
        tester,
      ) async {
        var taps = 0;
        await pump(
          tester,
          buildTheme,
          AppCard(onTap: () => taps++, child: const Text('body')),
        );

        final material = tester.widget<Material>(
          find
              .ancestor(of: find.text('body'), matching: find.byType(Material))
              .first,
        );
        final tokens = buildTheme().extension<AppTokens>()!;
        expect(material.color, tokens.surfaceContainerLowest);
        expect(
          material.borderRadius,
          BorderRadius.circular(AppTokens.radiusXl),
        );
        expect(material.shape, isNull);
        await tester.tap(find.text('body'));
        expect(taps, 1);
      });

      testWidgets('AppSectionCard: eyebrow header only when labelled', (
        tester,
      ) async {
        await pump(
          tester,
          buildTheme,
          const Column(
            children: [
              AppSectionCard(eyebrow: 'Summary', children: [Text('a')]),
              AppSectionCard(eyebrow: '', children: [Text('b')]),
            ],
          ),
        );

        expect(find.text('SUMMARY'), findsOneWidget);
        expect(find.byType(AppSectionHeader), findsOneWidget);
        expect(find.text('a'), findsOneWidget);
        expect(find.text('b'), findsOneWidget);
      });

      testWidgets('AppStateView: loading, empty and error with retry', (
        tester,
      ) async {
        await pump(tester, buildTheme, const AppStateView.loading());
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await pump(
          tester,
          buildTheme,
          const AppStateView.empty(
            icon: Icons.inbox_rounded,
            title: 'Nothing here',
            message: 'Record a meeting',
            child: Text('hint'),
          ),
        );
        expect(find.text('Nothing here'), findsOneWidget);
        expect(find.text('Record a meeting'), findsOneWidget);
        expect(find.text('hint'), findsOneWidget);
        expect(find.text('Retry'), findsNothing);

        var retries = 0;
        await pump(
          tester,
          buildTheme,
          AppStateView.error(message: 'Offline', onRetry: () => retries++),
        );
        expect(find.text('Offline'), findsOneWidget);
        await tester.tap(find.text('Retry'));
        expect(retries, 1);
      });

      testWidgets('AppStateView: titled loading, detailed error', (
        tester,
      ) async {
        await pump(
          tester,
          buildTheme,
          const AppStateView.loading(title: 'Analyzing', message: 'Wait'),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Analyzing'), findsOneWidget);
        expect(find.text('Wait'), findsOneWidget);

        var retries = 0;
        await pump(
          tester,
          buildTheme,
          AppStateView.error(
            title: 'Processing failed',
            message: 'Timeout',
            retryLabel: 'Retry processing',
            onRetry: () => retries++,
            child: const Text('Back'),
          ),
        );
        expect(find.text('Processing failed'), findsOneWidget);
        expect(find.text('Retry'), findsNothing);
        expect(find.text('Back'), findsOneWidget);
        await tester.tap(find.text('Retry processing'));
        expect(retries, 1);
      });

      testWidgets('AppStateView: tall empty state scrolls, no overflow', (
        tester,
      ) async {
        await pump(
          tester,
          buildTheme,
          const AppStateView.empty(
            icon: Icons.inbox_rounded,
            title: 'Nothing here',
            child: SizedBox(height: 2000),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('AppBullet: dot and number markers', (tester) async {
        await pump(
          tester,
          buildTheme,
          const Column(
            children: [AppBullet('first'), AppBullet.numbered(3, 'third')],
          ),
        );
        expect(find.text('•'), findsOneWidget);
        expect(find.text('3.'), findsOneWidget);
        expect(find.text('third'), findsOneWidget);
      });

      testWidgets('AppNoteListTile sits on AppCard and opens on tap', (
        tester,
      ) async {
        var taps = 0;
        await pump(
          tester,
          buildTheme,
          AppNoteListTile(
            title: 'Weekly sync',
            subtitle: 'Nov 29, 2026 10:00 · 12:34',
            status: AudioNoteStatus.completed,
            index: 0,
            onTap: () => taps++,
          ),
        );
        expect(
          find.ancestor(
            of: find.text('Weekly sync'),
            matching: find.byType(AppCard),
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Weekly sync'));
        expect(taps, 1);
      });
    });
  }

  testWidgets('FavoriteButton: 48dp target, tooltip follows state', (
    tester,
  ) async {
    final bloc = _MockFavoritesBloc();
    when(
      () => bloc.state,
    ).thenReturn(const FavoritesState.loaded(notes: [], favoriteIds: {'n1'}));
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await pump(
      tester,
      themes['dark']!,
      BlocProvider<FavoritesBloc>.value(
        value: bloc,
        child: const Row(
          children: [
            FavoriteButton(noteId: 'n1', size: 18),
            FavoriteButton(noteId: 'n2', size: 18),
          ],
        ),
      ),
    );

    final buttons = find.byType(IconButton);
    expect(tester.getSize(buttons.first), const Size(48, 48));
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    expect(find.byTooltip('Add to favorites'), findsOneWidget);
  });

  for (final MapEntry(key: mode, value: buildTheme) in themes.entries) {
    testWidgets('$mode: notes gallery section lays out', (tester) async {
      await pump(
        tester,
        buildTheme,
        Builder(
          builder: (context) => ListView(children: notesGallery(context)),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('AppCard'), findsOneWidget);
    });
  }
}
