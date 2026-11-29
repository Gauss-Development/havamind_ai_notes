import 'package:flutter/material.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';

/// Opens the recording screen straight away with the default template.
///
/// Returns the saved audio note on success or `false` when cancelled.
Future<Object?> openRecordingFlow(BuildContext context, {String? templateId}) {
  return Navigator.of(context).push<Object>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => RecordingPage(initialTemplateId: templateId),
    ),
  );
}
