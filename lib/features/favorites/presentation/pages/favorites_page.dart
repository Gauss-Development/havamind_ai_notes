import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/core/widgets/obsidian_note_list_tile.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/features/audio_notes/presentation/utils/open_note_detail.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites, style: theme.textTheme.headlineLarge),
      ),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          return state.when(
            initial: () => const AppStateView.loading(),
            loading: () => const AppStateView.loading(),
            loaded: (notes, _) {
              if (notes.isEmpty) {
                return AppStateView.empty(
                  icon: Icons.favorite_border_rounded,
                  title: l10n.noFavoritesYet,
                  message: l10n.noFavoritesHint,
                );
              }
              return RefreshIndicator(
                color: t.primary,
                backgroundColor: t.surfaceContainer,
                onRefresh: () async {
                  context.read<FavoritesBloc>().add(
                    const FavoritesEvent.refreshed(),
                  );
                  await Future<void>.delayed(const Duration(milliseconds: 350));
                },
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.base,
                    0,
                    AppSpacing.base,
                    appFabBottomPadding(context) + AppSpacing.lg,
                  ),
                  itemCount: notes.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final n = notes[index];
                    return AppNoteListTile(
                      index: index,
                      title: n.title,
                      status: n.status,
                      trailing: FavoriteButton(noteId: n.id, size: 18),
                      subtitle: formatNoteListSubtitle(n, l10n),
                      onTap: () => openNoteDetail(context, n.id),
                    );
                  },
                ),
              );
            },
            failure: (message) => AppStateView.error(
              message: message,
              onRetry: () => context.read<FavoritesBloc>().add(
                const FavoritesEvent.started(),
              ),
            ),
          );
        },
      ),
    );
  }
}
