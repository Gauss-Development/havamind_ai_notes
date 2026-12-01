// Legacy (startup-analysis) note detail, moved as is from note_detail_page.
// Not restyled on purpose: it goes away in one piece once legacy notes get
// their read-only view. Everything plan-related lives here or below it.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_bottom_sheet.dart';
import 'package:sample/core/widgets/obsidian_gradient_button.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';
import 'package:sample/features/audio_notes/domain/utils/analysis_plan_gaps.dart';
import 'package:sample/features/audio_notes/presentation/bloc/note_detail_bloc.dart';
import 'package:sample/features/audio_notes/presentation/pages/plan_version_history_page.dart';
import 'package:sample/features/audio_notes/presentation/pages/refinement_recording_page.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/utils/plan_export_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/note_meta_editing.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/note_share_menu.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/plan_gaps_card.dart';
import 'package:sample/features/audio_notes/presentation/widgets/plan_export_sheet.dart';
import 'package:sample/features/audio_notes/presentation/widgets/plan_readiness_indicator.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

// ─── AppBar actions ──────────────────────────────────────────────────────────

/// Plan version history + share (with plan export) for a legacy note.
class LegacyNoteActions extends StatelessWidget {
  const LegacyNoteActions({
    super.key,
    required this.note,
    required this.analysis,
    this.transcript,
  });

  final AudioNote note;
  final StartupAnalysis analysis;
  final AudioNoteTranscript? transcript;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.versionHistory,
          icon: const Icon(Icons.history_rounded),
          onPressed: () => _openVersionHistory(context),
        ),
        NoteShareMenu(
          text: () => NoteShareFormatter.format(
            note: note,
            transcript: transcript,
            analysis: analysis,
          ),
          extra: PlanExportFormatter.hasExportableContent(analysis)
              ? (
                  label: l10n.exportPlan,
                  icon: Icons.description_outlined,
                  onTap: () =>
                      showPlanExportSheet(context: context, analysis: analysis),
                )
              : null,
        ),
      ],
    );
  }

  Future<void> _openVersionHistory(BuildContext context) async {
    final restored = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            PlanVersionHistoryPage(planId: analysis.id, noteId: note.id),
      ),
    );
    if (restored == true && context.mounted) {
      context.read<NoteDetailBloc>().add(
        NoteDetailEvent.loadRequested(note.id),
      );
    }
  }
}

// ─── Completed view — tabbed ─────────────────────────────────────────────────

/// Tabbed summary / analysis / transcript of a legacy startup-analysis note.
class LegacyNoteView extends StatelessWidget {
  const LegacyNoteView({
    super.key,
    required this.note,
    this.transcript,
    this.analysis,
  });

  /// Notes analysed before meeting summaries existed.
  static bool handles(StartupAnalysis? analysis) =>
      analysis != null && analysis.meetingSummary == null;

  final AudioNote note;
  final AudioNoteTranscript? transcript;
  final StartupAnalysis? analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.summary),
              Tab(text: l10n.analysis),
              Tab(text: l10n.transcript),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _SummaryTab(note: note, analysis: analysis),
                _AnalysisTab(
                  note: note,
                  analysis: analysis,
                  onAnswerByVoice: (index, question) async {
                    final refined = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (_) => RefinementRecordingPage(
                          noteId: note.id,
                          followUpQuestionId: index.toString(),
                          followUpQuestionText: question,
                        ),
                      ),
                    );
                    if (refined == true && context.mounted) {
                      context.read<NoteDetailBloc>().add(
                        NoteDetailEvent.loadRequested(note.id),
                      );
                    }
                  },
                ),
                _TranscriptTab(transcript: transcript),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tab 1: Summary ──────────────────────────────────────────────────────────

class _SummaryTab extends StatefulWidget {
  const _SummaryTab({required this.note, this.analysis});

  final AudioNote note;
  final StartupAnalysis? analysis;

  @override
  State<_SummaryTab> createState() => _SummaryTabState();
}

class _SummaryTabState extends State<_SummaryTab> {
  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.xxxl,
      ),
      children: [
        Row(
          children: [
            Text(
              formatNoteDate(widget.note.createdAt, l10n),
              style: theme.textTheme.bodySmall,
            ),
            if (widget.note.durationSeconds > 0) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                '•  ${AudioNoteDurationFormatter.mmSs(widget.note.durationSeconds)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: t.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        GestureDetector(
          onTap: () => showRenameNoteSheet(context, widget.note),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.note.title,
                  style: theme.textTheme.headlineLarge,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: t.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        NoteTagsSection(noteId: widget.note.id),
        if (widget.analysis?.shortSummary != null) ...[
          const SizedBox(height: AppSpacing.lg),
          GestureDetector(
            onTap: () => _editField(
              context,
              title: l10n.editSummary,
              value: widget.analysis!.shortSummary,
              field: StartupAnalysisEditableField.shortSummary,
            ),
            child: Text(
              widget.analysis!.shortSummary!,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.55,
                color: t.onSurfaceVariant,
              ),
            ),
          ),
        ],
        if (widget.analysis != null) ...[
          const SizedBox(height: AppSpacing.xl),
          PlanReadinessIndicator(
            readiness: computePlanReadiness(widget.analysis!),
          ),
          const SizedBox(height: AppSpacing.xl),
          _VentureIntelligence(
            marketPotential: widget.analysis!.marketPotentialScore ?? 0,
            technicalComplexity: widget.analysis!.technicalComplexityScore ?? 0,
          ),
          const SizedBox(height: AppSpacing.xl),
          Builder(
            builder: (context) {
              final gaps = findAnalysisPlanGaps(widget.analysis!);
              return Column(
                children: [
                  if (gaps.isNotEmpty) ...[
                    PlanGapsCard(
                      gaps: gaps,
                      onAnswerByVoice: (field, question) =>
                          _openRefinementRecording(
                            context,
                            followUpQuestionId: field.name,
                            followUpQuestionText: question,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                  ],
                ],
              );
            },
          ),
          ObsidianGradientButton(
            onPressed: () => _openRefinementRecording(context),
            icon: Icons.mic_rounded,
            label: l10n.continueRecording,
          ),
        ],
      ],
    );
  }

  Future<void> _openRefinementRecording(
    BuildContext context, {
    String? followUpQuestionId,
    String? followUpQuestionText,
  }) async {
    final refined = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => RefinementRecordingPage(
          noteId: widget.note.id,
          followUpQuestionId: followUpQuestionId,
          followUpQuestionText: followUpQuestionText,
        ),
      ),
    );
    if (refined == true && context.mounted) {
      // Refresh the detail page to show updated plan
      context.read<NoteDetailBloc>().add(
        NoteDetailEvent.loadRequested(widget.note.id),
      );
    }
  }

  Future<void> _editField(
    BuildContext context, {
    required String title,
    required String? value,
    required StartupAnalysisEditableField field,
  }) async {
    final result = await showEditBottomSheet(
      context: context,
      title: title,
      initialValue: value,
    );
    if (result != null && context.mounted) {
      context.read<NoteDetailBloc>().add(
        NoteDetailEvent.analysisFieldUpdated(field: field, value: result),
      );
    }
  }
}

// ─── Tab 2: Analysis ─────────────────────────────────────────────────────────

class _AnalysisTab extends StatelessWidget {
  const _AnalysisTab({required this.note, this.analysis, this.onAnswerByVoice});

  final AudioNote note;
  final StartupAnalysis? analysis;
  final void Function(int index, String question)? onAnswerByVoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.obsidian;
    final l10n = AppLocalizations.of(context)!;

    if (analysis == null) {
      return Center(
        child: Text(
          l10n.noAnalysisAvailable,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: t.onSurfaceVariant,
          ),
        ),
      );
    }

    final cards = [
      _AnalysisEntry(
        label: l10n.theProblem,
        value: analysis!.problem,
        icon: Icons.report_problem_outlined,
        field: StartupAnalysisEditableField.problem,
      ),
      _AnalysisEntry(
        label: l10n.theSolution,
        value: analysis!.solution,
        icon: Icons.auto_awesome_outlined,
        field: StartupAnalysisEditableField.solution,
      ),
      _AnalysisEntry(
        label: l10n.targetAudience,
        value: analysis!.targetAudience,
        icon: Icons.groups_2_outlined,
        field: StartupAnalysisEditableField.targetAudience,
      ),
      _AnalysisEntry(
        label: l10n.businessModel,
        value: analysis!.businessModel,
        icon: Icons.payments_outlined,
        field: StartupAnalysisEditableField.businessModel,
      ),
      _AnalysisEntry(
        label: l10n.keyMetrics,
        value: analysis!.keyMetrics,
        icon: Icons.analytics_outlined,
        field: StartupAnalysisEditableField.keyMetrics,
      ),
      _AnalysisEntry(
        label: l10n.advantages,
        value: analysis!.advantages,
        icon: Icons.star_outline_rounded,
        field: StartupAnalysisEditableField.advantages,
      ),
      _AnalysisEntry(
        label: l10n.risksAndGaps,
        value: analysis!.risksGaps,
        icon: Icons.warning_amber_rounded,
        field: StartupAnalysisEditableField.risksGaps,
      ),
    ];

    final hasFollowUp =
        analysis!.followUpQuestions != null &&
        analysis!.followUpQuestions!.isNotEmpty;

    // CustomScrollView + slivers so the analysis cards are virtualised
    // (only visible ones lay out) instead of being eagerly composed
    // every time the parent BLoC emits — important since realtime
    // updates rebuild this whole tree on each row UPDATE.
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.base,
            AppSpacing.lg,
            0,
          ),
          sliver: SliverList.separated(
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) => _CollapsibleAnalysisCard(entry: cards[i]),
          ),
        ),
        if (hasFollowUp) ...[
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            sliver: SliverToBoxAdapter(
              child: _FollowUpQuestionsCard(
                questions: analysis!.followUpQuestions!,
                onAnswerByVoice: onAnswerByVoice,
              ),
            ),
          ),
        ] else
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
      ],
    );
  }
}

class _AnalysisEntry {
  const _AnalysisEntry({
    required this.label,
    required this.value,
    required this.icon,
    required this.field,
  });

  final String label;
  final String? value;
  final IconData icon;
  final StartupAnalysisEditableField field;
}

class _CollapsibleAnalysisCard extends StatefulWidget {
  const _CollapsibleAnalysisCard({required this.entry});

  final _AnalysisEntry entry;

  @override
  State<_CollapsibleAnalysisCard> createState() =>
      _CollapsibleAnalysisCardState();
}

class _CollapsibleAnalysisCardState extends State<_CollapsibleAnalysisCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final hasContent =
        widget.entry.value != null && widget.entry.value!.isNotEmpty;
    final preview = hasContent
        ? (widget.entry.value!.length > 80
              ? '${widget.entry.value!.substring(0, 80)}...'
              : widget.entry.value!)
        : l10n.noData;

    return Container(
      decoration: BoxDecoration(
        color: t.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
        border: Border.all(color: t.ghostBorder(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.base),
              child: Row(
                children: [
                  Icon(widget.entry.icon, size: 18, color: t.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.entry.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: t.primary,
                          ),
                        ),
                        if (!_expanded) ...[
                          const SizedBox(height: 2),
                          Text(
                            preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: t.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                0,
                AppSpacing.base,
                AppSpacing.base,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.entry.value ?? l10n.noData,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      color: t.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _edit(context),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: Text(l10n.edit),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
            sizeCurve: Curves.easeOutCubic,
          ),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final result = await showEditBottomSheet(
      context: context,
      title: AppLocalizations.of(
        context,
      )!.meetingEditField(widget.entry.label.toLowerCase()),
      initialValue: widget.entry.value,
    );
    if (result != null && context.mounted) {
      context.read<NoteDetailBloc>().add(
        NoteDetailEvent.analysisFieldUpdated(
          field: widget.entry.field,
          value: result,
        ),
      );
    }
  }
}

class _FollowUpQuestionsCard extends StatelessWidget {
  const _FollowUpQuestionsCard({required this.questions, this.onAnswerByVoice});

  final List<String> questions;
  final void Function(int index, String question)? onAnswerByVoice;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: t.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
        border: Border.all(color: t.ghostBorder(0.12)),
      ),
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.help_outline_rounded, size: 18, color: t.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.followUpQuestions,
                style: theme.textTheme.labelSmall?.copyWith(color: t.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < questions.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1}.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: t.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    questions[i],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      color: t.onSurfaceVariant,
                    ),
                  ),
                ),
                if (onAnswerByVoice != null)
                  IconButton(
                    onPressed: () => onAnswerByVoice!(i, questions[i]),
                    icon: Icon(Icons.mic_rounded, size: 18, color: t.primary),
                    tooltip: l10n.answerByVoice,
                  ),
              ],
            ),
            if (i < questions.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

// ─── Tab 3: Transcript ───────────────────────────────────────────────────────

class _TranscriptTab extends StatelessWidget {
  const _TranscriptTab({this.transcript});

  final AudioNoteTranscript? transcript;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final text = transcript?.transcriptText.trim();

    if (text == null || text.isEmpty) {
      return Center(
        child: Text(
          l10n.transcriptNotAvailable,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: t.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.xxxl,
      ),
      children: [
        Row(
          children: [
            Text(l10n.rawTranscription, style: theme.textTheme.titleMedium),
            const Spacer(),
            if (transcript?.language != null)
              Text(
                transcript!.language!.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: t.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        SelectableText(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.65,
            color: t.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ─── Shared widgets ──────────────────────────────────────────────────────────

class _VentureIntelligence extends StatelessWidget {
  const _VentureIntelligence({
    required this.marketPotential,
    required this.technicalComplexity,
  });

  final int marketPotential;
  final int technicalComplexity;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: t.surfaceContainer,
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.ventureIntelligence, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.base),
          _MetricProgress(
            label: l10n.marketPotential,
            value: marketPotential,
            accent: t.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricProgress(
            label: l10n.technicalComplexity,
            value: technicalComplexity,
            accent: t.secondary,
          ),
        ],
      ),
    );
  }
}

class _MetricProgress extends StatelessWidget {
  const _MetricProgress({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final int value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: t.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              '$value%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusFull),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 6,
            color: accent,
            backgroundColor: t.surfaceContainerLow,
          ),
        ),
      ],
    );
  }
}
