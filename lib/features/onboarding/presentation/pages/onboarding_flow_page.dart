import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_hero_backdrop.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/onboarding/data/onboarding_storage.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_demo_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_intro_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_meeting_kinds_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_notes_habit_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

enum _Step { intro, kinds, habit, demo, login }

/// Everything a signed-out user sees: the onboarding steps, then sign-in.
/// A user who already reached sign-in once lands straight on it.
///
/// [loginPage] is rebuilt by the auth gate on every auth state change; it
/// stays at one position in this tree so typed credentials survive.
class OnboardingFlowPage extends StatefulWidget {
  const OnboardingFlowPage({
    super.key,
    required this.storage,
    required this.loginPage,
  });

  final OnboardingStorage storage;
  final Widget loginPage;

  @override
  State<OnboardingFlowPage> createState() => _OnboardingFlowPageState();
}

class _OnboardingFlowPageState extends State<OnboardingFlowPage> {
  static const double _maxContentWidth = 480;

  late final bool _loginOnly = widget.storage.seen;
  late _Step _step = _loginOnly ? _Step.login : _Step.intro;
  _Step _loginBack = _Step.intro;
  Set<OnboardingMeetingKind> _kinds = const {};
  NotesHabit? _habit;

  bool get _canGoBack =>
      _step != _Step.intro && !(_step == _Step.login && _loginOnly);

  void _go(_Step step) => setState(() => _step = step);

  void _back() => _go(switch (_step) {
    _Step.intro || _Step.kinds => _Step.intro,
    _Step.habit => _Step.kinds,
    _Step.demo => _Step.habit,
    _Step.login => _loginBack,
  });

  void _toLogin({required bool fromDemo}) {
    unawaited(widget.storage.finish(offerFirstRecording: fromDemo));
    _loginBack = fromDemo ? _Step.demo : _Step.intro;
    _go(_Step.login);
  }

  Future<void> _onHabit(NotesHabit habit) async {
    setState(() => _habit = habit);
    // Let the tile's check animate before the page changes.
    if (!MediaQuery.disableAnimationsOf(context)) {
      await Future<void>.delayed(AppMotion.fast);
    }
    if (mounted && _step == _Step.habit) _go(_Step.demo);
  }

  /// First picked kind in question order; work meeting when none.
  MeetingType get _demoType {
    for (final kind in OnboardingMeetingKind.values) {
      if (_kinds.contains(kind)) return kind.meetingType;
    }
    return MeetingType.workMeeting;
  }

  Widget _page() => switch (_step) {
    _Step.intro => OnboardingIntroPage(
      onStart: () => _go(_Step.kinds),
      onSignIn: () => _toLogin(fromDemo: false),
    ),
    _Step.kinds => OnboardingMeetingKindsPage(
      selected: _kinds,
      onChanged: (kinds) => setState(() => _kinds = kinds),
      onNext: () => _go(_Step.habit),
    ),
    _Step.habit => OnboardingNotesHabitPage(
      selected: _habit,
      onSelected: _onHabit,
    ),
    _Step.demo => OnboardingDemoPage(
      type: _demoType,
      habit: _habit,
      onNext: () => _toLogin(fromDemo: true),
    ),
    _Step.login => throw StateError('login is not a framed step'),
  };

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : AppMotion.normal,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        child: KeyedSubtree(
          key: ValueKey(_step),
          child: _step == _Step.login ? _login(context) : _framed(context),
        ),
      ),
    );
  }

  Widget _login(BuildContext context) {
    return Stack(
      children: [
        widget.loginPage,
        if (_canGoBack)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: _BackButton(onPressed: _back),
            ),
          ),
      ],
    );
  }

  Widget _framed(BuildContext context) {
    final t = context.appTokens;
    final quizIndex = _step.index - 1; // kinds, habit, demo → 0..2

    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_step == _Step.intro)
                  const SizedBox(height: AppSpacing.lg)
                else
                  _TopBar(onBack: _back, index: quizIndex, count: 3),
                Expanded(child: _page()),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: t.surface,
      body: _step == _Step.intro ? AppHeroBackdrop(child: content) : content,
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back_rounded),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
  }
}

/// Back arrow and step dots. The row spans the content padding so the arrow
/// sits on the same edge as the page text.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onBack,
    required this.index,
    required this.count,
  });

  final VoidCallback onBack;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final l10n = AppLocalizations.of(context)!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: AppTapTarget.minSize,
      child: Row(
        children: [
          Transform.translate(
            // Optical alignment: the icon, not the 48px hit area, lines up
            // with the text below.
            offset: const Offset(-12, 0),
            child: _BackButton(onPressed: onBack),
          ),
          Expanded(
            child: Semantics(
              label: l10n.onbProgress(index + 1, count),
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < count; i++)
                    AnimatedContainer(
                      duration: reduceMotion ? Duration.zero : AppMotion.normal,
                      curve: AppMotion.standard,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs / 2,
                      ),
                      width: i == index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i <= index ? t.primary : t.outlineVariant,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusFull,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppTapTarget.minSize - 12),
        ],
      ),
    );
  }
}
