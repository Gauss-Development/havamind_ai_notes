import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/constants/store_links.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/widgets/app_state_view.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_status.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note_transcript.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';
import 'package:sample/features/audio_notes/presentation/bloc/note_detail_bloc.dart';
import 'package:sample/features/audio_notes/presentation/utils/audio_note_status_ui.dart';
import 'package:sample/features/audio_notes/presentation/utils/meeting_share_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/legacy_note_view.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/meeting_note_view.dart';
import 'package:sample/features/audio_notes/presentation/widgets/note_detail/note_share_menu.dart';
import 'package:sample/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Note detail shell: AppBar, loading / processing / error states, and the
/// choice of body — meeting view (also the no-summary fallback) or legacy.
class NoteDetailPage extends StatelessWidget {
  const NoteDetailPage({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NoteDetailBloc>(param1: noteId),
      child: NoteDetailView(noteId: noteId),
    );
  }
}

/// [NoteDetailPage] without its bloc, for tests and the gallery.
class NoteDetailView extends StatelessWidget {
  const NoteDetailView({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteDetailBloc, NoteDetailState>(
      listener: (context, state) {
        state.maybeWhen(
          failure: (m) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(m)));
          },
          deleted: () {
            // Pop after this frame so we never paint `deleted` as an empty
            // scaffold while the bloc may still transition (e.g. watch race).
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              Navigator.of(context).maybePop(true);
            });
          },
          orElse: () {},
        );
      },
      builder: (context, state) {
        final theme = Theme.of(context);
        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.note, style: theme.textTheme.titleMedium),
            centerTitle: true,
            actions: [
              FavoriteButton(noteId: noteId),
              ...state.maybeWhen(
                loaded: (note, transcript, analysis) => [
                  if (LegacyNoteView.handles(analysis))
                    LegacyNoteActions(
                      note: note,
                      analysis: analysis!,
                      transcript: transcript,
                    )
                  else
                    NoteShareMenu(
                      text: () => MeetingShareFormatter.format(
                        note: note,
                        summary: analysis?.meetingSummary,
                        transcript: transcript,
                        l10n: l10n,
                        storeUrl: storeUrlFor(defaultTargetPlatform),
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.deleteNote,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _confirmDelete(context),
                  ),
                ],
                orElse: () => const <Widget>[],
              ),
            ],
          ),
          body: state.when(
            initial: () => const AppStateView.loading(),
            loading: () => const AppStateView.loading(),
            loaded: (note, transcript, analysis) => _LoadedBody(
              note: note,
              transcript: transcript,
              analysis: analysis,
            ),
            deleted: () => const AppStateView.loading(),
            failure: (m) => AppStateView.error(
              message: m,
              onRetry: () => context.read<NoteDetailBloc>().add(
                NoteDetailEvent.loadRequested(noteId),
              ),
              child: const _BackButton(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteNote, style: theme.textTheme.titleLarge),
        content: Text(l10n.deleteNoteBody, style: theme.textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<NoteDetailBloc>().add(
        const NoteDetailEvent.deleteRequested(),
      );
    }
  }
}

// ─── Loaded body ─────────────────────────────────────────────────────────────

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({required this.note, this.transcript, this.analysis});

  final AudioNote note;
  final AudioNoteTranscript? transcript;
  final StartupAnalysis? analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (note.status.isPendingPipeline) {
      return AppStateView.loading(
        title: note.status == AudioNoteStatus.uploaded
            ? l10n.startingProcessing
            : audioNoteStatusLabel(l10n, note.status),
        message: l10n.processingWait,
      );
    }

    if (note.status == AudioNoteStatus.failed) {
      final error = note.lastProcessingError?.trim() ?? '';
      return AppStateView.error(
        title: l10n.processingFailed,
        message: error.isEmpty ? l10n.retryHint : '${l10n.retryHint}\n\n$error',
        retryLabel: l10n.retryProcessing,
        onRetry: () => context.read<NoteDetailBloc>().add(
          const NoteDetailEvent.retryProcessing(),
        ),
        child: const _BackButton(),
      );
    }

    if (LegacyNoteView.handles(analysis)) {
      return LegacyNoteView(
        note: note,
        transcript: transcript,
        analysis: analysis,
      );
    }

    // Meeting summary, or none at all (analysis missing): the meeting view
    // shows a "summary unavailable" card and the transcript.
    return MeetingNoteView(
      note: note,
      summary: analysis?.meetingSummary,
      transcript: transcript,
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.of(context).maybePop(),
    child: Text(AppLocalizations.of(context)!.notesBack),
  );
}
