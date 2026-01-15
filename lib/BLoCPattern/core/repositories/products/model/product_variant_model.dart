import 'package:equatable/equatable.dart';

/// 🎯 Product Variant Model - Biến thể sản phẩm
///
/// Tương ứng với ProductVariant Entity trong Java
/// Lưu ý: Images được lấy từ Product level (dùng chung)
class ProductVariantModel extends Equatable {
  final String id; // UUID as String
  final String? productId; // UUID as String (optional khi nested)
  final String name;
  final String? sku;
  final double price; // BigDecimal -> double
  final double? discountPercentage; // % giảm giá (0-100)
  final int stockQuantity;
  final String unit;
  final bool isActive;
  final bool isDefault;

  // Calculated fields (không lưu DB, tính runtime)
  final double? discountedPrice; // Giá sau giảm
  final double? minValue; // Min price sau giảm
  final double? maxValue; // Max price sau giảm
  final double? discountAmount; // Số tiền được giảm

  const ProductVariantModel({
    required this.id,
    this.productId,
    required this.name,
    this.sku,
    required this.price,
    this.discountPercentage,
    required this.stockQuantity,
    required this.unit,
    this.isActive = true,
    this.isDefault = false,
    this.discountedPrice,
    this.minValue,
    this.maxValue,
    this.discountAmount,
  });

  /// Factory constructor from JSON
  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    final price = _parseDouble(json['price']);
    final discountPercentage = _parseDouble(
      json['discount_percentage'] ?? json['discountPercentage'],
    );

    return ProductVariantModel(
      id: json['id'] as String,
      productId: json['product_id'] as String? ?? json['productId'] as String?,
      name: json['name'] as String,
      sku: json['sku'] as String?,
      price: price,
      discountPercentage: discountPercentage,
      stockQuantity:
          json['stock_quantity'] as int? ?? json['stockQuantity'] as int? ?? 0,
      unit: json['unit'] as String,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      isDefault:
          json['is_default'] as bool? ?? json['isDefault'] as bool? ?? false,
      discountedPrice: _parseDouble(
        json['discounted_price'] ?? json['discountedPrice'],
      ),
      minValue: _parseDouble(json['min_value'] ?? json['minValue']),
      maxValue: _parseDouble(json['max_value'] ?? json['maxValue']),
      discountAmount: _parseDouble(
        json['discount_amount'] ?? json['discountAmount'],
      ),
    );
  }

  /// Helper: Parse double from various types
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (productId != null) 'product_id': productId,
      'name': name,
      'sku': sku,
      'price': price,
      'discount_percentage': discountPercentage,
      'stock_quantity': stockQuantity,
      'unit': unit,
      'is_active': isActive,
      'is_default': isDefault,
      if (discountedPrice != null) 'discounted_price': discountedPrice,
      if (minValue != null) 'min_value': minValue,
      if (maxValue != null) 'max_value': maxValue,
      if (discountAmount != null) 'discount_amount': discountAmount,
    };
  }

  /// Tính giá sau khi giảm (final price)
  double getDiscountedPrice() {
    if (discountedPrice != null) return discountedPrice!;

    if (discountPercentage == null || discountPercentage! <= 0) {
      return price;
    }

    final discount = price * discountPercentage! / 100;
    return price - discount;
  }

  /// Tính số tiền được giảm
  double getDiscountAmount() {
    if (discountAmount != null) return discountAmount!;

    if (discountPercentage == null || discountPercentage! <= 0) {
      return 0.0;
    }

    return price * discountPercentage! / 100;
  }

  /// Kiểm tra có giảm giá không
  bool hasDiscount() {
    return discountPercentage != null && discountPercentage! > 0;
  }

  /// Copy with
  ProductVariantModel copyWith({
    String? id,
    String? productId,
    String? name,
    String? sku,
    double? price,
    double? discountPercentage,
    int? stockQuantity,
    String? unit,
    bool? isActive,
    bool? isDefault,
    double? discountedPrice,
    double? minValue,
    double? maxValue,
    double? discountAmount,
  }) {
    return ProductVariantModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      isDefault: isDefault ?? this.isDefault,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      discountAmount: discountAmount ?? this.discountAmount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    name,
    sku,
    price,
    discountPercentage,
    stockQuantity,
    unit,
    isActive,
    isDefault,
    discountedPrice,
    minValue,
    maxValue,
    discountAmount,
  ];

  @override
  String toString() {
    return 'ProductVariantModel(id: $id, name: $name, price: $price, discount: $discountPercentage%, stock: $stockQuantity)';
  }
}
