import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/features/audio_notes/data/datasources/pending_recordings_local_data_source.dart';
import 'package:sample/features/audio_notes/presentation/cubit/pending_recordings_cubit.dart';
import 'package:sample/features/audio_notes/presentation/utils/note_meta_format.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// The newest take left on this device, with upload / delete. Nothing
/// when there is none. [onUploaded] runs after a take became a note.
class PendingRecordingBanner extends StatelessWidget {
  const PendingRecordingBanner({super.key, required this.onUploaded});

  final VoidCallback onUploaded;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PendingRecordingsCubit, PendingRecordingsState>(
      builder: (context, state) {
        if (state.recordings.isEmpty) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final take = state.recordings.first;
        final uploading = state.uploadingPath == take.path;
        final date = formatNoteDate(take.createdAt, l10n);
        final more = state.recordings.length - 1;
        final text = [
          take.isDamaged
              ? l10n.orphanDamaged(date)
              : l10n.orphanPending(
                  date,
                  AudioNoteDurationFormatter.mmSs(take.durationSeconds!),
                ),
          if (more > 0) l10n.orphanMore(more),
        ].join(' ');

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            0,
            AppSpacing.base,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBanner(
                text: text,
                tone: take.isDamaged
                    ? AppBannerTone.error
                    : AppBannerTone.warning,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.sm,
                children: [
                  TextButton(
                    onPressed: uploading ? null : () => _discard(context, take),
                    child: Text(l10n.delete),
                  ),
                  if (!take.isDamaged)
                    AppGradientButton(
                      onPressed: uploading
                          ? null
                          : () => _upload(context, take),
                      isLoading: uploading,
                      label: l10n.orphanUpload,
                      icon: Icons.cloud_upload_rounded,
                      variant: AppButtonVariant.filled,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _upload(BuildContext context, PendingRecording take) async {
    final messenger = ScaffoldMessenger.of(context);
    final failedText = AppLocalizations.of(context)!.orphanUploadFailed;
    final ok = await context.read<PendingRecordingsCubit>().upload(take);
    // Refresh either way: a failed processing still leaves a note row.
    onUploaded();
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failedText)));
  }

  Future<void> _discard(BuildContext context, PendingRecording take) async {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<PendingRecordingsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.recordDiscardConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.discard(take);
  }
}
