/// Stub implementation for non-web platforms
/// This file is used when dart:html is not available

Future<void> saveAndLaunchFile(List<int> bytes, String fileName) async {
  throw UnsupportedError('Web download is not supported on this platform');
}
