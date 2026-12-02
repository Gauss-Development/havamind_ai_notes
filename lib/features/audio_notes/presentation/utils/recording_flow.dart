import 'package:flutter/material.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';

/// Opens the recording screen straight away with the default template.
///
/// [hint] and [autoStart] are passed to [RecordingPage].
///
/// Returns the saved audio note on success or `false` when cancelled.
Future<Object?> openRecordingFlow(
  BuildContext context, {
  String? templateId,
  String? hint,
  bool autoStart = false,
}) {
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
