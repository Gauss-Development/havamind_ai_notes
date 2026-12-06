import 'package:flutter/material.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an http(s) [url] in the browser. A malformed link or a failed
/// launch shows a snackbar instead.
Future<void> openExternalUrl(BuildContext context, String url) async {
  final l10n = AppLocalizations.of(context)!;
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.profileInvalidLink)));
    return;
  }
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!context.mounted) return;
  if (!ok) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.profileCouldNotOpenLink)));
  }
}
