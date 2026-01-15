import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_detail_response.dart';

typedef OnProductDetailDataReceived =
    void Function(
      ProductDetailResponse productData, {
      required bool isFromCache,
    });

/// 🎯 Product Detail Repository Interface
///
/// PUBLIC endpoint - không cần authentication
/// Lấy chi tiết sản phẩm theo ID
abstract class ProductDetailRepository {
  /// 📦 Lấy chi tiết sản phẩm với SWR pattern
  /// - Cache theo productId
  /// - Emit cache ngay lập tức nếu có
  /// - Revalidate trong background
  /// - Emit fresh data nếu khác cache
  Future<ProductDetailResponse> getProductDetailWithSWR({
    required String productId,
    required OnProductDetailDataReceived onDataReceived,
  });

  /// 🗑️ Clear cache cho product cụ thể
  Future<void> clearProductCache(String productId);

  /// 🗑️ Clear tất cả product detail cache
  Future<void> clearAllCache();

  /// 💖 Wishlist management
  Future<void> addToWishlist(String productId);
  Future<void> removeFromWishlist(String productId);
  Future<bool> toggleWishlist(String productId);
  bool isWishlisted(String productId);
  Set<String> getWishlistIds();
  Future<void> clearWishlist();
}
