// lib/features/18_payment/utils/delivery_date_calculator.dart

/// Utility để tính ngày giao dự kiến dựa trên GHTK shipping API
class DeliveryDateCalculator {
  /// Tính ngày giao dự kiến dựa trên area, transport và distance
  ///
  /// **GHTK Area Mapping:**
  /// - `area1`: Nội thành / Cùng vùng → 1-2 ngày
  /// - `area2`: Liên tỉnh gần → 2-3 ngày
  /// - `area3`: Liên tỉnh xa → 3-5 ngày
  ///
  /// **Transport Types:**
  /// - `xfast`: 2-6 giờ (nội thành) → giao trong ngày
  /// - `road` (Standard): 1-5 ngày tùy area
  ///
  /// **Shop nội bộ (≤ 8km):**
  /// - Distance ≤ 8km → giao trong ngày (2-4 giờ)
  /// - Distance > 8km → không giao hoặc chuyển GHTK
  static DateTime? calculateEstimatedDeliveryDate({
    required DateTime pickDate,
    String? area,
    String? transport,
    double? distance,
  }) {
    // Case 1: Shop tự giao (≤ 8km)
    if (distance != null && distance <= 8.0) {
      // Giao trong ngày
      return pickDate;
    }

    // Case 2: XFAST service (giao nhanh trong ngày)
    if (transport?.toLowerCase() == 'xfast') {
      // Giao trong ngày (2-6 giờ)
      return pickDate;
    }

    // Case 3: Standard service - dựa vào area
    if (area != null) {
      switch (area.toLowerCase()) {
        case 'area1':
          // Nội thành: 1-2 ngày → lấy trung bình 1 ngày
          return pickDate.add(const Duration(days: 1));

        case 'area2':
          // Liên tỉnh gần: 2-3 ngày → lấy trung bình 2 ngày
          return pickDate.add(const Duration(days: 2));

        case 'area3':
          // Liên tỉnh xa: 3-5 ngày → lấy trung bình 4 ngày
          return pickDate.add(const Duration(days: 4));

        default:
          // Unknown area → ước tính 2 ngày
          return pickDate.add(const Duration(days: 2));
      }
    }

    // Case 4: Không có thông tin area/transport → ước tính 2 ngày
    return pickDate.add(const Duration(days: 2));
  }

  /// Format ngày giao dự kiến thành string hiển thị
  ///
  /// Format: "Thứ X, dd/MM/yyyy"
  /// Ví dụ: "Thứ 7, 17/11/2025"
  static String formatDeliveryDate(DateTime date) {
    final daysOfWeek = [
      'Chủ nhật',
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
    ];

    final dayOfWeek = date.weekday % 7;
    final dayName = daysOfWeek[dayOfWeek];
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$dayName, $day/$month/$year';
  }

  /// Get delivery time range text
  ///
  /// Returns: "1-2 ngày", "2-3 ngày", "3-5 ngày", "Giao trong ngày"
  static String getDeliveryTimeRange({
    String? area,
    String? transport,
    double? distance,
  }) {
    // Shop tự giao ≤ 8km
    if (distance != null && distance <= 8.0) {
      return 'Giao trong ngày (2-4 giờ)';
    }

    // XFAST
    if (transport?.toLowerCase() == 'xfast') {
      return 'Giao trong ngày (2-6 giờ)';
    }

    // Standard - based on area
    if (area != null) {
      switch (area.toLowerCase()) {
        case 'area1':
          return '1-2 ngày';
        case 'area2':
          return '2-3 ngày';
        case 'area3':
          return '3-5 ngày';
        default:
          return '2-3 ngày';
      }
    }

    return '2-3 ngày';
  }
}
