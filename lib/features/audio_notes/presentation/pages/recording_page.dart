import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/features/audio_notes/presentation/bloc/recording_bloc.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_mic_action_button.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_waveform_sketch.dart';
import 'package:sample/features/subscription/presentation/widgets/paywall_sheet.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class RecordingPage extends StatelessWidget {
  const RecordingPage({super.key, this.initialTemplateId});

  final String? initialTemplateId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordingBloc(
        recordingService: getIt(),
        processLocalAudioNote: getIt(),
        getCurrentUsage: getIt(),
        initialTemplateId: initialTemplateId,
      )..add(const RecordingEvent.opened()),
      child: const _RecordingView(),
    );
  }
}

class _RecordingView extends StatelessWidget {
  const _RecordingView();

  RecordingMicScale _micScaleForHeight(double height) {
    if (height < 560) return RecordingMicScale.small;
    if (height < 680) return RecordingMicScale.compact;
    return RecordingMicScale.normal;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RecordingBloc, RecordingState>(
      listener: (context, state) {
        state.maybeWhen(
          failure: (error) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(_errorText(l10n, error))));
          },
          limitReached: () {
            showPaywallSheet(context, limitReached: true);
          },
          success: (note) => Navigator.of(context).pop(note),
          orElse: () {},
        );
      },
      builder: (context, state) {
        final t = context.appTokens;
        final theme = Theme.of(context);

        final elapsed = state.maybeWhen(
          recording: (seconds, _, _) => seconds,
          readyToSave: (_, duration, _) => duration,
          orElse: () => 0,
        );
        final isRecording = state.maybeWhen(
          recording: (_, _, _) => true,
          orElse: () => false,
        );
        final isPaused = state.maybeWhen(
          recording: (_, _, paused) => paused,
          orElse: () => false,
        );
        final isActivelyRecording = isRecording && !isPaused;
        // A take that exists only on this device: leaving would delete it.
        final hasUnsavedTake = state.maybeWhen(
          recording: (_, _, _) => true,
          readyToSave: (_, _, _) => true,
          orElse: () => false,
        );

        return PopScope(
          canPop: !hasUnsavedTake,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (await _confirmLeave(context) && context.mounted) {
              // bloc.close() cancels the recorder and deletes the file.
              Navigator.of(context).pop(false);
            }
          },
          child: Scaffold(
            backgroundColor: t.surface,
            appBar: AppBar(
              leading: IconButton(
                onPressed: () => Navigator.of(context).maybePop(false),
                icon: const Icon(Icons.close_rounded),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              ),
              title: Text(
                l10n.flowRecordingTitle,
                style: theme.textTheme.titleMedium,
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 680;
                  final micScale = _micScaleForHeight(constraints.maxHeight);

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: compact
                                        ? AppSpacing.sm
                                        : AppSpacing.lg,
                                  ),
                                  Text(
                                    AudioNoteDurationFormatter.mmSs(elapsed),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.displayLarge
                                        ?.copyWith(
                                          fontSize: compact ? 40 : 52,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: compact ? -0.8 : -1.2,
                                        ),
                                  ),
                                  SizedBox(
                                    height: compact
                                        ? AppSpacing.xs
                                        : AppSpacing.sm,
                                  ),
                                  Text(
                                    !isRecording
                                        ? l10n.readyToCapture
                                        : isPaused
                                        ? l10n.paused
                                        : l10n.recording,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isActivelyRecording
                                          ? t.primary
                                          : t.onSurfaceVariant.withValues(
                                              alpha: 0.75,
                                            ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: compact
                                        ? AppSpacing.lg
                                        : AppSpacing.xl,
                                  ),
                                  RecordingWaveformSketch(
                                    color: t.primary,
                                    isAnimating: isActivelyRecording,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (state.maybeWhen(
                          idle: (_, _) => true,
                          recording: (_, _, _) => true,
                          orElse: () => false,
                        )) ...[
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: RecordingMicActionButton(
                              color: t.primary,
                              iconColor: t.onPrimaryButton,
                              icon: !isRecording
                                  ? Icons.mic_rounded
                                  : isPaused
                                  ? Icons.mic_rounded
                                  : Icons.pause_rounded,
                              semanticLabel: !isRecording
                                  ? l10n.record
                                  : isPaused
                                  ? l10n.resumeRecording
                                  : l10n.pauseRecording,
                              scale: micScale,
                              onPressed: () {
                                final bloc = context.read<RecordingBloc>();
                                if (!isRecording) {
                                  bloc.add(const RecordingEvent.startPressed());
                                } else if (isPaused) {
                                  bloc.add(
                                    const RecordingEvent.resumePressed(),
                                  );
                                } else {
                                  bloc.add(const RecordingEvent.pausePressed());
                                }
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          alignment: Alignment.topCenter,
                          child: _RecordingFooterControls(
                            state: state,
                            tokens: t,
                            l10n: l10n,
                          ),
                        ),
                        Text(
                          _maxHint(
                            l10n,
                            context.read<RecordingBloc>().maxSeconds,
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: t.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

Future<bool> _confirmLeave(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final colorScheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.recordLeaveTitle),
      content: Text(l10n.recordLeaveBody),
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
          child: Text(l10n.recordLeaveConfirm),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

String _errorText(AppLocalizations l10n, RecordingError error) =>
    switch (error) {
      RecordingError.micDenied => l10n.recordErrorMicDenied,
      RecordingError.micBlocked => l10n.recordErrorMicBlocked,
      RecordingError.micBusy => l10n.recordErrorMicBusy,
      RecordingError.failed => l10n.recordErrorFailed,
      RecordingError.processingFailed => l10n.recordErrorProcessingFailed,
    };

/// Quota left caps the take; round up so 30 s left reads "1 minute", not 0.
String _maxHint(AppLocalizations l10n, int maxSeconds) => maxSeconds > 0
    ? l10n.maxMinutes((maxSeconds + 59) ~/ 60)
    : l10n.limitReached;

class _RecordingFooterControls extends StatelessWidget {
  const _RecordingFooterControls({
    required this.state,
    required this.tokens,
    required this.l10n,
  });

  final RecordingState state;
  final AppTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return state.maybeWhen(
      recording: (_, _, _) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.read<RecordingBloc>().add(
                  const RecordingEvent.cancelPressed(),
                ),
                child: Text(l10n.cancel),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context.read<RecordingBloc>().add(
                  const RecordingEvent.stopPressed(),
                ),
                icon: const Icon(Icons.check_rounded, size: 20),
                label: Text(l10n.finishRecording),
              ),
            ),
          ],
        ),
      ),
      // After a failed upload the same buttons become "delete" (cancel
      // deletes the file) and "retry upload" (save re-sends the same file).
      readyToSave: (path, duration, uploadFailed) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (uploadFailed) ...[
              AppBanner(
                text: l10n.recordErrorUploadFailed,
                tone: AppBannerTone.error,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.read<RecordingBloc>().add(
                      const RecordingEvent.cancelPressed(),
                    ),
                    child: Text(
                      uploadFailed ? l10n.recordDiscard : l10n.cancel,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.read<RecordingBloc>().add(
                      const RecordingEvent.savePressed(),
                    ),
                    child: Text(
                      uploadFailed
                          ? l10n.recordRetryUpload
                          : l10n.flowGetSummary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      uploading: () => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: tokens.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.transcribingAndAnalyzing,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      failure: (error) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text(
          _errorText(l10n, error),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}
