import 'package:flutter/material.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/presentation/utils/open_note_detail.dart';
import 'package:sample/features/audio_notes/presentation/utils/recording_flow.dart';
import 'package:sample/features/onboarding/data/onboarding_storage.dart';
import 'package:sample/features/onboarding/presentation/widgets/onboarding_first_recording_page.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Offers the trial recording once, right after a sign-in that followed the
/// onboarding demo: prep screen → recording → the meeting page, where the
/// user watches it process into a summary.
///
/// Must sit below the dashboard's bloc providers: the meeting page reads them.
class FirstRecordingLauncher extends StatefulWidget {
  const FirstRecordingLauncher({
    super.key,
    required this.storage,
    required this.child,
  });

  final OnboardingStorage storage;
  final Widget child;

  @override
  State<FirstRecordingLauncher> createState() => _FirstRecordingLauncherState();
}

class _FirstRecordingLauncherState extends State<FirstRecordingLauncher> {
  @override
  void initState() {
    super.initState();
    if (widget.storage.takeFirstRecordingOffer()) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  Future<void> _run() async {
    if (!mounted) return;
    final record = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => OnboardingFirstRecordingPage(
          onRecord: () => Navigator.of(ctx).pop(true),
          onLater: () => Navigator.of(ctx).pop(false),
        ),
      ),
    );
    if (record != true || !mounted) return;
    final note = await openRecordingFlow(
      context,
      hint: AppLocalizations.of(context)!.onbRecHint,
      autoStart: true,
    );
    if (note is! AudioNote || !mounted) return;
    await openNoteDetail(context, note.id);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
