import 'package:equatable/equatable.dart';

/// 📸 Product Image Model - Ảnh/Video của sản phẩm
///
/// Dùng chung cho tất cả variants của product
/// Tương ứng với ProductImage Entity trong Java
enum MediaType {
  image,
  video;

  String toJson() => name.toUpperCase();

  static MediaType fromJson(String json) {
    switch (json.toUpperCase()) {
      case 'IMAGE':
        return MediaType.image;
      case 'VIDEO':
        return MediaType.video;
      default:
        return MediaType.image;
    }
  }
}

class ProductImageModel extends Equatable {
  final String id; // UUID as String
  final String?
  productId; // UUID as String (optional khi nested trong ProductModel)
  final MediaType mediaType;
  final String mediaUrl;
  final int displayOrder;
  final bool isMain; // Đánh dấu ảnh chính

  const ProductImageModel({
    required this.id,
    this.productId,
    required this.mediaType,
    required this.mediaUrl,
    this.displayOrder = 0,
    this.isMain = false,
  });

  /// Factory constructor from JSON
  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: json['id'] as String,
      productId: json['product_id'] as String? ?? json['productId'] as String?,
      mediaType: MediaType.fromJson(
        json['media_type'] as String? ??
            json['mediaType'] as String? ??
            'IMAGE',
      ),
      mediaUrl:
          json['media_url'] as String? ?? json['mediaUrl'] as String? ?? '',
      displayOrder:
          json['display_order'] as int? ?? json['displayOrder'] as int? ?? 0,
      isMain: json['is_main'] as bool? ?? json['isMain'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (productId != null) 'product_id': productId,
      'media_type': mediaType.toJson(),
      'media_url': mediaUrl,
      'display_order': displayOrder,
      'is_main': isMain,
    };
  }

  /// Copy with
  ProductImageModel copyWith({
    String? id,
    String? productId,
    MediaType? mediaType,
    String? mediaUrl,
    int? displayOrder,
    bool? isMain,
  }) {
    return ProductImageModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      mediaType: mediaType ?? this.mediaType,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      isMain: isMain ?? this.isMain,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    mediaType,
    mediaUrl,
    displayOrder,
    isMain,
  ];

  @override
  String toString() {
    return 'ProductImageModel(id: $id, mediaType: $mediaType, isMain: $isMain, url: $mediaUrl)';
  }
}
