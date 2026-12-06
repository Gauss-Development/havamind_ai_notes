import 'package:shared_preferences/shared_preferences.dart';

/// Device-local consent to send recordings to OpenAI (App Store 5.1.2(i)).
/// Asked once before the first recording; never synced to the server.
class AiConsentStorage {
  AiConsentStorage(this._prefs, {this.privacyPolicyUrl = ''});

  final SharedPreferences _prefs;

  /// Shown as a link on the consent sheet; empty (dev) hides the link.
  final String privacyPolicyUrl;

  static const _key = 'recording.aiConsent';

  bool get granted => _prefs.getBool(_key) ?? false;

  Future<void> grant() => _prefs.setBool(_key, true);
}
