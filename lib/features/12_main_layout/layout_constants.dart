/// Hằng số khởi tạo cho MainLayout và InfoLayout
class LayoutConstants {
  // ✅ Giá trị mặc định địa chỉ
  static const String defaultAddress = '94538 Fremont';

  // ✅ Giá trị mặc định lịch sử tìm kiếm
  static const List<String> defaultSearchHistory = ['thịt bò', 'khô bò'];

  // ✅ Giá trị mặc định giỏ hàng (rỗng)
  static const List<Object> defaultCartItems = [];

  /// Khởi tạo DateTime mặc định (hôm nay)
  static DateTime getDefaultDate() => DateTime.now();

  /// Lấy lịch sử tìm kiếm mặc định (copy để tránh mutation)
  static List<String> getDefaultSearchHistory() =>
      List<String>.from(defaultSearchHistory);
}
