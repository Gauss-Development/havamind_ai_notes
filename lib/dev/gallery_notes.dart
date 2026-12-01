// Gallery section owned by dan. Add one labelled entry per core widget.
//
// FavoriteButton is not shown: it needs a live FavoritesBloc.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/widgets/app_bullet.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_section_card.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/core/widgets/obsidian_note_list_tile.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/presentation/utils/audio_note_status_ui.dart';
import 'package:sample/features/tags/domain/entities/note_tag.dart';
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
      'AppNoteListTile × status',
      Column(
        children: [
          for (final status in AudioNoteStatus.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppNoteListTile(
                index: 0,
                title: 'Weekly sync with the design team',
                subtitle:
                    'Nov 29, 2026 14:05 · 12:34 · '
                    '${audioNoteStatusLabel(l10n, status)}',
                status: status,
                trailing: const Icon(Icons.favorite_border_rounded),
                onTap: () {},
              ),
            ),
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
