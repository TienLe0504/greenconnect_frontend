/// Stub implementation for non-web platforms
/// This file is used when dart:html is not available

void downloadFileWeb(List<int> bytes, String fileName) {
  throw UnsupportedError('Web download is not supported on this platform');
}
