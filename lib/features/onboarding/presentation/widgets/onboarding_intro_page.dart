import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Onboarding step 1: the promise. Voice bars fold into a notes card, then
/// the title, "Get started" and a sign-in link for existing users.
class OnboardingIntroPage extends StatelessWidget {
  const OnboardingIntroPage({
    super.key,
    required this.onStart,
    required this.onSignIn,
  });

  final VoidCallback onStart;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.appTokens;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: AppSpacing.base),
                    const VoiceToNotesAnimation(),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      l10n.onbIntroTitle,
                      textAlign: TextAlign.center,
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.onbIntroSubtitle,
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(
                        color: t.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppGradientButton(
          onPressed: onStart,
          label: l10n.onbIntroStart,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: onSignIn,
          child: Text(l10n.onbIntroSignIn, textAlign: TextAlign.center),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

/// "Voice → notes": pulsing voice bars collapse to the center while a card
/// with Decisions / Tasks / Next steps grows in, rows one after another.
/// Plays once; with reduce-motion it lands on the final frame.
///
/// Decorative, so it is hidden from screen readers and its text scaling is
/// capped; the page title and subtitle carry the meaning.
class VoiceToNotesAnimation extends StatefulWidget {
  const VoiceToNotesAnimation({super.key});

  @override
  State<VoiceToNotesAnimation> createState() => _VoiceToNotesAnimationState();
}

class _VoiceToNotesAnimationState extends State<VoiceToNotesAnimation>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 2400);
  static const _barCount = 9;
  static const double _barWidth = 6;
  static const double _barMaxHeight = 72;
  static const double _cardMaxWidth = 300;

  // Timeline, as fractions of [_duration].
  static const _collapse = Interval(0.45, 0.75, curve: AppMotion.exit);
  static const _cardIn = Interval(0.5, 0.8, curve: AppMotion.enter);

  static Interval _rowIn(int i) =>
      Interval(0.7 + i * 0.08, 0.84 + i * 0.08, curve: AppMotion.enter);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.appTokens;
    final rows = [
      (
        Icons.check_circle_outline_rounded,
        t.success,
        l10n.onbIntroCardDecisions,
        0.9,
      ),
      (Icons.task_alt_rounded, t.primary, l10n.onbIntroCardTasks, 0.7),
      (
        Icons.arrow_forward_rounded,
        t.tertiary,
        l10n.onbIntroCardNextSteps,
        0.5,
      ),
    ];

    return ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final v = _controller.value;
            final collapse = _collapse.transform(v);
            final card = _cardIn.transform(v);
            return Stack(
              alignment: Alignment.center,
              children: [
                if (collapse < 1)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 1 - collapse,
                      child: _bars(t, v, collapse),
                    ),
                  ),
                Opacity(
                  opacity: card,
                  child: Transform.scale(
                    scale: 0.85 + 0.15 * card,
                    child: _card(context, t, v, rows),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Bars pulse on a sine wave and, as [collapse] goes to 1, slide into the
  /// center and flatten.
  Widget _bars(AppTokens t, double v, double collapse) {
    const step = _barWidth + AppSpacing.sm;
    const center = (_barCount - 1) / 2;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < _barCount; i++)
          Transform.translate(
            offset: Offset((center - i) * step * collapse, 0),
            child: SizedBox(
              width: _barWidth,
              height:
                  _barMaxHeight *
                  (0.3 + 0.7 * (math.sin(v * math.pi * 8 + i * 0.9) + 1) / 2) *
                  (1 - collapse),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: t.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    AppTokens t,
    double v,
    List<(IconData, Color, String, double)> rows,
  ) {
    final style = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(color: t.onSurface);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _cardMaxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          boxShadow: t.elevationMd,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                _cardRow(t, style, row, _rowIn(i).transform(v)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// One summary row: icon and label over a placeholder text line. [shown]
  /// fades and lifts it in.
  Widget _cardRow(
    AppTokens t,
    TextStyle? style,
    (IconData, Color, String, double) row,
    double shown,
  ) {
    final (icon, color, label, fill) = row;
    return Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: Offset(0, AppSpacing.sm * (1 - shown)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: AppIconSize.md, color: color),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: Text(label, style: style)),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            FractionallySizedBox(
              widthFactor: fill,
              child: Container(
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  color: t.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
