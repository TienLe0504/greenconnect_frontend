import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

/// 🌐 Connectivity Service
///
/// Service kiểm tra trạng thái kết nối mạng
/// Compatible with connectivity_plus ^5.0.0 and ^6.0.0
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _subscription;

  // Stream controller for connection status
  final _connectionStatusController = StreamController<bool>.broadcast();

  bool _isConnected = true;

  ConnectivityService._internal();

  /// Get current connection status
  bool get isConnected => _isConnected;

  /// Stream of connection status changes
  Stream<bool> get connectionStream => _connectionStatusController.stream;

  /// Initialize connectivity monitoring
  Future<void> init() async {
    // Check initial status
    final result = await _connectivity.checkConnectivity();
    _isConnected = _hasConnection(result);

    print(
      '🌐 Initial connectivity: ${_isConnected ? "Connected" : "Disconnected"}',
    );

    // Listen to connectivity changes
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      final wasConnected = _isConnected;
      _isConnected = _hasConnection(result);

      if (wasConnected != _isConnected) {
        print(
          '🌐 Connectivity changed: ${_isConnected ? "Connected" : "Disconnected"}',
        );
        _connectionStatusController.add(_isConnected);
      }
    });
  }

  /// Check if there's a connection
  bool _hasConnection(ConnectivityResult result) {
    return result != ConnectivityResult.none;
  }

  /// Check current connectivity
  Future<bool> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _isConnected = _hasConnection(result);
    return _isConnected;
  }

  /// Get connection type
  Future<ConnectivityResult> getConnectionType() async {
    final result = await _connectivity.checkConnectivity();
    return result;
  }

  /// Dispose resources
  void dispose() {
    _subscription?.cancel();
    _connectionStatusController.close();
  }
}
