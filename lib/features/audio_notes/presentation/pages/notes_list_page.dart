import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/obsidian_gradient_button.dart';
import 'package:sample/core/widgets/obsidian_note_list_tile.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/presentation/bloc/audio_notes_list_bloc.dart';
import 'package:sample/features/audio_notes/presentation/pages/note_detail_page.dart';
import 'package:sample/features/audio_notes/presentation/utils/recording_flow.dart';
import 'package:sample/features/audio_notes/presentation/utils/audio_note_status_ui.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/features/auth/domain/entities/user_profile.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/features/tags/presentation/widgets/tag_chips.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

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
    final t = context.obsidian;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.notes,
          style: theme.textTheme.headlineLarge,
        ),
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
                  initial: () =>
                      const Center(child: CircularProgressIndicator()),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  loaded: (notes, hasReachedEnd, isLoadingMore) {
                    if (notes.isEmpty) return _buildEmpty(context, t, theme);
                    return _buildList(context, notes, t);
                  },
                  failure: (message) => _buildError(context, t, theme, message),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: obsidianFabBottomPadding(context)),
        child: AppGradientFab(
          onPressed: () => _openRecording(context),
          icon: Icons.mic_rounded,
          label: AppLocalizations.of(context)!.record,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildEmpty(
    BuildContext context,
    ObsidianUiTokens t,
    ThemeData theme,
  ) {
    // Empty-state for the *Notes library*. Frames the page as a journal /
    // archive — not a recording screen — so it doesn't visually compete
    // with the floating Record CTA. Uses a stack of hint rows to give
    // the surface real content even when zero notes exist.
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.base,
        obsidianFabBottomPadding(context) + AppSpacing.lg,
      ),
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                t.primary.withValues(alpha: 0.18),
                t.primary.withValues(alpha: 0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusLg),
          ),
          child: Icon(Icons.auto_stories_rounded, size: 30, color: t.primary),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.flowEmptyTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.flowEmptySubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: t.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        _EmptyHint(
          icon: Icons.graphic_eq_rounded,
          title: l10n.flowEmptyTranscriptTitle,
          subtitle: l10n.flowEmptyTranscriptSubtitle,
          tokens: t,
        ),
        const SizedBox(height: AppSpacing.md),
        _EmptyHint(
          icon: Icons.bolt_rounded,
          title: l10n.flowEmptySummaryTitle,
          subtitle: l10n.flowEmptySummarySubtitle,
          tokens: t,
        ),
        const SizedBox(height: AppSpacing.md),
        _EmptyHint(
          icon: Icons.bookmark_added_rounded,
          title: l10n.flowEmptyFavoritesTitle,
          subtitle: l10n.flowEmptyFavoritesSubtitle,
          tokens: t,
        ),
      ],
    );
  }

  Widget _buildList(
    BuildContext context,
    List<AudioNote> notes,
    ObsidianUiTokens t,
  ) {
    final groups = _groupByDate(notes);
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: t.primary,
      backgroundColor: t.surfaceContainer,
      onRefresh: () async {
        context.read<AudioNotesListBloc>().add(
          const AudioNotesListEvent.refreshed(),
        );
        await Future<void>.delayed(const Duration(milliseconds: 350));
      },
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.base,
          0,
          AppSpacing.base,
          obsidianFabBottomPadding(context) + AppSpacing.lg,
        ),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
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
                  group.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: t.onSurfaceVariant,
                  ),
                ),
              ),
              ...group.notes.asMap().entries.map((entry) {
                final n = entry.value;
                final dateFmt = DateFormat('dd.MM.yyyy HH:mm');
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ObsidianNoteListTile(
                    index: entry.key,
                    title: n.title,
                    status: n.status,
                    trailing: FavoriteButton(noteId: n.id, size: 18),
                    subtitle:
                        '${dateFmt.format(n.createdAt.toLocal())} · '
                        '${AudioNoteDurationFormatter.mmSs(n.durationSeconds)} · '
                        '${audioNoteStatusLabel(n.status)}',
                    onTap: () => _openNoteDetail(context, n.id),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    ObsidianUiTokens t,
    ThemeData theme,
    String message,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: t.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ObsidianGradientButton(
              onPressed: () => context.read<AudioNotesListBloc>().add(
                const AudioNotesListEvent.started(),
              ),
              label: 'Retry',
            ),
          ],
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

  Future<void> _openNoteDetail(BuildContext context, String noteId) async {
    final favBloc = context.read<FavoritesBloc>();
    final tagsCubit = context.read<TagsCubit>();
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<FavoritesBloc>.value(value: favBloc),
            BlocProvider<TagsCubit>.value(value: tagsCubit),
          ],
          child: NoteDetailPage(noteId: noteId),
        ),
      ),
    );
    if (context.mounted) {
      context.read<AudioNotesListBloc>().add(
        const AudioNotesListEvent.refreshed(),
      );
      context.read<FavoritesBloc>().add(const FavoritesEvent.refreshed());
    }
  }
}

// ─── Empty-state hint row ────────────────────────────────────────────────────

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tokens,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ObsidianUiTokens tokens;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: tokens.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
            ),
            child: Icon(icon, size: 20, color: tokens.primary),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.onSurfaceVariant,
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

// ─── Date grouping ───────────────────────────────────────────────────────────

class _DateGroup {
  const _DateGroup({required this.label, required this.notes});
  final String label;
  final List<AudioNote> notes;
}

List<_DateGroup> _groupByDate(List<AudioNote> notes) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final weekAgo = today.subtract(const Duration(days: 7));

  final todayNotes = <AudioNote>[];
  final yesterdayNotes = <AudioNote>[];
  final thisWeekNotes = <AudioNote>[];
  final earlierNotes = <AudioNote>[];

  for (final note in notes) {
    final d = DateTime(
      note.createdAt.year,
      note.createdAt.month,
      note.createdAt.day,
    );
    if (d == today) {
      todayNotes.add(note);
    } else if (d == yesterday) {
      yesterdayNotes.add(note);
    } else if (d.isAfter(weekAgo)) {
      thisWeekNotes.add(note);
    } else {
      earlierNotes.add(note);
    }
  }

  return [
    if (todayNotes.isNotEmpty) _DateGroup(label: 'TODAY', notes: todayNotes),
    if (yesterdayNotes.isNotEmpty)
      _DateGroup(label: 'YESTERDAY', notes: yesterdayNotes),
    if (thisWeekNotes.isNotEmpty)
      _DateGroup(label: 'THIS WEEK', notes: thisWeekNotes),
    if (earlierNotes.isNotEmpty)
      _DateGroup(label: 'EARLIER', notes: earlierNotes),
  ];
}
