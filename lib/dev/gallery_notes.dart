// Gallery section owned by dan. Add one labelled entry per core widget.
//
// FavoriteButton is not shown: it needs a live FavoritesBloc.
// MeetingNoteView demos are view-only: rename and type change confirm
// through NoteDetailBloc, which needs the whole DI graph.
import 'package:dartz/dartz.dart' show Either, Left, Right, Unit, unit;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/widgets/app_bullet.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_section_card.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/core/widgets/obsidian_note_list_tile.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/bloc/notes_filter.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/meeting_note_view.dart';
import 'package:sample/features/audio_notes/presentation/widgets/notes_filter_bar.dart';
import 'package:sample/features/search/presentation/widgets/notes_search_field.dart';
import 'package:sample/features/tags/domain/entities/note_tag.dart';
import 'package:sample/features/tags/domain/repositories/tags_repository.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/features/tags/presentation/widgets/tag_chips.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

List<Widget> notesGallery(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final tags = [
    for (final (i, name) in ['design', 'hiring', 'q1'].indexed)
      NoteTag(id: '$i', userId: 'u', name: name, createdAt: DateTime(2026)),
  ];

  return [
    _entry(
      context,
      'AppCard',
      Column(
        children: [
          const AppCard(child: Text('Static surface')),
          const SizedBox(height: AppSpacing.sm),
          AppCard(onTap: () {}, child: const Text('Tappable, ripples')),
        ],
      ),
    ),
    _entry(
      context,
      'AppSectionCard',
      Column(
        children: [
          AppSectionCard(
            eyebrow: l10n.meetingTakeaways,
            children: const [
              AppBullet('Ship on Friday'),
              AppBullet('QA owns the checklist'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const AppSectionCard(children: [Text('Without eyebrow')]),
        ],
      ),
    ),
    _entry(
      context,
      'AppBullet',
      const Column(
        children: [
          AppBullet(
            'Dot marker, wraps onto the next line when the text is long',
          ),
          AppBullet.numbered(1, 'Numbered'),
          AppBullet.numbered(12, 'Two-digit number'),
        ],
      ),
    ),
    _entry(
      context,
      'AppStateView.loading',
      const SizedBox(height: 120, child: AppStateView.loading()),
    ),
    _entry(
      context,
      'AppStateView.loading + text',
      SizedBox(
        height: 280,
        child: AppStateView.loading(
          title: l10n.statusAnalyzing,
          message: l10n.processingWait,
        ),
      ),
    ),
    _entry(
      context,
      'AppStateView.empty',
      SizedBox(
        height: 320,
        child: AppStateView.empty(
          icon: Icons.favorite_border_rounded,
          title: l10n.noFavoritesYet,
          message: l10n.noFavoritesHint,
        ),
      ),
    ),
    _entry(
      context,
      'AppStateView.error',
      SizedBox(
        height: 320,
        child: AppStateView.error(
          message: 'Network is offline',
          onRetry: () {},
        ),
      ),
    ),
    _entry(
      context,
      'AppStateView.error + title, label, back',
      SizedBox(
        height: 400,
        child: AppStateView.error(
          title: l10n.processingFailed,
          message: l10n.retryHint,
          retryLabel: l10n.retryProcessing,
          onRetry: () {},
          child: TextButton(onPressed: () {}, child: Text(l10n.notesBack)),
        ),
      ),
    ),
    _entry(
      context,
      'AppNoteListTile: meetings',
      Column(
        children: [
          for (final (type, title, summary, status) in [
            (
              MeetingType.workMeeting,
              'Weekly sync with the design team',
              'Agreed to ship the new onboarding on Friday.',
              AudioNoteStatus.completed,
            ),
            (
              null,
              'Legacy pitch note without a meeting type',
              'Founders pitch for a B2B scheduling tool.',
              AudioNoteStatus.completed,
            ),
            (
              MeetingType.clientMeeting,
              'A very long meeting title that wraps onto a second line '
                  'and then gets cut with an ellipsis',
              'An equally long summary line that never wraps and ends with '
                  'an ellipsis instead of pushing the tile taller',
              AudioNoteStatus.completed,
            ),
            (null, 'Processing', null, AudioNoteStatus.processingAnalysis),
            (null, 'Failed', null, AudioNoteStatus.failed),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppNoteListTile(
                index: 0,
                title: title,
                typeLabel: type == null ? null : meetingTypeLabel(l10n, type),
                summary: summary,
                subtitle: 'Nov 29, 2026 14:05 · 12:34',
                status: status,
                trailing: const Icon(Icons.favorite_border_rounded),
                onTap: () {},
              ),
            ),
        ],
      ),
    ),
    _entry(context, 'NotesFilterBar', _FilterBarDemo(tags: tags)),
    _entry(
      context,
      'NotesSearchField',
      Column(
        children: [
          NotesSearchField(onQueryChanged: (_) {}),
          const SizedBox(height: AppSpacing.sm),
          NotesSearchField(notesCount: 42, onQueryChanged: (_) {}),
        ],
      ),
    ),
    _entry(
      context,
      'TagChips',
      TagChips(
        tags: tags,
        selectedIds: const {'1'},
        onToggle: (_) {},
        onAdd: () {},
      ),
    ),
    _entry(
      context,
      'MeetingNoteView: full summary',
      _DetailDemo(height: 1100, summary: _demoSummary),
    ),
    _entry(
      context,
      'MeetingNoteView: no summary (fallback)',
      const _DetailDemo(height: 560, summary: null),
    ),
  ];
}

Widget _entry(BuildContext context, String label, Widget child) => Padding(
  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: AppSpacing.sm),
      child,
    ],
  ),
);

/// Live filter row: taps update the selection.
class _FilterBarDemo extends StatefulWidget {
  const _FilterBarDemo({required this.tags});

  final List<NoteTag> tags;

  @override
  State<_FilterBarDemo> createState() => _FilterBarDemoState();
}

class _FilterBarDemoState extends State<_FilterBarDemo> {
  NotesFilter _filter = const NotesFilter();

  @override
  Widget build(BuildContext context) => NotesFilterBar(
    filter: _filter,
    tags: widget.tags,
    onChanged: (f) => setState(() => _filter = f),
  );
}

const _demoSummary = MeetingSummary(
  meetingType: MeetingType.workMeeting,
  summary: 'The team agreed to ship the new onboarding on Friday.',
  takeaways: ['Ship on Friday', 'QA owns the checklist'],
  topics: [
    MeetingSection(title: 'Release', items: ['Freeze on Wednesday']),
    MeetingSection(title: 'Hiring', items: ['Two designer interviews']),
  ],
  blocks: [
    MeetingSection(title: 'Decisions', items: ['No new scope this sprint']),
    MeetingSection(title: 'Action items', items: ['Anna: release notes']),
  ],
);

/// A meeting detail body with an in-memory tags cubit, view-only.
class _DetailDemo extends StatelessWidget {
  const _DetailDemo({required this.height, required this.summary});

  final double height;
  final MeetingSummary? summary;

  @override
  Widget build(BuildContext context) {
    final note = AudioNote(
      id: 'demo',
      userId: 'u',
      title: 'Weekly sync with the design team',
      audioPath: null,
      durationSeconds: 754,
      status: AudioNoteStatus.completed,
      createdAt: DateTime(2026, 11, 29, 14, 5),
      updatedAt: DateTime(2026, 11, 29, 14, 5),
      meetingType: summary?.meetingType,
    );
    final transcript = AudioNoteTranscript(
      id: 't',
      audioNoteId: 'demo',
      userId: 'u',
      transcriptText:
          'Anna: Let us lock the release for Friday. '
          'Ben: QA can own the checklist if we freeze on Wednesday.',
      createdAt: DateTime(2026, 11, 29),
    );

    return SizedBox(
      height: height,
      child: BlocProvider(
        create: (_) => TagsCubit(repository: _GalleryTagsRepository())..load(),
        child: AbsorbPointer(
          child: MeetingNoteView(
            note: note,
            summary: summary,
            transcript: transcript,
          ),
        ),
      ),
    );
  }
}

class _GalleryTagsRepository implements TagsRepository {
  final _tags = [
    NoteTag(id: '1', userId: 'u', name: 'design', createdAt: DateTime(2026)),
  ];

  @override
  Future<Either<Failure, List<NoteTag>>> listTags() async => Right(_tags);

  @override
  Future<Either<Failure, NoteTag>> createTag(String name) async =>
      const Left(UnexpectedFailure('gallery is read-only'));

  @override
  Future<Either<Failure, Unit>> deleteTag(String tagId) async =>
      const Right(unit);

  @override
  Future<Either<Failure, List<String>>> getTagIdsForNote(String noteId) async =>
      const Right(['1']);

  @override
  Future<Either<Failure, Unit>> setTagsForNote(
    String noteId,
    List<String> tagIds,
  ) async => const Right(unit);
}
