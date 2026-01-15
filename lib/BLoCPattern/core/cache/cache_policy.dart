/// 📋 Cache Policy - Quy định thời gian sống của cache
///
/// ✅ SWR Pattern: TTL vô tận vì luôn fetch API background để so sánh
/// Cache chỉ dùng để hiển thị nhanh, không cần expire
enum CachePolicy {
  // Product & Category
  products(Duration(days: 365)), // Vô tận (SWR sẽ tự update)
  categories(Duration(days: 365)),
  suppliers(Duration(days: 365)),

  // User & Cart
  cart(Duration(days: 365)),
  userProfile(Duration(days: 365)),
  addresses(Duration(days: 365)),

  // Orders - SWR pattern sẽ tự update khi có thay đổi
  orders(Duration(days: 365)),
  orderDetails(Duration(days: 365)),

  // Reviews & Ratings
  reviews(Duration(days: 365)),

  // Notifications
  notifications(Duration(days: 365)),

  // Marketing & Promotion
  banners(Duration(days: 365)),
  vouchers(Duration(days: 365)),
  promotions(Duration(days: 365)),

  // Communication
  conversations(Duration(days: 365)),
  messages(Duration(days: 365)),

  // Static data
  regions(Duration(days: 365)),
  footer(Duration(days: 365)),
  certifications(Duration(days: 365)),

  // Session & Auth
  session(Duration(days: 365)),
  tokens(Duration(days: 365));

  final Duration duration;
  const CachePolicy(this.duration);

  /// Get expiry time từ bây giờ
  DateTime get expiryTime => DateTime.now().add(duration);

  /// Check if duration is expired
  bool isExpired(DateTime cachedAt) {
    return DateTime.now().difference(cachedAt) > duration;
  }
}
