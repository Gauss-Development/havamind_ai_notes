import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_banner.dart';
import 'package:sample/features/audio_notes/presentation/bloc/recording_bloc.dart';
import 'package:sample/features/audio_notes/presentation/widgets/audio_note_duration_formatter.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_mic_action_button.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_waveform.dart';
import 'package:sample/features/subscription/presentation/widgets/paywall_sheet.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

class RecordingPage extends StatelessWidget {
  const RecordingPage({
    super.key,
    this.initialTemplateId,
    this.hint,
    this.autoStart = false,
  });

  final String? initialTemplateId;

  /// What to talk about, shown until the take is stopped.
  final String? hint;

  /// Starts recording on open; the bloc asks for the microphone (and
  /// notifications on Android 13+) first, so the system prompt shows up
  /// right after the screen that explained it.
  final bool autoStart;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = RecordingBloc(
          recordingService: getIt(),
          pendingRecordings: getIt(),
          processLocalAudioNote: getIt(),
          getCurrentUsage: getIt(),
          initialTemplateId: initialTemplateId,
        )..add(const RecordingEvent.opened());
        if (autoStart) bloc.add(const RecordingEvent.startPressed());
        return bloc;
      },
      child: _RecordingView(hint: hint),
    );
  }
}

/// From this many seconds before the cap the hint turns into a warning.
const int _warnSecondsLeft = 5 * 60;

/// Minutes left to warn about while recording, or null while more than
/// five minutes remain. Rounds up and never says "0 min".
@visibleForTesting
int? recordingWarningMinutes(int elapsedSeconds, int maxSeconds) {
  final left = maxSeconds - elapsedSeconds;
  if (left > _warnSecondsLeft) return null;
  return math.max(1, (left + 59) ~/ 60);
}

class _RecordingView extends StatelessWidget {
  const _RecordingView({this.hint});

  final String? hint;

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
        final bloc = context.read<RecordingBloc>();

        final elapsed = state.maybeWhen(
          recording: (seconds, _, _, _) => seconds,
          readyToSave: (_, duration, _, _) => duration,
          orElse: () => 0,
        );
        final isRecording = state.maybeWhen(
          recording: (_, _, _, _) => true,
          orElse: () => false,
        );
        final isPaused = state.maybeWhen(
          recording: (_, _, paused, _) => paused,
          orElse: () => false,
        );
        final isActivelyRecording = isRecording && !isPaused;
        // A take that exists only on this device: leaving would delete it.
        final hasUnsavedTake = state.maybeWhen(
          recording: (_, _, _, _) => true,
          readyToSave: (_, _, _, _) => true,
          orElse: () => false,
        );
        final maxSeconds = bloc.maxSeconds;
        final warnMinutes = isRecording
            ? recordingWarningMinutes(elapsed, maxSeconds)
            : null;
        // Nothing left to say once the take is stopped.
        final hintText = state.maybeWhen(
          idle: (_, _) => hint,
          recording: (_, _, _, _) => hint,
          orElse: () => null,
        );

        return PopScope(
          canPop: !hasUnsavedTake,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final leave = await _confirmDelete(
              context,
              title: l10n.recordLeaveTitle,
              body: l10n.recordLeaveBody,
              confirmLabel: l10n.recordLeaveConfirm,
            );
            if (leave && context.mounted) {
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
                                  if (hintText != null) ...[
                                    SizedBox(
                                      height: compact
                                          ? AppSpacing.sm
                                          : AppSpacing.lg,
                                    ),
                                    AppBanner(
                                      text: hintText,
                                      icon: Icons.tips_and_updates_outlined,
                                    ),
                                  ],
                                  SizedBox(
                                    height: compact
                                        ? AppSpacing.sm
                                        : AppSpacing.lg,
                                  ),
                                  Text(
                                    AudioNoteDurationFormatter.mmSs(elapsed),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.timer,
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
                                  RecordingWaveform(
                                    color: t.primary,
                                    levels: bloc.amplitudeLevels,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (state.maybeWhen(
                          idle: (_, _) => true,
                          recording: (_, _, _, _) => true,
                          orElse: () => false,
                        )) ...[
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: RecordingMicActionButton(
                              color: t.primary,
                              iconColor: t.onPrimaryButton,
                              icon: isActivelyRecording
                                  ? Icons.pause_rounded
                                  : Icons.mic_rounded,
                              semanticLabel: !isRecording
                                  ? l10n.record
                                  : isPaused
                                  ? l10n.resumeRecording
                                  : l10n.pauseRecording,
                              scale: micScale,
                              // Share of the allowed take already used.
                              progress: maxSeconds > 0
                                  ? elapsed / maxSeconds
                                  : 0,
                              progressColor: warnMinutes != null
                                  ? t.warning
                                  : t.primary,
                              onPressed: () {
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
                          duration: AppMotion.normal,
                          curve: AppMotion.enter,
                          alignment: Alignment.topCenter,
                          child: _RecordingFooterControls(
                            state: state,
                            tokens: t,
                            l10n: l10n,
                          ),
                        ),
                        Text(
                          warnMinutes != null
                              ? l10n.recordMinutesLeft(warnMinutes)
                              : _maxHint(l10n, maxSeconds),
                          textAlign: TextAlign.center,
                          style: warnMinutes != null
                              ? theme.textTheme.bodySmall?.copyWith(
                                  color: t.warning,
                                  fontWeight: FontWeight.w700,
                                )
                              : theme.textTheme.bodySmall?.copyWith(
                                  color: t.onSurfaceVariant.withValues(
                                    alpha: 0.6,
                                  ),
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

/// Asks before throwing away a take that exists only on this device.
Future<bool> _confirmDelete(
  BuildContext context, {
  String? title,
  required String body,
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final colorScheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(body),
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
          child: Text(confirmLabel),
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
    final bloc = context.read<RecordingBloc>();

    /// Cancel throws the take away: ask first.
    Future<void> confirmCancel() async {
      final confirmed = await _confirmDelete(
        context,
        body: l10n.recordDiscardConfirm,
        confirmLabel: l10n.recordDiscard,
      );
      if (confirmed) bloc.add(const RecordingEvent.cancelPressed());
    }

    return state.maybeWhen(
      recording: (_, _, _, interrupted) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (interrupted) ...[
            // Tapping resumes now; otherwise the plugin resumes by itself
            // once the call ends.
            Semantics(
              button: true,
              child: InkWell(
                onTap: () => bloc.add(const RecordingEvent.resumePressed()),
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                child: AppBanner(
                  text: l10n.recordInterruptedBanner,
                  tone: AppBannerTone.warning,
                  icon: Icons.phone_paused_rounded,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _ActionRow(
            secondaryLabel: l10n.cancel,
            onSecondary: confirmCancel,
            primaryLabel: l10n.finishRecording,
            primaryIcon: Icons.check_rounded,
            onPrimary: () => bloc.add(const RecordingEvent.stopPressed()),
          ),
        ],
      ),
      // After a failed upload the same buttons become "delete" (cancel
      // deletes the file, the label already says so) and "retry upload"
      // (save re-sends the same file).
      readyToSave: (path, duration, uploadFailed, stoppedEarly) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (uploadFailed) ...[
            AppBanner(
              text: l10n.recordErrorUploadFailed,
              tone: AppBannerTone.error,
            ),
            const SizedBox(height: AppSpacing.md),
          ] else if (stoppedEarly) ...[
            AppBanner(
              text: l10n.recordStoppedEarly((duration + 59) ~/ 60),
              tone: AppBannerTone.warning,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _ActionRow(
            secondaryLabel: uploadFailed ? l10n.recordDiscard : l10n.cancel,
            onSecondary: uploadFailed
                ? () => bloc.add(const RecordingEvent.cancelPressed())
                : confirmCancel,
            primaryLabel: uploadFailed
                ? l10n.recordRetryUpload
                : l10n.flowGetSummary,
            onPrimary: () => bloc.add(const RecordingEvent.savePressed()),
          ),
        ],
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
            color: theme.colorScheme.error,
          ),
        ),
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}

/// Secondary (outlined) + primary (filled) buttons, side by side.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.secondaryLabel,
    required this.onSecondary,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
  });

  final String secondaryLabel;
  final VoidCallback onSecondary;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final IconData? primaryIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onSecondary,
              child: Text(secondaryLabel),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: primaryIcon == null
                ? FilledButton(onPressed: onPrimary, child: Text(primaryLabel))
                : FilledButton.icon(
                    onPressed: onPrimary,
                    icon: Icon(primaryIcon, size: AppIconSize.md),
                    label: Text(primaryLabel),
                  ),
          ),
        ],
      ),
    );
  }
}
