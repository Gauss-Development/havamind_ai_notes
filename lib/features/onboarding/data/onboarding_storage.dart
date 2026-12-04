import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Device-local onboarding flags. Answers to the quiz stay in memory: only
/// the demo screen in the same session reads them.
class OnboardingStorage {
  OnboardingStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _seenKey = 'onboarding.seen';
  static const _firstRecordingKey = 'onboarding.firstRecordingPending';

  /// The user has reached the sign-in step at least once on this device.
  bool get seen => _prefs.getBool(_seenKey) ?? false;

  /// Called when the flow hands over to sign-in. [offerFirstRecording] is
  /// true when the user went through the demo, false when they skipped to
  /// sign-in from the first screen.
  Future<void> finish({required bool offerFirstRecording}) async {
    await _prefs.setBool(_seenKey, true);
    await _prefs.setBool(_firstRecordingKey, offerFirstRecording);
  }

  /// True exactly once after a flow that ended with the demo; clears itself.
  bool takeFirstRecordingOffer() {
    final pending = _prefs.getBool(_firstRecordingKey) ?? false;
    if (pending) unawaited(_prefs.setBool(_firstRecordingKey, false));
    return pending;
  }
}
