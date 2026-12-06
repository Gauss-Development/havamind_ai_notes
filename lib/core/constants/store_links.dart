import 'package:flutter/foundation.dart';

/// Apple ID из App Store Connect; пусто — подпись на iOS без ссылки.
const String _appleAppId = '';

const String kPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=com.havamind.app';

/// Store page for the sender's [platform]; null when it has none (yet).
String? storeUrlFor(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android => kPlayStoreUrl,
  TargetPlatform.iOS when _appleAppId.isNotEmpty =>
    'https://apps.apple.com/app/id$_appleAppId',
  _ => null,
};
