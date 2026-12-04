import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the share sheet for [text], anchored to [anchor]'s widget.
///
/// iPad shows the sheet as a popover and needs its origin: share_plus throws
/// there when the rect is missing or empty, so pass the button's own context.
Future<void> shareText(BuildContext anchor, String text) {
  final box = anchor.findRenderObject() as RenderBox?;
  final origin = box != null && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  return SharePlus.instance.share(
    ShareParams(text: text, sharePositionOrigin: origin),
  );
}
