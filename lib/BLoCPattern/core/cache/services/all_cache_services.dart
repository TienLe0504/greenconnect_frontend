/// 📦 All Cache Services Export
///
/// File này export tất cả cache services để dễ dàng import
///
/// Usage:
/// ```dart
/// import 'cache/services/all_cache_services.dart';
///
/// final productCache = ProductCacheService();
/// final userCache = UserCacheService();
/// ```

export 'base_cache_service.dart';
export 'product_cache_service.dart';
export 'user_cache_service.dart';
export 'cart_cache_service.dart';
export 'order_cache_service.dart';

// Import dependencies for inline services below
import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📂 Category Cache Service
class CategoryCacheService extends BaseCacheService {
  CategoryCacheService() : super(policy: CachePolicy.categories);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.categories(isActive: params['isActive'] as bool?);
  }

  /// Cache cho single category
  Future<T?> getCategory<T>(
    String categoryId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.categoryById(categoryId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setCategory<T>(String categoryId, T category) async {
    final key = CacheKey.categoryById(categoryId);
    await cacheManager.set(key, category, policy);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('categories_');
    await clearByPattern('category_');
  }
}

/// 🛒 Cart Cache Service
class CartCacheService extends BaseCacheService {
  CartCacheService() : super(policy: CachePolicy.cart);

  @override
  String generateKey(Map<String, dynamic> params) {
    final userId = params['userId'] as String;
    return CacheKey.cart(userId);
  }

  /// Get user cart items
  Future<T?> getUserCart<T>(String userId, T Function(dynamic) fromJson) async {
    final key = CacheKey.cart(userId);
    return cacheManager.get<T>(key, fromJson);
  }

  /// Set user cart items
  Future<void> setUserCart<T>(String userId, T cartData) async {
    final key = CacheKey.cart(userId);
    await cacheManager.set(key, cartData, policy);
  }

  /// Get cart count
  Future<int?> getCartCount(String userId) async {
    final key = CacheKey.cartCount(userId);
    return cacheManager.get<int>(key, (data) => data as int);
  }

  /// Set cart count
  Future<void> setCartCount(String userId, int count) async {
    final key = CacheKey.cartCount(userId);
    await cacheManager.set(key, count, policy);
  }

  /// Clear user cart
  Future<void> clearUserCart(String userId) async {
    await cacheManager.delete(CacheKey.cart(userId));
    await cacheManager.delete(CacheKey.cartCount(userId));
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('cart_');
  }
}

/// 👤 User Cache Service
class UserCacheService extends BaseCacheService {
  UserCacheService() : super(policy: CachePolicy.userProfile);

  @override
  String generateKey(Map<String, dynamic> params) {
    final userId = params['userId'] as String;
    return CacheKey.userProfile(userId);
  }

  /// Current user cache
  Future<T?> getCurrentUser<T>(T Function(dynamic) fromJson) async {
    final key = CacheKey.currentUser();
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setCurrentUser<T>(T user) async {
    final key = CacheKey.currentUser();
    await cacheManager.set(key, user, policy);
  }

  Future<void> clearCurrentUser() async {
    await cacheManager.delete(CacheKey.currentUser());
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('users_');
    await clearByPattern('user_');
  }
}

/// 📝 Order Cache Service
class OrderCacheService extends BaseCacheService {
  OrderCacheService() : super(policy: CachePolicy.orders);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.orders(
      userId: params['userId'] as String,
      status: params['status'] as String?,
      page: params['page'] as int?,
    );
  }

  /// Single order
  Future<T?> getOrder<T>(String orderId, T Function(dynamic) fromJson) async {
    final key = CacheKey.orderById(orderId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setOrder<T>(String orderId, T order) async {
    final key = CacheKey.orderById(orderId);
    await cacheManager.set(key, order, policy);
  }

  Future<void> clearUserOrders(String userId) async {
    await clearByPattern('orders_user_$userId');
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('orders_');
    await clearByPattern('order_');
  }
}

/// ⭐ Review Cache Service
class ReviewCacheService extends BaseCacheService {
  ReviewCacheService() : super(policy: CachePolicy.reviews);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.reviews(
      productId: params['productId'] as String,
      page: params['page'] as int?,
    );
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('reviews_');
    await clearByPattern('review_');
  }
}

/// 💳 Voucher Cache Service
class VoucherCacheService extends BaseCacheService {
  VoucherCacheService() : super(policy: CachePolicy.vouchers);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.vouchers(userId: params['userId'] as String?);
  }

  Future<T?> getVoucherByCode<T>(
    String code,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.voucherByCode(code);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setVoucherByCode<T>(String code, T voucher) async {
    final key = CacheKey.voucherByCode(code);
    await cacheManager.set(key, voucher, policy);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('vouchers_');
    await clearByPattern('voucher_');
  }
}

/// 🏪 Supplier Cache Service
class SupplierCacheService extends BaseCacheService {
  SupplierCacheService() : super(policy: CachePolicy.suppliers);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.suppliers(isActive: params['isActive'] as bool?);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('suppliers_');
    await clearByPattern('supplier_');
  }
}

/// 🎁 Promotion Cache Service
class PromotionCacheService extends BaseCacheService {
  PromotionCacheService() : super(policy: CachePolicy.promotions);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.promotions(isActive: params['isActive'] as bool?);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('promotions_');
    await clearByPattern('promotion_');
  }
}

/// 📍 Address Cache Service
class AddressCacheService extends BaseCacheService {
  AddressCacheService() : super(policy: CachePolicy.addresses);

  @override
  String generateKey(Map<String, dynamic> params) {
    final userId = params['userId'] as String;
    return CacheKey.addresses(userId);
  }

  Future<T?> getDefaultAddress<T>(
    String userId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.defaultAddress(userId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setDefaultAddress<T>(String userId, T address) async {
    final key = CacheKey.defaultAddress(userId);
    await cacheManager.set(key, address, policy);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('addresses_');
    await clearByPattern('address_');
  }
}

/// 🔔 Notification Cache Service
class NotificationCacheService extends BaseCacheService {
  NotificationCacheService() : super(policy: CachePolicy.notifications);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.notifications(
      userId: params['userId'] as String,
      page: params['page'] as int?,
    );
  }

  Future<int?> getUnreadCount(String userId) async {
    final key = CacheKey.unreadNotificationCount(userId);
    return cacheManager.get<int>(key, (data) => data as int);
  }

  Future<void> setUnreadCount(String userId, int count) async {
    final key = CacheKey.unreadNotificationCount(userId);
    await cacheManager.set(key, count, policy);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('notifications_');
    await clearByPattern('notification_');
  }
}

/// 💬 Conversation Cache Service
class ConversationCacheService extends BaseCacheService {
  ConversationCacheService() : super(policy: CachePolicy.conversations);

  @override
  String generateKey(Map<String, dynamic> params) {
    final userId = params['userId'] as String;
    return CacheKey.conversations(userId);
  }

  Future<T?> getConversationMessages<T>(
    String conversationId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.conversationMessages(conversationId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setConversationMessages<T>(
    String conversationId,
    T messages,
  ) async {
    final key = CacheKey.conversationMessages(conversationId);
    await cacheManager.set(key, messages, policy);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('conversations_');
    await clearByPattern('conversation_');
  }
}

/// 🌍 Region Cache Service
class RegionCacheService extends BaseCacheService {
  RegionCacheService() : super(policy: CachePolicy.regions);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.regions();
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('regions_');
    await clearByPattern('region_');
  }
}

/// 🏠 Banner Cache Service
class BannerCacheService extends BaseCacheService {
  BannerCacheService() : super(policy: CachePolicy.banners);

  @override
  String generateKey(Map<String, dynamic> params) {
    return CacheKey.banners(groupId: params['groupId'] as String?);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('banners_');
    await clearByPattern('banner_');
  }
}
