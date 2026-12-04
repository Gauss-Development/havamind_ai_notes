import 'dart:io';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Thrown by [AudioRecordingService.startRecording] when another take still
/// holds the microphone. The UI shows its own localized text for it.
class MicrophoneBusyException implements Exception {
  const MicrophoneBusyException();

  @override
  String toString() =>
      'Microphone is already in use by another recording. '
      'Finish or cancel that recording before starting a new one.';
}

/// Wraps [AudioRecorder] for recording sessions (no domain logic).
class AudioRecordingService {
  AudioRecordingService() : _recorder = AudioRecorder();

  final AudioRecorder _recorder;

  Future<bool> hasPermission({bool request = true}) {
    return _recorder.hasPermission(request: request);
  }

  /// Where takes live: persistent app documents, so files survive app
  /// restarts and OS cache purges.
  static Future<Directory> recordingsDirectory() async => Directory(
    '${(await getApplicationDocumentsDirectory()).path}/recordings',
  );

  /// Creates a recording file path inside [recordingsDirectory].
  Future<String> createRecordingPath() async {
    final recordingsDir = await recordingsDirectory();
    if (!await recordingsDir.exists()) {
      await recordingsDir.create(recursive: true);
    }
    final name = '${_uuid.v4()}.m4a';
    return '${recordingsDir.path}/$name';
  }

  Future<void> startRecording(String path) async {
    // Singleton-recorder guard: if another consumer (e.g. RecordingPage
    // and a parallel RefinementRecordingPage from a double-tap) is still
    // recording, the second `start` would either throw deep inside the
    // platform plugin or silently overwrite the active file. Fail fast
    // here with a typed error the UI can localize.
    if (await _recorder.isRecording()) {
      throw const MicrophoneBusyException();
    }
    // No BuildContext here: resolve strings like MaterialApp does (system
    // locale, English when unsupported).
    final locale = PlatformDispatcher.instance.locale;
    final l10n = lookupAppLocalizations(
      AppLocalizations.delegate.isSupported(locale)
          ? locale
          : const Locale('en'),
    );
    await _recorder.start(
      // Speech-grade mono: ~14 MB/h keeps a 90-min meeting under the 25 MB
      // transcription limit (default 128 kbps stereo hits it at ~27 min).
      RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 32000,
        sampleRate: 16000,
        numChannels: 1,
        // A call pauses the take; the plugin resumes it when the call ends.
        // On iOS this resume works even when the pause event never fired
        // (the native pause() bails if AVAudioRecorder already stopped), so
        // the meeting keeps recording instead of silently ending at a call.
        // ponytail: on iOS that resume also fires after a call that came
        // while the user had paused, with no event, so audio is captured
        // while the UI says paused. Needs a plugin fix (resume only what
        // the interruption paused) if it matters.
        audioInterruption: AudioInterruptionMode.pauseResume,
        // Foreground service keeps the mic alive with the screen off or the
        // app in background (iOS relies on UIBackgroundModes audio).
        androidConfig: AndroidRecordConfig(
          service: AndroidService(
            title: l10n.recordNotificationTitle,
            content: l10n.recordNotificationContent,
          ),
        ),
      ),
      path: path,
    );
  }

  Future<void> stopRecording() async {
    await _recorder.stop();
  }

  /// Pauses the active recording. The session and the underlying file stay
  /// open so [resumeRecording] appends to the same take.
  Future<void> pauseRecording() async {
    await _recorder.pause();
  }

  /// Resumes a previously paused recording into the same file.
  Future<void> resumeRecording() async {
    await _recorder.resume();
  }

  Future<void> cancelRecording() async {
    await _recorder.cancel();
  }

  /// Native recorder states: pause/record/stop, including the ones the
  /// platform causes on its own (call interruption, recorder failure).
  Stream<RecordState> stateChanges() => _recorder.onStateChanged();

  /// Microphone level 0..1, sampled every [interval] while recording.
  /// Emits nothing while paused (the plugin stops polling), so a waveform
  /// built on it freezes on pause.
  Stream<double> amplitudeLevels({
    Duration interval = const Duration(milliseconds: 100),
  }) =>
      _recorder.onAmplitudeChanged(interval).map((a) => levelFromDb(a.current));

  /// Maps dBFS (−160 silence … 0 full scale) to 0..1. Speech sits around
  /// −40…−10 dB, so the bottom 50 dB cover the useful range.
  static double levelFromDb(double db) => ((db + 50) / 50).clamp(0.0, 1.0);

  Future<bool> isRecording() => _recorder.isRecording();

  Future<bool> isPaused() => _recorder.isPaused();

  Future<void> dispose() => _recorder.dispose();
}
