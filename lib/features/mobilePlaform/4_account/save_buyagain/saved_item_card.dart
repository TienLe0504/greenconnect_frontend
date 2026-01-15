// lib/features/mobilePlaform/4_account/my_list_mobile.dart/saved_item_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';

/// 💖 Card cho các sản phẩm đã lưu (Saved Items)
/// - Tích hợp FavoritesCubit để toggle favorites real-time
/// - Optimistic UI: update ngay, gọi API ngầm
/// - Đồng bộ với web pattern
class SavedItemCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const SavedItemCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final productName = product.name;
    final productPrice = product.discountedPrice; // Use discounted price
    final productImage = product.primaryImageUrl;
    final productRating = product.averageRating;
    final productReviews = product.reviewCount;

    // 💖 Get FavoritesCubit
    final favoritesCubit = context.read<FavoritesCubit>();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200, width: 1),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Header: Hình + Thông tin + Nút lưu
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hình sản phẩm
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.grey.shade100,
                  ),
                  child: productImage.isNotEmpty
                      ? Image.network(
                          productImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                            );
                          },
                        )
                      : Icon(
                          Icons.image_not_supported,
                          color: Colors.grey.shade400,
                        ),
                ),
                const SizedBox(width: 12),

                // Thông tin sản phẩm
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tên sản phẩm
                      Text(
                        productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Rating + Reviews
                      Row(
                        children: [
                          Icon(
                            Icons.star_half_rounded,
                            size: 12,
                            color: Colors.amber.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$productRating',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '($productReviews)',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Giá
                      Text(
                        '\$${productPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.redAccent,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),

                // 💖 Nút lưu (ngoài cùng bên phải) - Optimistic UI
                BlocBuilder<FavoritesCubit, dynamic>(
                  builder: (context, favState) {
                    final isFavorite = favoritesCubit.isFavorite(product.id);

                    return GestureDetector(
                      onTap: () {
                        // ✅ Optimistic toggle - UI update ngay, API call ngầm
                        favoritesCubit.toggleFavorite(product.id);
                        print(
                          '💖 [SavedItemCard] Toggled favorite for ${product.id}',
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          isFavorite ? Icons.bookmark : Icons.bookmark_border,
                          color: isFavorite
                              ? Colors.blue.shade700
                              : Colors.grey.shade400,
                          size: 20,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
