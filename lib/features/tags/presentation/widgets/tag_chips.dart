import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/features/tags/domain/entities/note_tag.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// A non-tag filter chip shown before the tags in the same row.
typedef TagChipsOption = ({
  String label,
  bool selected,
  VoidCallback onSelected,
});

/// Displays a horizontal list of tag chips with optional selection.
/// [leading] chips share the row and the tag chip style.
class TagChips extends StatelessWidget {
  const TagChips({
    super.key,
    required this.tags,
    this.selectedIds = const {},
    this.onToggle,
    this.onAdd,
    this.leading = const [],
  });

  final List<NoteTag> tags;
  final List<TagChipsOption> leading;
  final Set<String> selectedIds;
  final void Function(String tagId)? onToggle;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);

    Widget chip({
      required String label,
      required bool selected,
      required ValueChanged<bool>? onSelected,
    }) => Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        selectedColor: t.primaryContainer,
        checkmarkColor: t.primary,
        backgroundColor: t.surfaceContainerLowest,
        side: BorderSide.none,
        labelStyle: theme.textTheme.labelMedium,
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final o in leading)
            chip(
              label: o.label,
              selected: o.selected,
              onSelected: (_) => o.onSelected(),
            ),
          if (onAdd != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ActionChip(
                avatar: Icon(Icons.add, size: 16, color: t.primary),
                label: Text(
                  AppLocalizations.of(context)!.addTag,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: t.primary,
                  ),
                ),
                backgroundColor: t.primaryContainer,
                side: BorderSide.none,
                onPressed: onAdd,
              ),
            ),
          for (final tag in tags)
            chip(
              label: tag.name,
              selected: selectedIds.contains(tag.id),
              onSelected: onToggle != null ? (_) => onToggle!(tag.id) : null,
            ),
        ],
      ),
    );
  }
}
