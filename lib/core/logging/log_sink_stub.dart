/// Stub log sink for platforms without file IO (web). Keeps logs in memory.
class LogSink {
  final List<String> _lines = [];

  LogSink(String path);

  Future<void> write(String line) async {
    _lines.add(line);
  }

  Future<void> close() async {}

  List<String> dump() => List.unmodifiable(_lines);
}
