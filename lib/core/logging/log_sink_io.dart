import 'dart:io';

/// IO implementation of a simple append-only log sink.
class LogSink {
  final File _file;
  IOSink? _sink;

  LogSink(String path) : _file = File(path) {
    try {
      final parent = _file.parent;
      if (!parent.existsSync()) parent.createSync(recursive: true);
    } catch (_) {}
  }

  Future<void> write(String line) async {
    try {
      _sink ??= _file.openWrite(mode: FileMode.append);
      _sink!.writeln(line);
      await _sink!.flush();
    } catch (_) {
      // swallow write errors in logger
    }
  }

  Future<void> close() async {
    try {
      await _sink?.flush();
      await _sink?.close();
    } catch (_) {}
  }
}
