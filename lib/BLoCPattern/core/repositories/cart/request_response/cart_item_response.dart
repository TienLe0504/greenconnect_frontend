import 'package:equatable/equatable.dart';

/// 🛒 Response cho Cart Item
class CartItemResponse extends Equatable {
  final String id;
  final int quantity;
  final DateTime addedDate;
  final DateTime updatedDate;
  final ProductVariantInfo productVariant;
  final double totalPrice;
  final double totalDiscountedPrice;
  final double totalDiscountAmount;

  const CartItemResponse({
    required this.id,
    required this.quantity,
    required this.addedDate,
    required this.updatedDate,
    required this.productVariant,
    required this.totalPrice,
    required this.totalDiscountedPrice,
    required this.totalDiscountAmount,
  });

  factory CartItemResponse.fromJson(Map<String, dynamic> json) {
    return CartItemResponse(
      id: json['id'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      addedDate: json['addedDate'] != null
          ? DateTime.parse(json['addedDate'] as String)
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : DateTime.now(),
      productVariant: ProductVariantInfo.fromJson(
        json['productVariant'] as Map<String, dynamic>? ?? {},
      ),
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      totalDiscountedPrice:
          (json['totalDiscountedPrice'] as num?)?.toDouble() ?? 0.0,
      totalDiscountAmount:
          (json['totalDiscountAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quantity': quantity,
      'addedDate': addedDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
      'productVariant': productVariant.toJson(),
      'totalPrice': totalPrice,
      'totalDiscountedPrice': totalDiscountedPrice,
      'totalDiscountAmount': totalDiscountAmount,
    };
  }

  @override
  List<Object?> get props => [
    id,
    quantity,
    addedDate,
    updatedDate,
    productVariant,
    totalPrice,
    totalDiscountedPrice,
    totalDiscountAmount,
  ];
}

/// 📦 Thông tin Product Variant trong Cart Item
class ProductVariantInfo extends Equatable {
  final String id;
  final String name;
  final String sku;
  final double price;
  final double? discountPercentage;
  final double? discountedPrice;
  final double? discountAmount;
  final int stockQuantity;
  final String unit;
  final String? mainImageUrl;
  final bool isActive;
  final ProductInfo product;

  const ProductVariantInfo({
    required this.id,
    required this.name,
    required this.sku,
    required this.price,
    this.discountPercentage,
    this.discountedPrice,
    this.discountAmount,
    required this.stockQuantity,
    required this.unit,
    this.mainImageUrl,
    required this.isActive,
    required this.product,
  });

  factory ProductVariantInfo.fromJson(Map<String, dynamic> json) {
    return ProductVariantInfo(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble(),
      discountedPrice: (json['discountedPrice'] as num?)?.toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble(),
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      unit: json['unit'] as String? ?? 'kg',
      mainImageUrl: json['mainImageUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      product: ProductInfo.fromJson(
        json['product'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'price': price,
      'discountPercentage': discountPercentage,
      'discountedPrice': discountedPrice,
      'discountAmount': discountAmount,
      'stockQuantity': stockQuantity,
      'unit': unit,
      'mainImageUrl': mainImageUrl,
      'isActive': isActive,
      'product': product.toJson(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    price,
    discountPercentage,
    discountedPrice,
    discountAmount,
    stockQuantity,
    unit,
    mainImageUrl,
    isActive,
    product,
  ];
}

/// 📦 Thông tin Product cơ bản
class ProductInfo extends Equatable {
  final String id;
  final String name;
  final String slug;
  final bool isActive;

  const ProductInfo({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) {
    return ProductInfo(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'slug': slug, 'isActive': isActive};
  }

  @override
  List<Object?> get props => [id, name, slug, isActive];
}
