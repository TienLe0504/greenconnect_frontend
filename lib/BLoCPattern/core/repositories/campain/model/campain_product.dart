import 'package:equatable/equatable.dart';

// 💰 Enum for Discount Type
enum DiscountType {
  percentage('PERCENTAGE'),
  fixedAmount('FIXED_AMOUNT');

  final String value;
  const DiscountType(this.value);

  factory DiscountType.fromString(String value) {
    return DiscountType.values.firstWhere(
      (e) => e.value.toUpperCase() == value.toUpperCase(),
      orElse: () => DiscountType.percentage,
    );
  }
}

/// 💰 PromotionProduct Model - Biểu diễn sản phẩm được khuyến mãi trong campaign
///
/// Composite ID: (campaignId, productId)
/// Quản lý giảm giá cụ thể cho mỗi sản phẩm trong campaign
class PromotionProduct extends Equatable {
  final String? campaignId; // Nullable vì server không luôn trả về
  final String productId;
  final DiscountType discountType;
  final double discountValue;

  const PromotionProduct({
    this.campaignId,
    required this.productId,
    required this.discountType,
    required this.discountValue,
  });

  /// Convert from JSON (server response)
  factory PromotionProduct.fromJson(Map<String, dynamic> json) {
    return PromotionProduct(
      campaignId: json['campaignId'] as String?, // ✅ Nullable
      productId: (json['productId'] ?? '') as String, // ✅ Safe default
      discountType: DiscountType.fromString(
        json['discountType'] as String? ?? 'PERCENTAGE',
      ),
      discountValue: _parseDouble(json['discountValue']) ?? 0.0,
    );
  }

  /// Convert to JSON (for sending to server)
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'productId': productId,
      'discountType': discountType.value,
      'discountValue': discountValue,
    };

    // Only include campaignId if it's not null
    if (campaignId != null) {
      json['campaignId'] = campaignId;
    }

    return json;
  }

  /// Copy with modifications
  PromotionProduct copyWith({
    String? campaignId,
    String? productId,
    DiscountType? discountType,
    double? discountValue,
  }) {
    return PromotionProduct(
      campaignId: campaignId ?? this.campaignId,
      productId: productId ?? this.productId,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
    );
  }

  @override
  List<Object?> get props => [
    campaignId,
    productId,
    discountType,
    discountValue,
  ];

  @override
  String toString() =>
      'PromotionProduct(campaignId: $campaignId, productId: $productId, discountType: ${discountType.value}, discountValue: $discountValue)';
}

/// Helper function to parse double from various types
double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
