// lib/features/9_Navbar/services/navbar_state_service.dart
import 'package:flutter/material.dart';

/// Service quản lý state chung cho Navbar
/// Sử dụng ChangeNotifier để notify listeners khi có thay đổi
class NavbarStateService extends ChangeNotifier {
  static final NavbarStateService _instance = NavbarStateService._internal();
  factory NavbarStateService() => _instance;
  NavbarStateService._internal();

  // State cho search overlay
  bool _isSearchOverlayVisible = false;
  bool get isSearchOverlayVisible => _isSearchOverlayVisible;

  // Vị trí hiển thị overlay: true = sticky, false = main navbar
  bool _isOverlayAtSticky = false;
  bool get isOverlayAtSticky => _isOverlayAtSticky;

  // TextEditingController dùng chung cho tất cả search bars
  final TextEditingController searchController = TextEditingController();

  /// Show search overlay ở main navbar (mobile)
  void showSearchOverlay({bool atSticky = false}) {
    _isSearchOverlayVisible = true;
    _isOverlayAtSticky = atSticky;
    notifyListeners();
  }

  /// Hide search overlay
  void hideSearchOverlay() {
    _isSearchOverlayVisible = false;
    notifyListeners();
  }

  /// Clear search text
  void clearSearch() {
    searchController.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
