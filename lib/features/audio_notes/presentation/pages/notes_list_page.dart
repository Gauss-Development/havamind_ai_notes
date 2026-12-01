import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/core/widgets/obsidian_gradient_button.dart';
import 'package:sample/core/widgets/obsidian_note_list_tile.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/presentation/bloc/audio_notes_list_bloc.dart';
import 'package:sample/features/audio_notes/presentation/utils/group_notes_by_day.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/features/audio_notes/presentation/utils/open_note_detail.dart';
import 'package:sample/features/audio_notes/presentation/utils/recording_flow.dart';
import 'package:sample/features/auth/domain/entities/user_profile.dart';
import 'package:sample/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/features/tags/presentation/widgets/tag_chips.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// How close to the bottom (px) the next page starts loading.
const double _loadMoreThreshold = 400;

class NotesListPage extends StatelessWidget {
  const NotesListPage({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) => const _NotesListView();
}

class _NotesListView extends StatefulWidget {
  const _NotesListView();

  @override
  State<_NotesListView> createState() => _NotesListViewState();
}

class _NotesListViewState extends State<_NotesListView> {
  final Set<String> _selectedTagIds = {};

  void _onTagToggle(String tagId) {
    setState(() {
      if (_selectedTagIds.contains(tagId)) {
        _selectedTagIds.remove(tagId);
      } else {
        _selectedTagIds.add(tagId);
      }
    });
    context.read<AudioNotesListBloc>().add(
      AudioNotesListEvent.tagFilterChanged(_selectedTagIds.toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notes, style: theme.textTheme.headlineLarge),
      ),
      body: Column(
        children: [
          BlocBuilder<TagsCubit, TagsState>(
            builder: (context, tagsState) {
              if (tagsState.tags.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.base,
                  AppSpacing.xs,
                  AppSpacing.base,
                  AppSpacing.xs,
                ),
                child: TagChips(
                  tags: tagsState.tags,
                  selectedIds: _selectedTagIds,
                  onToggle: _onTagToggle,
                ),
              );
            },
          ),
          Expanded(
            child: BlocConsumer<AudioNotesListBloc, AudioNotesListState>(
              listener: (context, state) {
                state.maybeWhen(
                  failure: (m) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(m)));
                  },
                  orElse: () {},
                );
              },
              builder: (context, state) {
                return state.when(
                  initial: () => const AppStateView.loading(),
                  loading: () => const AppStateView.loading(),
                  loaded: (notes, hasReachedEnd, isLoadingMore) {
                    if (notes.isEmpty) return _buildEmpty(context);
                    return _buildList(
                      context,
                      notes,
                      canLoadMore: !hasReachedEnd && !isLoadingMore,
                      isLoadingMore: isLoadingMore,
                    );
                  },
                  failure: (message) => AppStateView.error(
                    message: message,
                    onRetry: () => context.read<AudioNotesListBloc>().add(
                      const AudioNotesListEvent.started(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: appFabBottomPadding(context)),
        child: AppGradientFab(
          onPressed: () => _openRecording(context),
          icon: Icons.mic_rounded,
          label: l10n.record,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildEmpty(BuildContext context) {
    // Frames the page as an archive, not a recording screen, so it doesn't
    // compete with the floating Record CTA.
    final l10n = AppLocalizations.of(context)!;
    return AppStateView.empty(
      icon: Icons.auto_stories_rounded,
      title: l10n.flowEmptyTitle,
      message: l10n.flowEmptySubtitle,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.base,
        appFabBottomPadding(context) + AppSpacing.lg,
      ),
      child: Column(
        children: [
          _EmptyHint(
            icon: Icons.graphic_eq_rounded,
            title: l10n.flowEmptyTranscriptTitle,
            subtitle: l10n.flowEmptyTranscriptSubtitle,
          ),
          const SizedBox(height: AppSpacing.md),
          _EmptyHint(
            icon: Icons.bolt_rounded,
            title: l10n.flowEmptySummaryTitle,
            subtitle: l10n.flowEmptySummarySubtitle,
          ),
          const SizedBox(height: AppSpacing.md),
          _EmptyHint(
            icon: Icons.bookmark_added_rounded,
            title: l10n.flowEmptyFavoritesTitle,
            subtitle: l10n.flowEmptyFavoritesSubtitle,
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<AudioNote> notes, {
    required bool canLoadMore,
    required bool isLoadingMore,
  }) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final groups = groupNotesByDay(notes, now: DateTime.now());

    return RefreshIndicator(
      color: t.primary,
      backgroundColor: t.surfaceContainer,
      onRefresh: () async {
        context.read<AudioNotesListBloc>().add(
          const AudioNotesListEvent.refreshed(),
        );
        await Future<void>.delayed(const Duration(milliseconds: 350));
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (canLoadMore && n.metrics.extentAfter < _loadMoreThreshold) {
            context.read<AudioNotesListBloc>().add(
              const AudioNotesListEvent.loadMore(),
            );
          }
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.base,
            0,
            AppSpacing.base,
            appFabBottomPadding(context) + AppSpacing.lg,
          ),
          itemCount: groups.length + (isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == groups.length) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Center(
                  child: CircularProgressIndicator(color: t.primary),
                ),
              );
            }
            final (day, dayNotes) = groups[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    index == 0 ? AppSpacing.sm : AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    noteDayLabel(l10n, day),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: t.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final (i, n) in dayNotes.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppNoteListTile(
                      index: i,
                      title: n.title,
                      status: n.status,
                      trailing: FavoriteButton(noteId: n.id, size: 18),
                      subtitle: formatNoteListSubtitle(n, l10n),
                      onTap: () => openNoteDetail(context, n.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openRecording(BuildContext context) async {
    final added = await openRecordingFlow(context);
    if (context.mounted && added != null && added != false) {
      context.read<AudioNotesListBloc>().add(
        const AudioNotesListEvent.refreshed(),
      );
    }
  }
}

// ─── Empty-state hint row ────────────────────────────────────────────────────

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: t.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Icon(icon, size: 20, color: t.primary),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: t.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
