// Gallery section owned by dilshod: onboarding steps 1–3 in a 375×667 frame
// that stands in for the onboarding container.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/widgets/app_hero_backdrop.dart';
import 'package:sample/features/onboarding/domain/onboarding_answers.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_intro_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_meeting_kinds_page.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_notes_habit_page.dart';

List<Widget> onboardingQuizGallery(BuildContext context) => [
  const _Title('OnboardingIntroPage'),
  _Frame(
    hero: true,
    child: OnboardingIntroPage(onStart: () {}, onSignIn: () {}),
  ),
  const _Title('OnboardingMeetingKindsPage'),
  _Frame(
    child: _Live<Set<OnboardingMeetingKind>>(
      initial: const {},
      builder: (selected, set) => OnboardingMeetingKindsPage(
        selected: selected,
        onChanged: set,
        onNext: () {},
      ),
    ),
  ),
  const _Title('OnboardingNotesHabitPage'),
  _Frame(
    child: _Live<NotesHabit?>(
      initial: null,
      builder: (selected, set) =>
          OnboardingNotesHabitPage(selected: selected, onSelected: set),
    ),
  ),
];

/// Phone-sized stand-in for the container: page background, side padding.
class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.hero = false});

  final Widget child;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: child,
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 375),
        child: SizedBox(
          height: 667,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            child: ColoredBox(
              color: t.surface,
              child: hero ? AppHeroBackdrop(child: padded) : padded,
            ),
          ),
        ),
      ),
    );
  }
}

/// Holds one value so a quiz page can be clicked through.
class _Live<T> extends StatefulWidget {
  const _Live({required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
