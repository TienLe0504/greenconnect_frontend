import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';

/// Abstract repository cho Product Category
/// Định nghĩa các phương thức cần implement
abstract class ProductCategoryRepository {
  /// Search và filter sản phẩm với phân trang
  /// Sử dụng SWR pattern: trả về cache trước, sau đó revalidate
  /// [skipCache] = true: Bỏ qua cache, luôn gọi API (dùng khi apply filter trên Mobile)
  Future<PageProductResponse> searchProducts(
    ProductFilterRequest filter,
    int page,
    int size, {
    bool skipCache = false,
  });

  /// Toggle wishlist cho một sản phẩm
  /// Return: true nếu đã thêm vào wishlist, false nếu đã xóa
  Future<bool> toggleWishlist(String productId);

  /// Thêm sản phẩm vào wishlist
  Future<void> addToWishlist(String productId);

  /// Xóa sản phẩm khỏi wishlist
  Future<void> removeFromWishlist(String productId);

  /// Kiểm tra sản phẩm có trong wishlist không
  bool isWishlisted(String productId);

  /// Lấy tất cả product IDs trong wishlist
  Set<String> getWishlistIds();

  /// Xóa tất cả cache
  Future<void> clearCache();

  /// Xóa cache cho một filter cụ thể
  Future<void> clearCacheForFilter(ProductFilterRequest filter);
}
