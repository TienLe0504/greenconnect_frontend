/// 🔑 Cache Key Generator
///
/// Utility class để generate cache keys có cấu trúc
class CacheKey {
  // Prefix cho từng domain
  static const String _products = 'products';
  static const String _categories = 'categories';
  static const String _users = 'users';
  static const String _orders = 'orders';
  static const String _cart = 'cart';
  static const String _reviews = 'reviews';
  static const String _vouchers = 'vouchers';
  static const String _suppliers = 'suppliers';
  static const String _promotions = 'promotions';
  static const String _addresses = 'addresses';
  static const String _notifications = 'notifications';
  static const String _conversations = 'conversations';
  static const String _regions = 'regions';
  static const String _banners = 'banners';
  static const String _favorites = 'favorites';

  /// Generate key từ prefix và params
  ///
  /// Ví dụ:
  /// ```dart
  /// final key = CacheKey.generate('products', {
  ///   'page': 1,
  ///   'limit': 0,
  ///   'category': 'fruits',
  /// });
  /// // Result: products_page_1_limit_0_category_fruits
  /// ```
  static String generate(String prefix, [Map<String, dynamic>? params]) {
    if (params == null || params.isEmpty) {
      return prefix;
    }

    final sortedKeys = params.keys.toList()..sort();
    final parts = sortedKeys
        .where((key) => params[key] != null)
        .map((key) => '${key}_${params[key]}')
        .join('_');

    return '${prefix}_$parts';
  }

  /// Products
  static String products({
    int? page,
    int? limit,
    String? categoryId,
    String? searchQuery,
    String? supplierId,
    bool? isActive,
    bool? featured,
  }) {
    return generate(_products, {
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
      if (categoryId != null) 'category': categoryId,
      if (searchQuery != null) 'query': searchQuery,
      if (supplierId != null) 'supplier': supplierId,
      if (isActive != null) 'active': isActive,
      if (featured != null) 'featured': featured,
    });
  }

  static String productById(String id) => '${_products}_$id';
  static String featuredProducts() => '${_products}_featured';

  /// Products - Admin (includes all, active, inactive, featured)
  static String productsAll() => '${_products}_admin_all';

  static String productsAdmin({bool? isActive, bool? isFeatured}) {
    if (isFeatured == true) return '${_products}_admin_featured';
    final key = isActive == null ? 'all' : (isActive ? 'active' : 'inactive');
    return '${_products}_admin_$key';
  }

  static String productsAdminPaginated({
    required int page,
    required int size,
    bool? isActive,
    bool? isFeatured,
  }) {
    String statusKey;
    if (isFeatured == true) {
      statusKey = 'featured';
    } else {
      statusKey = isActive == null ? 'all' : (isActive ? 'active' : 'inactive');
    }
    return generate('${_products}_admin_${statusKey}_page', {
      'page': page,
      'size': size,
    });
  }

  /// Clear all product related cache
  static String productsPattern() => '$_products*';

  /// Categories - Public (active only)
  static String categories({bool? isActive}) {
    if (isActive == null) {
      return '${_categories}_all';
    }
    return isActive ? '${_categories}_active' : '${_categories}_inactive';
  }

  static String categoryById(String id) => '${_categories}_$id';

  /// Categories - Admin (includes all, active, inactive)
  static String categoriesAll() => '${_categories}_admin_all';

  static String categoriesAdmin({bool? isActive}) {
    final key = isActive == null ? 'all' : (isActive ? 'active' : 'inactive');
    return '${_categories}_admin_$key';
  }

  static String categoriesAdminPaginated({
    required int page,
    required int size,
    bool? isActive,
  }) {
    final statusKey = isActive == null
        ? 'all'
        : (isActive ? 'active' : 'inactive');
    return generate('${_categories}_admin_${statusKey}_page', {
      'page': page,
      'size': size,
    });
  }

  static String categoriesPublicPaginated({
    required int page,
    required int size,
  }) {
    return generate('${_categories}_active_page', {'page': page, 'size': size});
  }

  /// Clear all category related cache
  static String categoriesPattern() => '$_categories*';

  /// Users
  static String userProfile(String userId) => '${_users}_profile_$userId';
  static String userById(String userId) => '${_users}_$userId';
  static String currentUser() => '${_users}_current';

  /// Orders
  static String orders({required String userId, String? status, int? page}) {
    return generate(_orders, {
      'user': userId,
      if (status != null) 'status': status,
      if (page != null) 'page': page,
    });
  }

  static String orderById(String id) => '${_orders}_$id';

  /// Orders - Admin (paginated with filters)
  static String ordersAdminPaginated({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
  }) {
    return '${_orders}_admin_${dateFilter}_${statusFilter}_${page}_$size';
  }

  /// Orders - Admin Search (paginated with keyword)
  static String ordersAdminSearch({
    required String keyword,
    required String tab,
    required String dateFilter,
    required int page,
    required int size,
  }) {
    final normalizedKeyword = keyword.trim().toLowerCase().replaceAll(' ', '_');
    return '${_orders}_search_${normalizedKeyword}_${tab}_${dateFilter}_${page}_$size';
  }

  /// Clear all admin orders cache
  static String ordersAdminPattern() => '${_orders}_admin_*';

  /// Clear all search orders cache
  static String ordersSearchPattern() => '${_orders}_search_*';

  /// Orders - Customer (my orders with filters)
  static String ordersMyPaginated({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
  }) {
    return '${_orders}_my_${dateFilter}_${statusFilter}_${page}_$size';
  }

  /// Clear all customer orders cache
  static String ordersMyPattern() => '${_orders}_my_*';

  /// Orders - Customer Review Orders (CHUA_DANH_GIA, DA_DANH_GIA)
  static String ordersMyReview({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
  }) {
    return '${_orders}_my_review_${reviewStatus}_${dateFilter}_${page}_$size';
  }

  /// Clear all orders cache (admin + search + customer)
  static String ordersPattern() => '$_orders*';

  /// Cart
  static String cart(String userId) => '${_cart}_user_$userId';
  static String cartCount(String userId) => '${_cart}_count_$userId';

  /// Reviews
  static String reviews({required String productId, int? page}) {
    return generate(_reviews, {
      'product': productId,
      if (page != null) 'page': page,
    });
  }

  static String reviewById(String id) => '${_reviews}_$id';

  /// Vouchers
  static String vouchers({String? userId, bool? isActive}) {
    return generate(_vouchers, {
      if (userId != null) 'user': userId,
      if (isActive != null) 'active': isActive,
    });
  }

  static String voucherByCode(String code) => '${_vouchers}_code_$code';

  static String voucherById(String id) => '${_vouchers}_$id';

  /// Vouchers - Admin (includes all, active, inactive)
  static String vouchersAll() => '${_vouchers}_admin_all';

  static String vouchersAdmin({bool? isActive}) {
    return generate('${_vouchers}_admin', {
      if (isActive != null) 'active': isActive,
    });
  }

  static String vouchersAdminPaginated({
    required int page,
    required int size,
    bool? isActive,
  }) {
    final statusKey = isActive == null
        ? 'all'
        : (isActive ? 'active' : 'inactive');
    return generate('${_vouchers}_admin_${statusKey}_page', {
      'page': page,
      'size': size,
    });
  }

  /// Suppliers - Public (active only)
  static String suppliers({bool? isActive}) {
    return generate(_suppliers, {if (isActive != null) 'active': isActive});
  }

  static String supplierById(String id) => '${_suppliers}_$id';

  /// Suppliers - Admin (includes all, active, inactive)
  static String suppliersAll() => '${_suppliers}_admin_all';

  static String suppliersAdmin({bool? isActive}) {
    return generate('${_suppliers}_admin', {
      if (isActive != null) 'active': isActive,
    });
  }

  static String suppliersAdminPaginated({
    required int page,
    required int size,
    bool? isActive,
  }) {
    final statusKey = isActive == null
        ? 'all'
        : (isActive ? 'active' : 'inactive');
    return generate('${_suppliers}_admin_${statusKey}_page', {
      'page': page,
      'size': size,
    });
  }

  static String suppliersPublicPaginated({
    required int page,
    required int size,
  }) {
    return generate('${_suppliers}_active_page', {'page': page, 'size': size});
  }

  /// Clear all supplier related cache
  static String suppliersPattern() => '$_suppliers*';

  /// Promotions / Campaigns
  static String promotions({bool? isActive}) {
    return generate(_promotions, {if (isActive != null) 'active': isActive});
  }

  static String promotionById(String id) => '${_promotions}_$id';

  /// Campaigns - Admin (includes all, active, hidden, ongoing, expired)
  static String campaignsAll() => '${_promotions}_admin_all';

  static String campaignsAdmin({
    bool? isActive,
    bool? isValid,
    bool? isExpired,
  }) {
    if (isValid == true) return '${_promotions}_admin_valid';
    if (isExpired == true) return '${_promotions}_admin_expired';
    final key = isActive == null ? 'all' : (isActive ? 'active' : 'inactive');
    return '${_promotions}_admin_$key';
  }

  static String campaignsAdminPaginated({
    required int page,
    required int size,
    bool? isActive,
    bool? isValid,
    bool? isExpired,
  }) {
    String statusKey;
    if (isValid == true) {
      statusKey = 'valid';
    } else if (isExpired == true) {
      statusKey = 'expired';
    } else {
      statusKey = isActive == null ? 'all' : (isActive ? 'active' : 'inactive');
    }
    return generate('${_promotions}_admin_${statusKey}_page', {
      'page': page,
      'size': size,
    });
  }

  /// Clear all promotion/campaign related cache
  static String promotionsPattern() => '$_promotions*';

  /// Campaign Products - For add/edit campaign screen
  /// Each page per category has its own cache (UUID-based)
  static String campaignProducts({
    String? categoryId,
    required int page,
    required int size,
  }) {
    return generate(
      categoryId != null
          ? '${_promotions}_products_cat_$categoryId'
          : '${_promotions}_products_all',
      {'page': page, 'size': size},
    );
  }

  /// Clear all campaign products cache
  static String campaignProductsPattern() => '${_promotions}_products*';

  /// Addresses
  static String addresses(String userId) => '${_addresses}_user_$userId';
  static String addressById(String id) => '${_addresses}_$id';
  static String defaultAddress(String userId) =>
      '${_addresses}_default_$userId';

  /// Notifications
  static String notifications({required String userId, int? page}) {
    return generate(_notifications, {
      'user': userId,
      if (page != null) 'page': page,
    });
  }

  static String unreadNotificationCount(String userId) =>
      '${_notifications}_unread_$userId';

  /// Conversations
  static String conversations(String userId) =>
      '${_conversations}_user_$userId';

  static String conversationById(String id) => '${_conversations}_$id';
  static String conversationMessages(String conversationId) =>
      '${_conversations}_${conversationId}_messages';

  /// Regions
  static String regions() => _regions;
  static String regionById(String id) => '${_regions}_$id';

  /// Banners
  static String banners({String? groupId}) {
    return generate(_banners, {if (groupId != null) 'group': groupId});
  }

  /// Favorites - Sản phẩm yêu thích (có phân trang)
  static String favoriteProducts({
    required String userId,
    int? page,
    int? size,
  }) {
    return generate('${_favorites}_$userId', {
      if (page != null) 'page': page,
      if (size != null) 'size': size,
    });
  }

  /// Clear all favorites cache for user
  static String favoritesPattern(String userId) => '${_favorites}_$userId*';

  /// Pattern matching key (dùng để clear cache theo pattern)
  static String pattern(String prefix) => '$prefix*';
}
