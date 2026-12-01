import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Pill search input for the Meetings screen. Reports the query after
/// [debounce]; clearing reports an empty query at once. No border: focus
/// lifts the fill one tone.
class NotesSearchField extends StatefulWidget {
  const NotesSearchField({
    super.key,
    required this.onQueryChanged,
    this.notesCount,
    this.debounce = const Duration(milliseconds: 350),
  });

  final ValueChanged<String> onQueryChanged;

  /// Total notes for the placeholder; null or 0 shows the generic hint.
  final int? notesCount;
  final Duration debounce;

  @override
  State<NotesSearchField> createState() => _NotesSearchFieldState();
}

class _NotesSearchFieldState extends State<NotesSearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      widget.onQueryChanged('');
      return;
    }
    _debounce = Timer(widget.debounce, () => widget.onQueryChanged(text));
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.appTokens;
    final theme = Theme.of(context);
    final count = widget.notesCount;
    final hint = (count == null || count == 0)
        ? l10n.searchNotes
        : l10n.searchNNotesPlaceholder(count);

    return ListenableBuilder(
      listenable: Listenable.merge([_focusNode, _controller]),
      builder: (context, _) {
        final focused = _focusNode.hasFocus;
        final hasValue = _controller.text.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          height: AppTapTarget.minSize,
          padding: const EdgeInsets.only(left: AppSpacing.base),
          decoration: BoxDecoration(
            color: focused ? t.surfaceContainer : t.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                color: focused ? t.primary : t.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: _onChanged,
                  onTapOutside: (_) => _focusNode.unfocus(),
                  textInputAction: TextInputAction.search,
                  cursorColor: t.primary,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: hint,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: t.onSurfaceVariant.withValues(alpha: 0.55),
                    ),
                  ),
                ),
              ),
              if (hasValue)
                IconButton(
                  onPressed: _clear,
                  tooltip: l10n.clearSearch,
                  icon: Icon(
                    Icons.cancel_rounded,
                    size: 20,
                    color: t.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                )
              else
                const SizedBox(width: AppSpacing.base),
            ],
          ),
        );
      },
    );
  }
}
