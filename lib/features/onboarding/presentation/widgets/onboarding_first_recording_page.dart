import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Onboarding step 6: explains the first recording before the system asks
/// for the microphone. Shown once over the Dashboard after sign-in.
///
/// [onRecord] should open the recording screen with `autoStart`, so the
/// permission prompt follows this explanation directly.
class OnboardingFirstRecordingPage extends StatelessWidget {
  const OnboardingFirstRecordingPage({
    super.key,
    required this.onRecord,
    required this.onLater,
  });

  final VoidCallback onRecord;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.appTokens;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: t.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xxl,
                      AppSpacing.xl,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.onbRecTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.onbRecBody,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: t.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: t.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusXl,
                            ),
                          ),
                          child: Column(
                            children: [
                              AppListRow(
                                icon: Icons.mic_rounded,
                                title: l10n.onbRecMic,
                              ),
                              AppListRow(
                                icon: Icons.screen_lock_portrait_rounded,
                                title: l10n.onbRecScreenOff,
                              ),
                              AppListRow(
                                icon: Icons.phone_paused_rounded,
                                title: l10n.onbRecCall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppGradientButton(
                        onPressed: onRecord,
                        label: l10n.onbRecRecord,
                        icon: Icons.mic_rounded,
                        expand: true,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: onLater,
                        child: Text(l10n.onbRecLater),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
