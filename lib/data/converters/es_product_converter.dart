import 'package:green_connect/domain/entities/es_product_entity.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// 🔄 Converter: EsProduct → Product
/// Chuyển đổi dữ liệu từ Elasticsearch sang Product entity để hiển thị UI
class EsProductConverter {
  /// Convert single EsProductEntity → Product
  static Product toProduct(EsProductEntity esProduct) {
    // ✅ Lấy default variant hoặc variant đầu tiên
    final defaultVariant = esProduct.variants.firstWhere(
      (v) => v.isDefault,
      orElse: () => esProduct.variants.isNotEmpty
          ? esProduct.variants.first
          : const EsProductVariantEntity(),
    );

    // ✅ Tính discount percentage từ price và discountedPrice
    double? discountPercentage;
    if (defaultVariant.discountedPrice != null &&
        defaultVariant.price != null &&
        defaultVariant.price! > 0) {
      final discount =
          ((defaultVariant.price! - defaultVariant.discountedPrice!) /
          defaultVariant.price! *
          100);
      discountPercentage = discount > 0 ? discount : null;
    }

    return Product(
      id: esProduct.id,
      name: esProduct.name,
      description: esProduct.description ?? '',
      slug: esProduct.slug ?? '',

      // ✅ Category info (có sẵn trong Elasticsearch)
      categoryId: esProduct.categoryId ?? '',
      categoryName: esProduct.categoryName ?? '',

      // ✅ Supplier info (có sẵn trong Elasticsearch)
      supplierId: esProduct.supplierId ?? '',
      supplierName: esProduct.supplierName ?? '',

      // ✅ Status flags
      isActive: esProduct.isActive,
      isFeatured: esProduct.isFeatured,

      // ✅ Rating info
      averageRating: esProduct.averageRating ?? 0.0,
      reviewCount: esProduct.reviewCount ?? 0,
      sellNumber: esProduct.sellNumber, // ⚡ Map sellNumber từ Elasticsearch
      // ✅ Main image
      mainImageUrl: esProduct.mainImageUrl,

      // ✅ Timestamps
      createdAt: esProduct.createdAt ?? DateTime.now(),
      updatedAt: esProduct.updatedAt ?? DateTime.now(),

      // ✅ Variant info (từ default variant hoặc variant đầu tiên)
      variantId: defaultVariant.id ?? '',
      variantName: _getVariantName(defaultVariant),
      sku: defaultVariant.sku,
      price:
          defaultVariant.price ??
          esProduct.defaultPrice ??
          esProduct.minPrice ??
          0.0,
      discountPercentage: discountPercentage,
      stockQuantity: defaultVariant.stockQuantity ?? esProduct.totalStock ?? 0,
      unit: _getUnit(defaultVariant), // Tạm thời default là 'kg'
      variantIsActive: defaultVariant.isActive,

      // ✅ Additional images
      imageUrls: esProduct.images
          .map((img) => img.imageUrl ?? '')
          .where((url) => url.isNotEmpty)
          .toList(),
    );
  }

  /// ✅ Get variant name từ size và color
  static String _getVariantName(EsProductVariantEntity variant) {
    final parts = <String>[];
    if (variant.size != null && variant.size!.isNotEmpty) {
      parts.add(variant.size!);
    }
    if (variant.color != null && variant.color!.isNotEmpty) {
      parts.add(variant.color!);
    }
    return parts.isEmpty ? 'Mặc định' : parts.join(' - ');
  }

  /// ✅ Get unit (tạm thời default là 'kg', có thể mở rộng sau)
  static String _getUnit(EsProductVariantEntity variant) {
    // TODO: Có thể lấy từ variant nếu backend thêm field unit
    return 'kg';
  }

  /// Convert list of EsProductEntity → List<Product>
  static List<Product> toProductList(List<EsProductEntity> esProducts) {
    return esProducts.map((esProduct) => toProduct(esProduct)).toList();
  }

  /// ✅ Get display price (ưu tiên discounted price nếu có)
  static double getDisplayPrice(EsProductEntity esProduct) {
    // Ưu tiên: defaultDiscountedPrice > defaultPrice > minDiscountedPrice > minPrice
    return esProduct.defaultDiscountedPrice ??
        esProduct.defaultPrice ??
        esProduct.minDiscountedPrice ??
        esProduct.minPrice ??
        0.0;
  }

  /// ✅ Get original price (price trước khi giảm giá)
  static double getOriginalPrice(EsProductEntity esProduct) {
    return esProduct.defaultPrice ?? esProduct.minPrice ?? 0.0;
  }

  /// ✅ Check if product has discount
  static bool hasDiscount(EsProductEntity esProduct) {
    final displayPrice = getDisplayPrice(esProduct);
    final originalPrice = getOriginalPrice(esProduct);
    return displayPrice < originalPrice;
  }

  /// ✅ Get discount percentage
  static int getDiscountPercentage(EsProductEntity esProduct) {
    if (!hasDiscount(esProduct)) return 0;

    final displayPrice = getDisplayPrice(esProduct);
    final originalPrice = getOriginalPrice(esProduct);

    if (originalPrice == 0) return 0;

    final discount = ((originalPrice - displayPrice) / originalPrice * 100);
    return discount.round();
  }

  /// ✅ Get price range text (nếu có nhiều variants với giá khác nhau)
  static String? getPriceRangeText(EsProductEntity esProduct) {
    if (esProduct.minPrice == null || esProduct.maxPrice == null) {
      return null;
    }

    if (esProduct.minPrice == esProduct.maxPrice) {
      return null; // Không có range
    }

    return '${_formatPrice(esProduct.minPrice!)} - ${_formatPrice(esProduct.maxPrice!)}';
  }

  /// ✅ Format price to Vietnamese currency
  static String _formatPrice(double price) {
    if (price >= 1000000) {
      final millions = price / 1000000;
      return '${millions.toStringAsFixed(millions == millions.roundToDouble() ? 0 : 1)}tr';
    } else if (price >= 1000) {
      final thousands = price / 1000;
      return '${thousands.toStringAsFixed(thousands == thousands.roundToDouble() ? 0 : 1)}k';
    } else {
      return '${price.round()}đ';
    }
  }
}
