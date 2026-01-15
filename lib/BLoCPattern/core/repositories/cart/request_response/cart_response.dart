import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/cart_item_response.dart';

/// 🛒 Response cho toàn bộ giỏ hàng
class CartResponse extends Equatable {
  final List<CartItemResponse> items;
  final int totalItems;
  final int totalQuantity;
  final double totalAmount;
  final double originalAmount;
  final double totalDiscount;

  const CartResponse({
    required this.items,
    required this.totalItems,
    required this.totalQuantity,
    required this.totalAmount,
    required this.originalAmount,
    required this.totalDiscount,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List<dynamic>? ?? [];
    return CartResponse(
      items: itemsList
          .map(
            (item) => CartItemResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      totalItems: json['totalItems'] as int? ?? 0,
      totalQuantity: json['totalQuantity'] as int? ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      originalAmount: (json['originalAmount'] as num?)?.toDouble() ?? 0.0,
      totalDiscount: (json['totalDiscount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'totalItems': totalItems,
      'totalQuantity': totalQuantity,
      'totalAmount': totalAmount,
      'originalAmount': originalAmount,
      'totalDiscount': totalDiscount,
    };
  }

  /// Helper: Empty cart
  factory CartResponse.empty() {
    return const CartResponse(
      items: [],
      totalItems: 0,
      totalQuantity: 0,
      totalAmount: 0.0,
      originalAmount: 0.0,
      totalDiscount: 0.0,
    );
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  @override
  List<Object?> get props => [
    items,
    totalItems,
    totalQuantity,
    totalAmount,
    originalAmount,
    totalDiscount,
  ];
}
