// lib/features/15_ProductDetail/RelatedProducts.dart

import 'package:flutter/material.dart';
import 'package:green_connect/features/2_products/widgets/SectionHorizontalPaginated_Real.dart';

class RelatedProducts extends StatelessWidget {
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;

  const RelatedProducts({
    Key? key,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SectionHorizontalPaginated(
        title: "Sản Phẩm Liên Quan",
        products: const [], // ✅ TODO: Load related products from API
        wishlistedProductIds: wishlistedProductIds,
        onWishlistTap: (product) => onWishlistTap(product.id),
        onSeeAllTap: () {
          debugPrint('👀 Xem tất cả Sản Phẩm Liên Quan');
        },
      ),
    );
  }
}
