import 'package:equatable/equatable.dart';
import 'product_response.dart';

/// 📄 Page Product Response - Response phân trang cho danh sách sản phẩm
///
/// Tương ứng với Page<ProductResponse> trong Spring Data
class PageProductResponse extends Equatable {
  final List<ProductResponse> content; // Danh sách products
  final int page; // Current page (0-based)
  final int size; // Items per page
  final int totalElements; // Total items
  final int totalPages; // Total pages
  final bool first; // Is first page
  final bool last; // Is last page
  final bool empty; // Is empty page

  const PageProductResponse({
    this.content = const [],
    this.page = 0,
    this.size = 20,
    this.totalElements = 0,
    this.totalPages = 0,
    this.first = true,
    this.last = true,
    this.empty = true,
  });

  /// Factory constructor from JSON (Spring Page format)
  factory PageProductResponse.fromJson(Map<String, dynamic> json) {
    // Handle nested content structure
    final contentData = json['content'] as List? ?? [];
    final content = contentData
        .map((item) => ProductResponse.fromJson(item as Map<String, dynamic>))
        .toList();

    // Extract page metadata
    final pageable = json['pageable'] as Map<String, dynamic>?;
    final page = pageable?['pageNumber'] as int? ?? json['number'] as int? ?? 0;
    final size = pageable?['pageSize'] as int? ?? json['size'] as int? ?? 20;
    final totalElements =
        json['totalElements'] as int? ?? json['total_elements'] as int? ?? 0;
    final totalPages =
        json['totalPages'] as int? ?? json['total_pages'] as int? ?? 0;
    final first = json['first'] as bool? ?? true;
    final last = json['last'] as bool? ?? true;
    final empty = json['empty'] as bool? ?? content.isEmpty;

    // ✅ DEBUG LOG để check parsing
    print('🔍 [PageProductResponse] Parsing JSON:');
    print('   - page (number): $page');
    print('   - size: $size');
    print('   - totalElements: $totalElements');
    print('   - totalPages: $totalPages');
    print('   - first: $first');
    print('   - last: $last');
    print('   - empty: $empty');
    print('   - content length: ${content.length}');
    print('   - hasNext (computed): ${!last}');

    return PageProductResponse(
      content: content,
      page: page,
      size: size,
      totalElements: totalElements,
      totalPages: totalPages,
      first: first,
      last: last,
      empty: empty,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'content': content.map((p) => p.toJson()).toList(),
      'pageable': {'pageNumber': page, 'pageSize': size},
      'number': page,
      'size': size,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'first': first,
      'last': last,
      'empty': empty,
    };
  }

  /// Check if has next page
  bool get hasNext => !last;

  /// Check if has previous page
  bool get hasPrevious => !first;

  /// Get next page number
  int? get nextPage => hasNext ? page + 1 : null;

  /// Get previous page number
  int? get previousPage => hasPrevious ? page - 1 : null;

  /// Copy with
  PageProductResponse copyWith({
    List<ProductResponse>? content,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? first,
    bool? last,
    bool? empty,
  }) {
    return PageProductResponse(
      content: content ?? this.content,
      page: page ?? this.page,
      size: size ?? this.size,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      first: first ?? this.first,
      last: last ?? this.last,
      empty: empty ?? this.empty,
    );
  }

  @override
  List<Object?> get props => [
    content,
    page,
    size,
    totalElements,
    totalPages,
    first,
    last,
    empty,
  ];

  @override
  String toString() {
    return 'PageProductResponse(page: $page/$totalPages, size: $size, total: $totalElements, items: ${content.length})';
  }
}

/// 🔍 Product Filter Request - Request để lọc sản phẩm
///
/// Dùng cho query parameters khi gọi API
class ProductFilterRequest extends Equatable {
  final String? categoryId;
  final String?
  supplierId; // ✅ GIỮ NGUYÊN: Single supplier ID (backend chỉ hỗ trợ 1 supplier)
  final List<String>?
  supplierIds; // ✅ THÊM: Multiple supplier IDs (nếu backend support)
  final String? search; // Search by name or description
  final bool? isActive;
  final bool? isFeatured;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final String? sortBy; // name, price, rating, createdAt
  final String? sortOrder; // asc, desc
  final int page;
  final int size;

  const ProductFilterRequest({
    this.categoryId,
    this.supplierId,
    this.supplierIds, // ✅ THÊM
    this.search,
    this.isActive,
    this.isFeatured,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.sortBy,
    this.sortOrder,
    this.page = 0,
    this.size = 20,
  });

  /// Convert to query parameters
  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{'page': page, 'size': size};

    if (categoryId != null) params['categoryId'] = categoryId;

    // ✅ Gửi tất cả supplierIds theo format Spring Boot: ?supplierIds=id1&supplierIds=id2...
    if (supplierIds != null && supplierIds!.isNotEmpty) {
      // Spring Boot @ModelAttribute sẽ bind List<UUID> từ multiple params cùng tên
      params['supplierIds'] =
          supplierIds; // Dio sẽ tự động format thành ?supplierIds=id1&supplierIds=id2
    } else if (supplierId != null) {
      // Fallback: nếu dùng supplierId đơn lẻ
      params['supplierId'] = supplierId;
    }

    if (search != null && search!.isNotEmpty) params['search'] = search;
    if (isActive != null) params['isActive'] = isActive;
    if (isFeatured != null) params['isFeatured'] = isFeatured;
    if (minPrice != null) params['minPrice'] = minPrice;
    if (maxPrice != null) params['maxPrice'] = maxPrice;
    if (minRating != null) params['minRating'] = minRating;
    if (sortBy != null) params['sortBy'] = sortBy;
    if (sortOrder != null) params['sortOrder'] = sortOrder;

    return params;
  }

  ProductFilterRequest copyWith({
    String? categoryId,
    String? supplierId,
    List<String>? supplierIds, // ✅ THÊM
    String? search,
    bool? isActive,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? size,
  }) {
    return ProductFilterRequest(
      categoryId: categoryId ?? this.categoryId,
      supplierId: supplierId ?? this.supplierId,
      supplierIds: supplierIds ?? this.supplierIds, // ✅ THÊM
      search: search ?? this.search,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
      page: page ?? this.page,
      size: size ?? this.size,
    );
  }

  @override
  List<Object?> get props => [
    categoryId,
    supplierId,
    supplierIds, // ✅ THÊM
    search,
    isActive,
    isFeatured,
    minPrice,
    maxPrice,
    minRating,
    sortBy,
    sortOrder,
    page,
    size,
  ];
}
