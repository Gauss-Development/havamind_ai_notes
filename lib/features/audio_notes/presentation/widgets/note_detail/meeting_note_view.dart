import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_bullet.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_section_card.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/presentation/bloc/note_detail_bloc.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/note_meta_editing.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Detail body of a meeting note (`startup_analyses.meeting_summary` set).
/// `blocks` are rendered generically — no per-type code besides the label.
/// With [summary] null (analysis missing) it is a fallback: no type chip,
/// a "summary unavailable" card and the transcript, open.
///
/// [readOnly] drops tags, rename and type change, so no NoteDetailBloc or
/// TagsCubit is needed (onboarding sample). [header] scrolls above the note.
class MeetingNoteView extends StatelessWidget {
  const MeetingNoteView({
    super.key,
    required this.note,
    required this.summary,
    this.transcript,
    this.readOnly = false,
    this.header,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.base,
      AppSpacing.lg,
      AppSpacing.xxxl,
    ),
  });

  final AudioNote note;
  final MeetingSummary? summary;
  final AudioNoteTranscript? transcript;
  final bool readOnly;
  final Widget? header;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final summary = this.summary;
    final transcriptText = transcript?.transcriptText.trim() ?? '';
    final meta = formatNoteMeta(note, l10n);
    final bodyStyle = theme.textTheme.bodyLarge?.copyWith(
      height: 1.55,
      color: t.onSurfaceVariant,
    );

    return ListView(
      padding: padding,
      children: [
        ?header,
        Row(
          children: [
            if (summary != null) ...[
              _typeChip(context, effectiveMeetingType(note, summary)),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Text(
                meta,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: t.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (readOnly)
          // Sits under the host page's headlineMedium.
          Text(note.title, style: theme.textTheme.headlineSmall)
        else ...[
          _EditableTitle(note: note),
          const SizedBox(height: AppSpacing.base),
          NoteTagsSection(noteId: note.id),
        ],
        if (summary == null)
          _section(l10n.meetingSummary, [
            Text(l10n.notesSummaryUnavailable, style: bodyStyle),
          ])
        else ...[
          if (summary.summary.isNotEmpty)
            _section(l10n.meetingSummary, [
              Text(summary.summary, style: bodyStyle),
            ]),
          if (summary.takeaways.isNotEmpty)
            _section(l10n.meetingTakeaways, [
              for (final s in summary.takeaways) AppBullet(s),
            ]),
          if (summary.topics.isNotEmpty)
            _section(l10n.meetingTopics, [
              for (var i = 0; i < summary.topics.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                Text(
                  '${i + 1}. ${summary.topics[i].title}',
                  style: theme.textTheme.titleSmall,
                ),
                for (final p in summary.topics[i].items) AppBullet(p),
              ],
            ]),
          for (final block in summary.blocks)
            if (block.items.isNotEmpty)
              _section(block.title, [
                for (final s in block.items) AppBullet(s),
              ]),
        ],
        if (transcriptText.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              // Without a summary the transcript is all there is.
              initiallyExpanded: summary == null,
              title: Text(
                l10n.meetingTranscript,
                style: theme.textTheme.titleMedium,
              ),
              shape: const Border(),
              collapsedShape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                0,
                AppSpacing.base,
                AppSpacing.base,
              ),
              children: [SelectableText(transcriptText, style: bodyStyle)],
            ),
          ),
        ],
      ],
    );
  }

  Widget _typeChip(BuildContext context, MeetingType type) {
    final t = context.appTokens;
    final label = Text(meetingTypeLabel(AppLocalizations.of(context)!, type));
    final labelStyle = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(color: t.primary);
    if (readOnly) {
      return Chip(
        label: label,
        labelStyle: labelStyle,
        backgroundColor: t.surfaceContainer,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      );
    }
    return ActionChip(
      avatar: Icon(Icons.swap_horiz_rounded, size: 16, color: t.primary),
      label: label,
      labelStyle: labelStyle,
      backgroundColor: t.surfaceContainer,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      onPressed: () => _pickType(context, type),
    );
  }

  /// Spaced [AppSectionCard] for one summary section.
  static Widget _section(String eyebrow, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg),
    child: AppSectionCard(eyebrow: eyebrow, children: children),
  );

  Future<void> _pickType(BuildContext context, MeetingType current) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<MeetingType>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      // Scrolls when the sheet's height cap (9/16 of the screen) is short:
      // small phones, large text.
      builder: (ctx) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: Text(
                l10n.meetingChangeType,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              subtitle: Text(l10n.meetingChangeTypeHint),
            ),
            for (final type in MeetingType.values)
              ListTile(
                title: Text(meetingTypeLabel(l10n, type)),
                trailing: type == current
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(ctx, type),
              ),
            const SizedBox(height: AppSpacing.base),
          ],
        ),
      ),
    );
    if (picked != null && picked != current && context.mounted) {
      context.read<NoteDetailBloc>().add(
        NoteDetailEvent.meetingTypeChangeRequested(picked),
      );
    }
  }
}

/// Note title with a pencil; tapping either opens the rename sheet.
class _EditableTitle extends StatelessWidget {
  const _EditableTitle({required this.note});

  final AudioNote note;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: () => showRenameNoteSheet(context, note),
      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              note.title,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.sm,
              top: AppSpacing.sm,
            ),
            child: Icon(
              Icons.edit_outlined,
              size: 18,
              semanticLabel: l10n.renameNote,
              color: t.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
