import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';

typedef OnCustomerProductsDataReceived =
    void Function(PageProductResponse pageData, {required bool isFromCache});

/// 🎯 Customer Product Repository Interface
///
/// PUBLIC endpoints - không cần authentication
/// Dành cho homepage sections
abstract class CustomerProductRepository {
  /// 📦 Lấy sản phẩm mới nhất với SWR
  Future<PageProductResponse> getLatestProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  });

  /// 🔥 Lấy sản phẩm bán chạy với SWR
  Future<PageProductResponse> getBestSellingProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  });

  /// ⚡ Lấy sản phẩm flash sale với SWR
  Future<PageProductResponse> getFlashSaleProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  });

  /// ⭐ Lấy sản phẩm nổi bật với SWR
  Future<PageProductResponse> getFeaturedProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  });

  /// 🌟 Lấy sản phẩm đánh giá cao với reviews
  Future<PageProductResponse> getTopRatedWithReviewsProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  });

  /// 🔍 Lọc sản phẩm theo nhiều tiêu chí với SWR
  Future<PageProductResponse> filterProductsWithSWR({
    required FilterProductsRequest request,
    required OnCustomerProductsDataReceived onDataReceived,
    bool skipCache = false, // ✅ Skip cache khi apply filter
  });

  /// 🎯 Lấy gợi ý cá nhân hóa từ Recombee với SWR (fallback to best-selling)
  Future<PageProductResponse> getPersonalRecommendationsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  });

  /// 🗑️ Clear cache
  Future<void> clearCache();

  /// 🗑️ Clear cache for specific product type
  Future<void> clearCacheForType(String productType);

  // ============================================
  // 💖 WISHLIST METHODS
  // ============================================

  /// Add product to wishlist
  Future<void> addToWishlist(String productId);

  /// Remove product from wishlist
  Future<void> removeFromWishlist(String productId);

  /// Toggle wishlist status (returns new state: true = wishlisted, false = not wishlisted)
  Future<bool> toggleWishlist(String productId);

  /// Check if product is wishlisted
  bool isWishlisted(String productId);

  /// Get all wishlisted product IDs
  Set<String> getWishlistIds();

  /// Clear all wishlist
  Future<void> clearWishlist();
}
