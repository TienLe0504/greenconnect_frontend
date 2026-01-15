import 'package:flutter/foundation.dart';

/// Signal broadcaster để thông báo reset scroll cho các tab
class ScrollSignal with ChangeNotifier {
  int _lastResetTime = 0;

  /// Emit signal để reset scroll khi tab thay đổi
  void resetScrollForTab(int tabIndex) {
    _lastResetTime = DateTime.now().millisecondsSinceEpoch;
    notifyListeners();
  }

  /// Getter để kiểm tra xem có reset được phát hay không
  int get lastResetTime => _lastResetTime;
}

/// Instance duy nhất để broadcast signal
final scrollSignal = ScrollSignal();
