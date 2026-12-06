import 'package:flutter/material.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';
import 'package:sample/features/audio_notes/presentation/widgets/ai_consent_sheet.dart';

/// Opens the recording screen with the default template, after the one-time
/// AI consent sheet (see [ensureAiConsent]).
///
/// [hint] and [autoStart] are passed to [RecordingPage].
///
/// Returns the saved audio note on success, `false` when cancelled, or
/// `null` when the user didn't give consent.
Future<Object?> openRecordingFlow(
  BuildContext context, {
  String? templateId,
  String? hint,
  bool autoStart = false,
}) async {
  if (!await ensureAiConsent(context) || !context.mounted) return null;
  return Navigator.of(context).push<Object>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => RecordingPage(
        initialTemplateId: templateId,
        hint: hint,
        autoStart: autoStart,
      ),
    ),
  );
}
