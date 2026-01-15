import 'package:flutter/material.dart';

/// 📜 Sidebar Scroll Service - Singleton Pattern
///
/// Quản lý ScrollController của Admin Sidebar ở cấp cao nhất
/// Đảm bảo vị trí scroll được giữ nguyên khi chuyển đổi giữa các màn hình
///
/// ✅ Singleton: Chỉ tạo 1 instance duy nhất trong suốt lifecycle của app
/// ✅ Persistent: Lưu offset value (double) thay vì dựa vào controller
/// ✅ Auto-restore: Tự động khôi phục vị trí sau khi widget rebuild
/// ✅ Thread-safe: Sử dụng factory constructor để đảm bảo an toàn
class SidebarScrollService {
  // ============================================
  // 🔒 SINGLETON PATTERN
  // ============================================

  static final SidebarScrollService _instance =
      SidebarScrollService._internal();

  factory SidebarScrollService() => _instance;

  SidebarScrollService._internal() {
    print('📜 [SidebarScrollService] Initialized singleton instance');
  }

  // ============================================
  // 📜 SCROLL CONTROLLER & POSITION
  // ============================================

  /// ScrollController duy nhất cho sidebar
  /// Controller này sẽ bị detach/reattach khi widget rebuild
  final ScrollController _scrollController = ScrollController();

  /// ✅ QUAN TRỌNG: Lưu offset value (kiểu double) thay vì dựa vào controller
  /// Biến này KHÔNG bị ảnh hưởng khi widget rebuild
  double _savedScrollOffset = 0.0;

  /// Getter để truy cập ScrollController
  ScrollController get scrollController => _scrollController;

  /// Getter để lấy offset đã lưu
  double get savedScrollOffset => _savedScrollOffset;

  // ============================================
  // 📍 SCROLL POSITION MANAGEMENT
  // ============================================

  /// Lưu vị trí scroll hiện tại vào biến _savedScrollOffset
  /// Gọi method này TRƯỚC KHI chuyển màn hình
  void saveCurrentScrollPosition() {
    if (_scrollController.hasClients) {
      _savedScrollOffset = _scrollController.offset;
      print(
        '📜 [SidebarScrollService] Saved scroll position: $_savedScrollOffset',
      );
    } else {
      print(
        '⚠️ [SidebarScrollService] Controller has no clients, cannot save position',
      );
    }
  }

  /// Lưu offset trực tiếp (dùng khi AdminSidebar tự quản lý controller)
  void saveScrollOffset(double offset) {
    _savedScrollOffset = offset;
    print('📜 [SidebarScrollService] Saved scroll offset: $_savedScrollOffset');
  }

  /// Restore vị trí scroll từ biến _savedScrollOffset
  /// Gọi method này SAU KHI widget build xong (trong WidgetsBinding.addPostFrameCallback)
  void restoreScrollPosition() {
    if (_scrollController.hasClients && _savedScrollOffset > 0) {
      // Sử dụng WidgetsBinding để đảm bảo layout đã hoàn thành
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_savedScrollOffset);
          print(
            '📜 [SidebarScrollService] Restored scroll position: $_savedScrollOffset',
          );
        }
      });
    }
  }

  /// Restore vị trí scroll ngay lập tức (không chờ PostFrameCallback)
  /// Dùng khi chắc chắn layout đã sẵn sàng
  void restoreScrollPositionImmediate() {
    if (_scrollController.hasClients && _savedScrollOffset > 0) {
      _scrollController.jumpTo(_savedScrollOffset);
      print(
        '📜 [SidebarScrollService] Restored scroll position immediately: $_savedScrollOffset',
      );
    }
  }

  /// Reset về đầu trang và xóa saved offset
  void resetScroll() {
    _savedScrollOffset = 0.0;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
      print('📜 [SidebarScrollService] Reset scroll to top');
    }
  }

  /// Lấy vị trí scroll hiện tại từ controller (không lưu vào biến)
  double getCurrentScrollPosition() {
    if (_scrollController.hasClients) {
      return _scrollController.offset;
    }
    return _savedScrollOffset; // Fallback về saved offset nếu controller chưa có clients
  }

  // ============================================
  // 🗑️ CLEANUP (Gọi khi app dispose - thường không cần thiết)
  // ============================================

  /// Dispose ScrollController
  /// ⚠️ CHÚ Ý: Chỉ gọi khi app thực sự đóng, không gọi khi chuyển màn hình
  void dispose() {
    _scrollController.dispose();
    print('📜 [SidebarScrollService] Disposed ScrollController');
  }
}
