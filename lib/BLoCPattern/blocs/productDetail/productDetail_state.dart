import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_detail_response.dart';

/// 🎯 Product Detail State - Quản lý trạng thái chi tiết sản phẩm
///
/// States:
/// - Initial: Chưa load
/// - Loading: Đang load lần đầu
/// - Loaded: Đã load xong với data
/// - Refreshing: Đang refresh trong background (đã có data)
/// - Error: Lỗi khi load
abstract class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Initial State - Chưa load sản phẩm
class ProductDetailInitial extends ProductDetailState {
  const ProductDetailInitial();
}

/// 🔄 Loading State - Đang load lần đầu (chưa có data)
class ProductDetailLoading extends ProductDetailState {
  final String productId;

  const ProductDetailLoading(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// ✅ Loaded State - Đã load xong với đầy đủ data
class ProductDetailLoaded extends ProductDetailState {
  final ProductDetailResponse product;
  final bool isWishlisted;
  final bool isFromCache;

  // ✅ Selected variant (mặc định là default variant hoặc variant đầu tiên)
  final ProductVariantInfo selectedVariant;

  // ✅ Quantity selection (default = 1)
  final int selectedQuantity;

  // ✅ Sorted images (main image first, then by displayOrder)
  final List<ProductImageInfo> sortedImages;

  // ✅ Tên hiển thị (có thể bao gồm tên biến thể nếu chỉ có 1)
  final String displayName;

  // ✅ Low stock warning threshold
  final int lowStockThreshold;

  const ProductDetailLoaded({
    required this.product,
    required this.isWishlisted,
    this.isFromCache = false,
    required this.selectedVariant,
    this.selectedQuantity = 1,
    required this.sortedImages,
    required this.displayName,
    this.lowStockThreshold = 15,
  });

  /// Helper: Check if product has only one variant
  bool get hasSingleVariant => product.variants.length == 1;

  /// Helper: Check if selected quantity exceeds stock
  bool get exceedsStock => selectedQuantity > selectedVariant.stockQuantity;

  /// Helper: Get exceeded amount
  int get exceededAmount => selectedQuantity - selectedVariant.stockQuantity;

  /// Helper: Check if stock is low
  bool get isLowStock =>
      selectedVariant.stockQuantity > 0 &&
      selectedVariant.stockQuantity <= lowStockThreshold;

  /// Helper: Get main image URL
  String get mainImageUrl {
    if (sortedImages.isEmpty) return '';
    return sortedImages.first.mediaUrl;
  }

  /// Helper: Get discount percentage
  double get discountPercentage => selectedVariant.discountPercentage ?? 0.0;

  /// Helper: Get discounted price
  double get discountedPrice =>
      selectedVariant.discountedPrice ?? selectedVariant.price;

  /// Helper: Has discount
  bool get hasDiscount =>
      selectedVariant.discountPercentage != null &&
      selectedVariant.discountPercentage! > 0;

  ProductDetailLoaded copyWith({
    ProductDetailResponse? product,
    bool? isWishlisted,
    bool? isFromCache,
    ProductVariantInfo? selectedVariant,
    int? selectedQuantity,
    List<ProductImageInfo>? sortedImages,
    String? displayName,
    int? lowStockThreshold,
  }) {
    return ProductDetailLoaded(
      product: product ?? this.product,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      isFromCache: isFromCache ?? this.isFromCache,
      selectedVariant: selectedVariant ?? this.selectedVariant,
      selectedQuantity: selectedQuantity ?? this.selectedQuantity,
      sortedImages: sortedImages ?? this.sortedImages,
      displayName: displayName ?? this.displayName,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    );
  }

  @override
  List<Object?> get props => [
    product,
    isWishlisted,
    isFromCache,
    selectedVariant,
    selectedQuantity,
    sortedImages,
    displayName,
    lowStockThreshold,
  ];
}

/// 🔄 Refreshing State - Đang refresh trong background (vẫn giữ data cũ)
class ProductDetailRefreshing extends ProductDetailLoaded {
  const ProductDetailRefreshing({
    required super.product,
    required super.isWishlisted,
    required super.selectedVariant,
    required super.sortedImages,
    required super.displayName,
    super.selectedQuantity,
    super.lowStockThreshold,
  }) : super(isFromCache: false);

  @override
  List<Object?> get props => [
    product,
    isWishlisted,
    selectedVariant,
    selectedQuantity,
    sortedImages,
    displayName,
    lowStockThreshold,
  ];
}

/// ❌ Error State - Lỗi khi load sản phẩm
class ProductDetailError extends ProductDetailState {
  final String message;
  final String productId;
  final bool hasData; // True nếu đã có data cached trước đó

  const ProductDetailError({
    required this.message,
    required this.productId,
    this.hasData = false,
  });

  @override
  List<Object?> get props => [message, productId, hasData];
}
