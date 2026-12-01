import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_status_pill.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/presentation/utils/audio_note_status_ui.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Note row used in lists (Meetings, Favorites, search results).
///
/// Surface: [AppCard] (tonal, `radiusXl`, no border). Optional meeting
/// [typeLabel] pill and one-line [summary] above the [subtitle] meta.
/// Status shows only until the note is ready: a spinner while processing,
/// an alert icon on failure — shape plus color, never color alone.
class AppNoteListTile extends StatelessWidget {
  const AppNoteListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.status,
    required this.index,
    this.trailing,
    this.typeLabel,
    this.summary,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final AudioNoteStatus status;
  final int index;
  final Widget? trailing;
  final String? typeLabel;
  final String? summary;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: t.onSurfaceVariant,
      height: 1.35,
    );

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTapTarget.minSize),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (typeLabel != null) ...[
                    AppStatusPill(
                      label: typeLabel!,
                      tone: AppStatusPillTone.brand,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (summary != null && summary!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      summary!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: t.onSurfaceVariant,
                        height: 1.35,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: muted,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _StatusIndicator(status: status),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.xs),
              trailing!,
            ],
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              color: t.onSurfaceVariant.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nothing for ready notes and drafts; spinner / alert otherwise.
class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator({required this.status});

  final AudioNoteStatus status;

  @override
  Widget build(BuildContext context) {
    final color = audioNoteStatusColor(context, status);
    final label = audioNoteStatusLabel(AppLocalizations.of(context)!, status);

    if (status.isPendingPipeline) {
      return Semantics(
        label: label,
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
      );
    }

    if (status == AudioNoteStatus.failed) {
      return Icon(
        Icons.error_outline_rounded,
        size: 18,
        color: color,
        semanticLabel: label,
      );
    }

    return const SizedBox.shrink();
  }
}

// ── Backwards-compatible alias ────────────────────────────────────────────

/// Alias for [AppNoteListTile]. Prefer the new name in new code.
class ObsidianNoteListTile extends StatelessWidget {
  const ObsidianNoteListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.status,
    required this.index,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final AudioNoteStatus status;
  final int index;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppNoteListTile(
    title: title,
    subtitle: subtitle,
    onTap: onTap,
    status: status,
    index: index,
    trailing: trailing,
  );
}
