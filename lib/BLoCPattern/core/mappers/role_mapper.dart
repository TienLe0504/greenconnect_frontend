/// 📝 Role Mapper - Chuyển đổi vai trò từ tiếng Anh sang tiếng Việt
///
/// Sử dụng để hiển thị vai trò người dùng trên UI bằng tiếng Việt

class RoleMapper {
  /// Map từ tiếng Anh sang tiếng Việt
  static const Map<String, String> _roleMap = {
    'CUSTOMER': 'Khách hàng',
    'ADMIN': 'Quản trị viên',
    'ORDER_MANAGER': 'Quản lý đơn hàng',
    'PRODUCT_MANAGER': 'Quản lý sản phẩm',
    'MARKETING_MANAGER': 'Quản lý Marketing',
    'CUSTOMER_SUPPORT': 'Hỗ trợ khách hàng',
    'SHIPPER': 'Shipper',
  };

  /// Map từ tiếng Việt sang tiếng Anh
  static const Map<String, String> _reverseRoleMap = {
    'Khách hàng': 'CUSTOMER',
    'Quản trị viên': 'ADMIN',
    'Quản lý đơn hàng': 'ORDER_MANAGER',
    'Quản lý sản phẩm': 'PRODUCT_MANAGER',
    'Quản lý Marketing': 'MARKETING_MANAGER',
    'Hỗ trợ khách hàng': 'CUSTOMER_SUPPORT',
    'Shipper': 'SHIPPER',
  };

  /// Chuyển đổi từ tiếng Anh sang tiếng Việt
  static String toVietnamese(String englishRole) {
    return _roleMap[englishRole] ?? englishRole;
  }

  /// Chuyển đổi từ tiếng Việt sang tiếng Anh
  static String toEnglish(String vietnameseRole) {
    return _reverseRoleMap[vietnameseRole] ?? vietnameseRole;
  }

  /// Chuyển đổi danh sách từ tiếng Anh sang tiếng Việt
  static List<String> listToVietnamese(List<String> englishRoles) {
    return englishRoles.map((role) => toVietnamese(role)).toList();
  }

  /// Chuyển đổi danh sách từ tiếng Việt sang tiếng Anh
  static List<String> listToEnglish(List<String> vietnameseRoles) {
    return vietnameseRoles.map((role) => toEnglish(role)).toList();
  }

  /// Lấy tất cả vai trò bằng tiếng Việt (không bao gồm CUSTOMER)
  static List<String> getAllStaffVietnamese() {
    return _roleMap.entries
        .where((entry) => entry.key != 'CUSTOMER')
        .map((entry) => entry.value)
        .toList();
  }

  /// Lấy tất cả vai trò bằng tiếng Anh (không bao gồm CUSTOMER)
  static List<String> getAllStaffEnglish() {
    return _roleMap.keys.where((role) => role != 'CUSTOMER').toList();
  }
}
