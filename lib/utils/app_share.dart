import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Share helpers via platform channel (Android Intent).
///
/// Avoids share_plus (Kotlin incremental issues when pub-cache and project
/// live on different Windows drives).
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

  /// Shares a PNG image. Returns `true` when the native sheet opened.
  static Future<bool> shareImagePng(Uint8List bytes) async {
    try {
      await _channel.invokeMethod<void>('shareImage', {'bytes': bytes});
      return true;
    } on MissingPluginException {
      debugPrint('Image share unavailable on this platform.');
      return false;
    }
  }
}
