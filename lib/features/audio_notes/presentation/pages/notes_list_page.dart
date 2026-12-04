import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/core/widgets/app_note_list_tile.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/note_search_hit.dart';
import 'package:sample/features/audio_notes/domain/usecases/search_notes_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/audio_notes_list_bloc.dart';
import 'package:sample/features/audio_notes/presentation/cubit/notes_count_cubit.dart';
import 'package:sample/features/audio_notes/presentation/cubit/pending_recordings_cubit.dart';
import 'package:sample/features/audio_notes/presentation/utils/group_notes_by_day.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/features/audio_notes/presentation/utils/open_note_detail.dart';
import 'package:sample/features/audio_notes/presentation/utils/recording_flow.dart';
import 'package:sample/features/audio_notes/presentation/widgets/notes_filter_bar.dart';
import 'package:sample/features/audio_notes/presentation/widgets/pending_recording_banner.dart';
import 'package:sample/features/auth/domain/entities/user_profile.dart';
import 'package:sample/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:sample/features/search/presentation/cubit/notes_search_cubit.dart';
import 'package:sample/features/search/presentation/widgets/notes_search_field.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// How close to the bottom (px) the next page starts loading.
const double _loadMoreThreshold = 400;

/// Meetings tab: search, filter chips, then the day-grouped list. While a
/// query is active the search results replace the list and the filters.
class NotesListPage extends StatelessWidget {
  const NotesListPage({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => NotesSearchCubit(getIt<SearchNotesUseCase>()),
      ),
      BlocProvider(create: (_) => getIt<PendingRecordingsCubit>()..scan()),
    ],
    child: const _NotesListView(),
  );
}

class _NotesListView extends StatefulWidget {
  const _NotesListView();

  @override
  State<_NotesListView> createState() => _NotesListViewState();
}

class _NotesListViewState extends State<_NotesListView> {
  NotesFilter _filter = const NotesFilter();

  void _setFilter(NotesFilter filter) {
    if (filter == _filter) return;
    setState(() => _filter = filter);
    context.read<AudioNotesListBloc>().add(
      AudioNotesListEvent.filterChanged(filter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.notesScreenTitle,
          style: theme.textTheme.headlineLarge,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.xs,
              AppSpacing.base,
              AppSpacing.sm,
            ),
            child: BlocBuilder<NotesCountCubit, int?>(
              builder: (context, count) => NotesSearchField(
                notesCount: count,
                onQueryChanged: context.read<NotesSearchCubit>().search,
              ),
            ),
          ),
          PendingRecordingBanner(
            onUploaded: () {
              if (!context.mounted) return;
              context.read<AudioNotesListBloc>().add(
                const AudioNotesListEvent.refreshed(),
              );
            },
          ),
          Expanded(
            child: BlocBuilder<NotesSearchCubit, NotesSearchState>(
              builder: (context, search) => search is NotesSearchIdle
                  ? _buildBrowse(context)
                  : _SearchResults(state: search),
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

  Widget _buildBrowse(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<TagsCubit, TagsState>(
          builder: (context, tagsState) => Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              0,
              AppSpacing.base,
              AppSpacing.xs,
            ),
            child: NotesFilterBar(
              filter: _filter,
              tags: tagsState.tags,
              onChanged: _setFilter,
            ),
          ),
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
                  if (notes.isEmpty) {
                    return _filter.isAll
                        ? _buildEmpty(context)
                        : _buildFilterEmpty(context);
                  }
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
      padding: _bottomClearPadding(context),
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

  Widget _buildFilterEmpty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStateView.empty(
      icon: Icons.filter_alt_off_rounded,
      title: l10n.notesFilterEmptyTitle,
      message: l10n.notesFilterEmptyHint,
      padding: _bottomClearPadding(context),
      child: TextButton(
        onPressed: () => _setFilter(const NotesFilter()),
        child: Text(l10n.notesFilterReset),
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
        context.read<PendingRecordingsCubit>().scan();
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
          padding: _listPadding(context),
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
                  _MeetingTile(
                    note: n,
                    index: i,
                    onTap: () => openNoteDetail(context, n.id),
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
    // A take whose upload failed before the page closed is pending now.
    if (context.mounted) context.read<PendingRecordingsCubit>().scan();
    if (context.mounted && added != null && added != false) {
      context.read<AudioNotesListBloc>().add(
        const AudioNotesListEvent.refreshed(),
      );
    }
  }
}

EdgeInsets _listPadding(BuildContext context) => EdgeInsets.fromLTRB(
  AppSpacing.base,
  0,
  AppSpacing.base,
  appFabBottomPadding(context) + AppSpacing.lg,
);

EdgeInsets _bottomClearPadding(BuildContext context) => EdgeInsets.fromLTRB(
  AppSpacing.base,
  AppSpacing.lg,
  AppSpacing.base,
  appFabBottomPadding(context) + AppSpacing.lg,
);

// ─── Search results ──────────────────────────────────────────────────────────

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.state});

  final NotesSearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NotesSearchCubit>();

    return switch (state) {
      NotesSearchResults(:final hits) when hits.isEmpty => AppStateView.empty(
        icon: Icons.search_off_rounded,
        title: l10n.noMatchesFound,
        message: l10n.noMatchesHint,
        padding: _bottomClearPadding(context),
      ),
      NotesSearchResults(:final hits) => ListView.builder(
        padding: _listPadding(context).copyWith(top: AppSpacing.sm),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: hits.length,
        itemBuilder: (context, i) => _MeetingTile(
          note: hits[i].note,
          index: i,
          summary: _hitSummary(hits[i], l10n),
          onTap: () async {
            await openNoteDetail(context, hits[i].note.id);
            // The note may have been renamed or deleted meanwhile.
            await cubit.retry();
          },
        ),
      ),
      NotesSearchFailure() => AppStateView.error(
        message: l10n.searchFailed,
        onRetry: cubit.retry,
      ),
      _ => const AppStateView.loading(),
    };
  }

  /// Why it matched: the transcript snippet, else the usual summary line.
  static String? _hitSummary(NoteSearchHit hit, AppLocalizations l10n) =>
      hit.matchType == NoteSearchMatchType.transcript && hit.excerpt != null
      ? '${l10n.searchMatchInTranscript}: ${hit.excerpt}'
      : hit.note.summaryPreview;
}

// ─── Meeting row ─────────────────────────────────────────────────────────────

class _MeetingTile extends StatelessWidget {
  const _MeetingTile({
    required this.note,
    required this.index,
    required this.onTap,
    this.summary,
  });

  final AudioNote note;
  final int index;
  final VoidCallback onTap;

  /// Overrides the note's own summary line (search snippets).
  final String? summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = note.meetingType;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppNoteListTile(
        index: index,
        title: note.title,
        typeLabel: type == null ? null : meetingTypeLabel(l10n, type),
        summary: summary ?? note.summaryPreview,
        subtitle: formatNoteMeta(note, l10n),
        status: note.status,
        trailing: FavoriteButton(noteId: note.id, size: 18),
        onTap: onTap,
      ),
    );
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
