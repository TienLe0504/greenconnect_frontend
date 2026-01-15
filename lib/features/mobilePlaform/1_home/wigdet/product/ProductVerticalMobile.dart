// lib/features/mobilePlaform/1_home/wigdet/product/ProductVerticalMobile.dart

import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'ProductCartMobile.dart';

/// Layout 2 cột không đều chiều cao cho mobile
/// Hiển thị products với nền xanh nhạt #F0F4FF giữa các card
/// Favorites được quản lý tự động bởi FavoritesCubit trong ProductCartMobile
class ProductVerticalMobile extends StatelessWidget {
  final List<Product> products;
  final Function(Product)? onAddToCart;

  const ProductVerticalMobile({
    super.key,
    required this.products,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    // ✅ Tính toán 2 cột với chiều cao không đều
    final leftColumn = <Product>[];
    final rightColumn = <Product>[];

    for (int i = 0; i < products.length; i++) {
      if (i % 2 == 0) {
        leftColumn.add(products[i]);
      } else {
        rightColumn.add(products[i]);
      }
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white, // Màu bắt đầu (ở trên cùng)
            Color.fromARGB(255, 244, 245, 252), // Màu xanh nhạt
          ],
          begin: Alignment.topCenter, // Bắt đầu từ trên
          end: Alignment.bottomCenter, // Kết thúc ở dưới
          stops: [0.0, 0.19], // ✅ Trắng chiếm 0-30%, xanh từ 30% trở đi
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Cột trái
          Expanded(
            child: Column(
              children: leftColumn
                  .map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(bottom: 12, right: 6),
                      child: ProductCartMobile(
                        product: product,
                        onAddToCart: () => onAddToCart?.call(product),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // ✅ Cột phải
          Expanded(
            child: Column(
              children: rightColumn
                  .map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(bottom: 12, left: 6),
                      child: ProductCartMobile(
                        product: product,
                        onAddToCart: () => onAddToCart?.call(product),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
