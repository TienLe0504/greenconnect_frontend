/// 📝 Status Mapper - Chuyển đổi trạng thái từ tiếng Anh sang tiếng Việt
///
/// Sử dụng để hiển thị trạng thái người dùng trên UI bằng tiếng Việt

class StatusMapper {
  /// Map từ tiếng Anh sang tiếng Việt
  static const Map<String, String> _statusMap = {
    'ACTIVE': 'Hoạt động',
    'INACTIVE': 'Không hoạt động',
    // 'BANNED': 'Bị cấm',
    'PENDING_ACTIVATION': 'Chờ kích hoạt',
  };

  /// Map từ tiếng Việt sang tiếng Anh
  static const Map<String, String> _reverseStatusMap = {
    'Hoạt động': 'ACTIVE',
    'Không hoạt động': 'INACTIVE',
    // 'Bị cấm': 'BANNED',
    'Chờ kích hoạt': 'PENDING_ACTIVATION',
  };

  /// Chuyển đổi từ tiếng Anh sang tiếng Việt
  static String toVietnamese(String englishStatus) {
    return _statusMap[englishStatus] ?? englishStatus;
  }

  /// Chuyển đổi từ tiếng Việt sang tiếng Anh
  static String toEnglish(String vietnameseStatus) {
    return _reverseStatusMap[vietnameseStatus] ?? vietnameseStatus;
  }

  /// Lấy tất cả trạng thái bằng tiếng Việt
  static List<String> getAllVietnamese() {
    return _statusMap.values.toList();
  }

  /// Lấy tất cả trạng thái bằng tiếng Anh
  static List<String> getAllEnglish() {
    return _statusMap.keys.toList();
  }
}
