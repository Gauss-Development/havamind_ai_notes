import 'package:flutter/material.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

String audioNoteStatusLabel(AppLocalizations l10n, AudioNoteStatus status) =>
    switch (status) {
      AudioNoteStatus.draft => l10n.statusDraft,
      AudioNoteStatus.uploaded => l10n.statusUploaded,
      AudioNoteStatus.processingTranscription => l10n.statusTranscribing,
      AudioNoteStatus.processingAnalysis => l10n.statusAnalyzing,
      AudioNoteStatus.completed => l10n.statusReady,
      AudioNoteStatus.failed => l10n.statusFailed,
    };

Color audioNoteStatusColor(BuildContext context, AudioNoteStatus status) {
  final t = context.appTokens;
  switch (status) {
    case AudioNoteStatus.draft:
      return t.onSurfaceVariant;
    case AudioNoteStatus.uploaded:
    case AudioNoteStatus.processingTranscription:
    case AudioNoteStatus.processingAnalysis:
      // Cyan accent — "active / in-flight" pipeline state.
      return t.tertiary;
    case AudioNoteStatus.completed:
      // Teal — "ready / success" state.
      return t.secondary;
    case AudioNoteStatus.failed:
      return Theme.of(context).colorScheme.error;
  }
}
