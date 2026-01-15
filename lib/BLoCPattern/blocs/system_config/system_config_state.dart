// 🔄 System Configuration States

import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_model.dart';

/// Base state
abstract class SystemConfigState {}

/// Initial state
class SystemConfigInitial extends SystemConfigState {}

/// Loading state (lần đầu load, chưa có cache)
class SystemConfigLoading extends SystemConfigState {}

/// Loaded state (có data từ cache hoặc API)
class SystemConfigLoaded extends SystemConfigState {
  final SystemConfigResponse config;
  final bool isFromCache;

  SystemConfigLoaded({required this.config, required this.isFromCache});
}

/// Error state
class SystemConfigError extends SystemConfigState {
  final String message;

  SystemConfigError(this.message);
}

/// Update loading state
class SystemConfigUpdateLoading extends SystemConfigState {}

/// Update success state
class SystemConfigUpdateSuccess extends SystemConfigState {
  final SystemConfigResponse config;

  SystemConfigUpdateSuccess(this.config);
}

/// Update error state
class SystemConfigUpdateError extends SystemConfigState {
  final String message;

  SystemConfigUpdateError(this.message);
}
