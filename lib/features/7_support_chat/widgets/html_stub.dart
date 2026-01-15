// Stub implementation for non-web platforms
// This file provides empty implementations of dart:html APIs
// so the code compiles on mobile/desktop

class Blob {
  Blob(List<dynamic> parts, String type);
}

class Url {
  static String createObjectUrlFromBlob(Blob blob) => '';
  static void revokeObjectUrl(String url) {}
}

class VideoElement {
  String src = '';
  String crossOrigin = '';
  bool muted = false;
  double currentTime = 0;
  int videoWidth = 0;
  int videoHeight = 0;

  Stream<dynamic> get onLoadedMetadata => Stream.empty();
  Stream<dynamic> get onSeeked => Stream.empty();
}

class CanvasElement {
  CanvasElement({int? width, int? height});

  CanvasRenderingContext2D get context2D => CanvasRenderingContext2D();
  String toDataUrl(String type) => '';
}

class CanvasRenderingContext2D {
  void drawImage(dynamic source, num x, num y) {}
}

class Window {
  String atob(String data) => '';
}

final window = Window();
