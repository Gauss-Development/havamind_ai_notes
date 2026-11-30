import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/widgets/app_bottom_sheet.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/presentation/bloc/note_detail_bloc.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';
import 'package:sample/features/tags/presentation/widgets/tag_chips.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Rename sheet shared by the legacy and the meeting detail views.
Future<void> showRenameNoteSheet(BuildContext context, AudioNote note) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showEditBottomSheet(
    context: context,
    title: l10n.renameNote,
    initialValue: note.title,
    hintText: l10n.meetingTitleHint,
    maxLines: 2,
    minLines: 1,
  );
  if (result != null && context.mounted) {
    context.read<NoteDetailBloc>().add(NoteDetailEvent.titleUpdated(result));
  }
}

/// Tag chips of one note with toggle + "new tag".
class NoteTagsSection extends StatefulWidget {
  const NoteTagsSection({super.key, required this.noteId});

  final String noteId;

  @override
  State<NoteTagsSection> createState() => _NoteTagsSectionState();
}

class _NoteTagsSectionState extends State<NoteTagsSection> {
  Set<String> _selectedTagIds = {};

  @override
  void initState() {
    super.initState();
    _loadNoteTags();
  }

  Future<void> _loadNoteTags() async {
    final cubit = context.read<TagsCubit>();
    final ids = await cubit.getTagIdsForNote(widget.noteId);
    if (mounted) setState(() => _selectedTagIds = ids.toSet());
  }

  Future<void> _toggleTag(String tagId) async {
    final updated = Set<String>.from(_selectedTagIds);
    if (updated.contains(tagId)) {
      updated.remove(tagId);
    } else {
      updated.add(tagId);
    }
    setState(() => _selectedTagIds = updated);
    await context.read<TagsCubit>().setTagsForNote(
      widget.noteId,
      updated.toList(),
    );
  }

  Future<void> _addTag() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showEditBottomSheet(
      context: context,
      title: l10n.meetingNewTag,
      hintText: l10n.meetingTagNameHint,
      maxLines: 1,
      minLines: 1,
      saveLabel: l10n.meetingCreateTag,
    );
    if (result != null && mounted) {
      final cubit = context.read<TagsCubit>();
      await cubit.create(result);
      // Auto-select the newly created tag
      final newTag = cubit.state.tags
          .where((t) => t.name == result)
          .firstOrNull;
      if (newTag != null) {
        await _toggleTag(newTag.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TagsCubit, TagsState>(
      builder: (context, tagsState) {
        return TagChips(
          tags: tagsState.tags,
          selectedIds: _selectedTagIds,
          onToggle: _toggleTag,
          onAdd: _addTag,
        );
      },
    );
  }
}
