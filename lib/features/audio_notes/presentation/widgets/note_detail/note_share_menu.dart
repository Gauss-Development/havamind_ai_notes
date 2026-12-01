import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// An optional extra share action shown on top of copy / share.
typedef NoteShareExtra = ({String label, IconData icon, VoidCallback onTap});

/// AppBar share menu: copy the note as text, or hand it to the share sheet.
/// [text] is built lazily, only when an item is picked.
class NoteShareMenu extends StatelessWidget {
  const NoteShareMenu({super.key, required this.text, this.extra});

  final String Function() text;
  final NoteShareExtra? extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    PopupMenuItem<String> item(String value, IconData icon, String label) =>
        PopupMenuItem(
          value: value,
          child: ListTile(
            leading: Icon(icon),
            title: Text(label),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        );

    return PopupMenuButton<String>(
      icon: const Icon(Icons.ios_share_rounded),
      tooltip: l10n.share,
      onSelected: (value) async {
        switch (value) {
          case 'extra':
            extra?.onTap();
          case 'copy':
            await Clipboard.setData(ClipboardData(text: text()));
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.copiedToClipboard)));
            }
          case 'share':
            await SharePlus.instance.share(ShareParams(text: text()));
        }
      },
      itemBuilder: (_) => [
        if (extra case final e?) item('extra', e.icon, e.label),
        item('copy', Icons.copy_rounded, l10n.copyToClipboard),
        item('share', Icons.share_rounded, l10n.share),
      ],
    );
  }
}
