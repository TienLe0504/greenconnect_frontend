import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart';

/// 🔍 Elasticsearch Repository Interface
abstract class ElasticsearchRepository {
  /// 🔍 TÌM KIẾM CƠ BẢN
  /// Endpoint: GET /search/products?keyword={keyword}&page={page}&size={size}
  Future<PageEsProductResponse> searchProducts({
    String? keyword,
    required int page,
    required int size,
  });

  /// 🔍 TÌM KIẾM NÂNG CAO
  /// Endpoint: GET /search/products/advanced
  /// Hỗ trợ:
  /// - keyword: Từ khóa tìm kiếm
  /// - categoryIds: Danh sách ID danh mục (logic OR)
  /// - supplierIds: Danh sách ID nhà cung cấp (logic OR)
  /// - priceRange: Khoảng giá enum
  /// - sortBy: Kiểu sắp xếp enum
  /// - inStock: Lọc sản phẩm còn hàng
  /// - page, size: Phân trang
  Future<PageEsProductResponse> advancedSearch({
    required EsProductFilterRequest filter,
    required int page,
    required int size,
  });
}
