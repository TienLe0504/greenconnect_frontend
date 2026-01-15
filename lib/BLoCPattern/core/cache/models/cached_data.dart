import 'package:hive/hive.dart';

part 'cached_data.g.dart';

/// 📦 Cached Data Model - Wrapper cho dữ liệu cache
///
/// Lưu trữ:
/// - data: Dữ liệu thực tế (any type)
/// - cachedAt: Thời gian cache
/// - expiryDuration: Thời gian sống
@HiveType(typeId: 0)
class CachedData extends HiveObject {
  @HiveField(0)
  final dynamic data;

  @HiveField(1)
  final DateTime cachedAt;

  @HiveField(2)
  final Duration expiryDuration;

  CachedData({
    required this.data,
    required this.cachedAt,
    required this.expiryDuration,
  });

  /// Check if cache đã hết hạn
  bool isExpired() {
    final now = DateTime.now();
    final expiryTime = cachedAt.add(expiryDuration);
    return now.isAfter(expiryTime);
  }

  /// Get remaining time until expiry
  Duration get remainingTime {
    final expiryTime = cachedAt.add(expiryDuration);
    final now = DateTime.now();

    if (now.isAfter(expiryTime)) {
      return Duration.zero;
    }

    return expiryTime.difference(now);
  }

  /// Check if cache còn >= 50% thời gian
  bool get isStale {
    final halfDuration = Duration(
      milliseconds: expiryDuration.inMilliseconds ~/ 2,
    );
    final stalTime = cachedAt.add(halfDuration);
    return DateTime.now().isAfter(stalTime);
  }

  @override
  String toString() {
    return 'CachedData{cachedAt: $cachedAt, remaining: ${remainingTime.inMinutes}min, isExpired: ${isExpired()}}';
  }
}

// TODO: Generate adapter bằng command:
// flutter pub run build_runner build --delete-conflicting-outputs
//
// Hoặc:
// flutter pub run build_runner watch
