import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Lightweight text share via platform channel (Android Intent).
///
/// Avoids the share_plus plugin, which breaks Kotlin incremental builds when
/// the pub-cache and project live on different Windows drives.
class AppShare {
  static const _channel = MethodChannel('com.sudoku.sudoku/share');

  /// Returns `true` when the native share sheet was opened.
  static Future<bool> shareText(String text) async {
    try {
      await _channel.invokeMethod<void>('shareText', {'text': text});
      return true;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      debugPrint('Share unavailable; copied text to clipboard.');
      return false;
    }
  }
}
