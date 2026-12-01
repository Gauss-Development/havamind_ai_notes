import 'package:flutter/material.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/bloc/notes_filter.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/tags/domain/entities/note_tag.dart';
import 'package:sample/features/tags/presentation/widgets/tag_chips.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// One scrollable chip row: All, Favorites, the meeting types, then tags.
class NotesFilterBar extends StatelessWidget {
  const NotesFilterBar({
    super.key,
    required this.filter,
    required this.tags,
    required this.onChanged,
  });

  final NotesFilter filter;
  final List<NoteTag> tags;
  final ValueChanged<NotesFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TagChips(
      tags: tags,
      selectedIds: filter.tagIds,
      onToggle: (id) => onChanged(filter.toggleTag(id)),
      leading: [
        (
          label: l10n.notesFilterAll,
          selected: filter.isAll,
          onSelected: () => onChanged(const NotesFilter()),
        ),
        (
          label: l10n.favorites,
          selected: filter.favoritesOnly,
          onSelected: () => onChanged(filter.toggleFavorites()),
        ),
        for (final type in MeetingType.values)
          (
            label: meetingTypeLabel(l10n, type),
            selected: filter.meetingType == type,
            onSelected: () => onChanged(filter.toggleType(type)),
          ),
      ],
    );
  }
}
