/// Configurable app links (override at build time with --dart-define).
class AppLinks {
  /// Store / landing URL encoded in the share QR code.
  ///
  /// Example:
  /// `flutter run --dart-define=DOWNLOAD_URL=https://your.app/download`
  static const downloadUrl = String.fromEnvironment(
    'DOWNLOAD_URL',
    defaultValue: 'https://example.com/sudoku',
  );
}
