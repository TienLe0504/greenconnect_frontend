// lib/features/10_Banner/widgets/carousel/banner_carousel_provider.dart

import 'package:flutter/material.dart';

/// Provider quản lý trạng thái chung cho carousel banner
/// Đảm bảo đồng bộ index giữa các màn hình
/// Sử dụng Singleton pattern để đảm bảo chỉ có một instance duy nhất
class BannerCarouselProvider extends ChangeNotifier {
  // Singleton instance
  static BannerCarouselProvider? _instance;

  final int totalBanners;

  int _currentIndex = 0;
  bool _isDragging = false;
  bool _isDisposed = false;

  /// Private constructor
  BannerCarouselProvider._internal({required this.totalBanners});

  /// Factory constructor để lấy hoặc tạo singleton instance
  factory BannerCarouselProvider({required int totalBanners}) {
    // Nếu chưa có instance hoặc instance đã bị dispose hoặc totalBanners thay đổi, tạo mới
    if (_instance == null ||
        _instance!._isDisposed ||
        _instance!.totalBanners != totalBanners) {
      _instance = BannerCarouselProvider._internal(totalBanners: totalBanners);
    }
    return _instance!;
  }

  /// Lấy instance hiện tại (nếu có)
  static BannerCarouselProvider? get instance => _instance;

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Index hiện tại của banner
  int get currentIndex => _currentIndex;

  /// Kiểm tra nếu đang trong trạng thái kéo thả (drag)
  bool get isDragging => _isDragging;

  /// Cập nhật trạng thái kéo thả
  set isDragging(bool value) {
    _isDragging = value;
    // Không gọi notifyListeners() để tránh làm gián đoạn hoạt động kéo
  }

  /// Chuyển đến banner tiếp theo (chỉ 1 item)
  void nextBanner() {
    _currentIndex = (_currentIndex + 1) % totalBanners;
    notifyListeners();
  }

  /// Quay lại banner trước đó (chỉ 1 item)
  void previousBanner() {
    _currentIndex = (_currentIndex - 1 + totalBanners) % totalBanners;
    notifyListeners();
  }

  /// Chuyển đến một index cụ thể
  void goToIndex(int index) {
    if (index >= 0 && index < totalBanners) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  /// Reset về index 0 (sử dụng khi cần)
  void reset() {
    if (!_isDisposed) {
      _currentIndex = 0;
      _isDragging = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
