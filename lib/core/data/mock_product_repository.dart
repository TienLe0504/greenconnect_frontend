import 'dart:convert';
import 'package:green_connect/core/data/mock_product_data.dart';
import 'package:green_connect/core/data/mock_category_products.dart';
import 'package:green_connect/data/models/product_model.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// Mock repository to simulate API calls without backend
class MockProductRepository {
  // Cache all products
  late final List<Product> _allProducts;

  MockProductRepository() {
    _loadProducts();
  }

  void _loadProducts() {
    // ✅ Load cả dữ liệu gốc và dữ liệu mở rộng
    final jsonData1 = json.decode(MockProductData.productsJson);
    final jsonData2 = json.decode(MockCategoryProducts.extendedProductsJson);

    final products1 = (jsonData1['data'] as List)
        .map((json) => ProductModel.fromJson(json).toEntity())
        .toList();

    final products2 = (jsonData2['data'] as List)
        .map((json) => ProductModel.fromJson(json).toEntity())
        .toList();

    // ✅ Merge cả hai danh sách
    final allProducts = [...products1, ...products2];

    // ✅ Loại bỏ sản phẩm trùng ID (giữ sản phẩm đầu tiên)
    final Map<String, Product> uniqueProducts = {};
    for (var product in allProducts) {
      if (!uniqueProducts.containsKey(product.id)) {
        uniqueProducts[product.id] = product;
      }
    }

    _allProducts = uniqueProducts.values.toList();
  }

  /// Simulate API delay
  Future<void> _simulateDelay([int milliseconds = 800]) async {
    await Future.delayed(Duration(milliseconds: milliseconds));
  }

  /// Get paginated products
  Future<List<Product>> getProducts({
    int page = 0,
    int limit = 12,
    String? category,
    bool? isFeatured,
    String? search,
  }) async {
    await _simulateDelay();

    var filtered = List<Product>.from(_allProducts);

    // Filter by category
    if (category != null && category.isNotEmpty) {
      filtered = filtered
          .where((p) => p.categoryName.toLowerCase() == category.toLowerCase())
          .toList();
    }

    // Filter by featured
    if (isFeatured != null) {
      filtered = filtered.where((p) => p.isFeatured == isFeatured).toList();
    }

    // Filter by search
    if (search != null && search.isNotEmpty) {
      final searchLower = search.toLowerCase();
      filtered = filtered.where((p) {
        return p.name.toLowerCase().contains(searchLower) ||
            p.description.toLowerCase().contains(searchLower) ||
            p.categoryName.toLowerCase().contains(searchLower);
      }).toList();
    }

    // ✅ FIX: Pagination (1-indexed: page 1 = first page)
    // Đảm bảo page >= 1, nếu page <= 0 thì trả về rỗng
    if (page <= 0) {
      return [];
    }

    // ✅ Tính index chính xác: page 1 → start=0, page 2 → start=limit, page 3 → start=2*limit
    final start = (page - 1) * limit;
    final end = start + limit;

    // ✅ Nếu start vượt quá số lượng sản phẩm, trả về rỗng (hết data)
    if (start >= filtered.length) {
      return [];
    }

    // ✅ Trả về đúng phạm vi sản phẩm theo pagination
    return filtered.sublist(
      start,
      end > filtered.length ? filtered.length : end,
    );
  }

  /// Get single product by ID
  Future<Product?> getProductById(String id) async {
    await _simulateDelay(300);
    try {
      return _allProducts.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get featured products
  Future<List<Product>> getFeaturedProducts({int limit = 6}) async {
    await _simulateDelay(500);
    return _allProducts.where((p) => p.isFeatured).take(limit).toList();
  }

  /// Get products by category
  Future<List<Product>> getProductsByCategory(
    String category, {
    int limit = 12,
  }) async {
    await _simulateDelay();
    return _allProducts
        .where((p) => p.categoryName.toLowerCase() == category.toLowerCase())
        .take(limit)
        .toList();
  }

  /// Search products
  Future<List<Product>> searchProducts(String query) async {
    await _simulateDelay();
    final queryLower = query.toLowerCase();
    return _allProducts.where((p) {
      return p.name.toLowerCase().contains(queryLower) ||
          p.description.toLowerCase().contains(queryLower) ||
          p.categoryName.toLowerCase().contains(queryLower);
    }).toList();
  }

  /// Get total products count (unique products only)
  int getTotalCount() => _allProducts.length;

  /// ✅ Debug: Get all unique product IDs
  List<String> getAllProductIds() => _allProducts.map((p) => p.id).toList();
}
