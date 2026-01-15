import 'package:equatable/equatable.dart';

/// ⭐ Product Review Model - Đánh giá sản phẩm
///
/// Tương ứng với ProductReview Entity trong Java
/// Đánh giá được liên kết với OrderDetail để xác minh "Đã mua hàng"
class ProductReviewModel extends Equatable {
  final String id; // UUID as String
  final String productId; // UUID as String
  final String userId; // UUID as String
  final String orderDetailId; // UUID as String - xác minh đã mua
  final int rating; // 1-5 sao (Short -> int)
  final String? comment; // Nội dung bình luận
  final bool isApproved; // Đã được duyệt chưa
  final DateTime? reviewTime;
  final DateTime? lastEditedTime;

  // Shop phản hồi
  final String? shopReply;
  final DateTime? shopReplyAt;
  final String? shopReplierId; // UUID as String

  // Relationships (nested)
  final List<ReviewMediaModel> reviewMedia;

  const ProductReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.orderDetailId,
    required this.rating,
    this.comment,
    this.isApproved = true,
    this.reviewTime,
    this.lastEditedTime,
    this.shopReply,
    this.shopReplyAt,
    this.shopReplierId,
    this.reviewMedia = const [],
  });

  /// Factory constructor from JSON
  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      id: json['id'] as String,
      productId:
          json['product_id'] as String? ?? json['productId'] as String? ?? '',
      userId: json['user_id'] as String? ?? json['userId'] as String? ?? '',
      orderDetailId:
          json['order_detail_id'] as String? ??
          json['orderDetailId'] as String? ??
          '',
      rating: json['rating'] as int? ?? 5,
      comment: json['comment'] as String?,
      isApproved:
          json['is_approved'] as bool? ?? json['isApproved'] as bool? ?? true,
      reviewTime: json['review_time'] != null
          ? DateTime.parse(json['review_time'] as String)
          : json['reviewTime'] != null
          ? DateTime.parse(json['reviewTime'] as String)
          : null,
      lastEditedTime: json['last_edited_time'] != null
          ? DateTime.parse(json['last_edited_time'] as String)
          : json['lastEditedTime'] != null
          ? DateTime.parse(json['lastEditedTime'] as String)
          : null,
      shopReply: json['shop_reply'] as String? ?? json['shopReply'] as String?,
      shopReplyAt: json['shop_reply_at'] != null
          ? DateTime.parse(json['shop_reply_at'] as String)
          : json['shopReplyAt'] != null
          ? DateTime.parse(json['shopReplyAt'] as String)
          : null,
      shopReplierId:
          json['shop_replier_id'] as String? ??
          json['shopReplierId'] as String?,
      reviewMedia: json['review_media'] != null
          ? (json['review_media'] as List)
                .map(
                  (m) => ReviewMediaModel.fromJson(m as Map<String, dynamic>),
                )
                .toList()
          : json['reviewMedia'] != null
          ? (json['reviewMedia'] as List)
                .map(
                  (m) => ReviewMediaModel.fromJson(m as Map<String, dynamic>),
                )
                .toList()
          : [],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'user_id': userId,
      'order_detail_id': orderDetailId,
      'rating': rating,
      'comment': comment,
      'is_approved': isApproved,
      'review_time': reviewTime?.toIso8601String(),
      'last_edited_time': lastEditedTime?.toIso8601String(),
      'shop_reply': shopReply,
      'shop_reply_at': shopReplyAt?.toIso8601String(),
      'shop_replier_id': shopReplierId,
      'review_media': reviewMedia.map((m) => m.toJson()).toList(),
    };
  }

  /// Kiểm tra có shop reply không
  bool hasShopReply() {
    return shopReply != null && shopReply!.isNotEmpty;
  }

  /// Copy with
  ProductReviewModel copyWith({
    String? id,
    String? productId,
    String? userId,
    String? orderDetailId,
    int? rating,
    String? comment,
    bool? isApproved,
    DateTime? reviewTime,
    DateTime? lastEditedTime,
    String? shopReply,
    DateTime? shopReplyAt,
    String? shopReplierId,
    List<ReviewMediaModel>? reviewMedia,
  }) {
    return ProductReviewModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      userId: userId ?? this.userId,
      orderDetailId: orderDetailId ?? this.orderDetailId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      isApproved: isApproved ?? this.isApproved,
      reviewTime: reviewTime ?? this.reviewTime,
      lastEditedTime: lastEditedTime ?? this.lastEditedTime,
      shopReply: shopReply ?? this.shopReply,
      shopReplyAt: shopReplyAt ?? this.shopReplyAt,
      shopReplierId: shopReplierId ?? this.shopReplierId,
      reviewMedia: reviewMedia ?? this.reviewMedia,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    userId,
    orderDetailId,
    rating,
    comment,
    isApproved,
    reviewTime,
    lastEditedTime,
    shopReply,
    shopReplyAt,
    shopReplierId,
    reviewMedia,
  ];

  @override
  String toString() {
    return 'ProductReviewModel(id: $id, rating: $rating, hasShopReply: ${hasShopReply()})';
  }
}

/// 📷 Review Media Model - Ảnh/Video của đánh giá
class ReviewMediaModel extends Equatable {
  final String id; // UUID as String
  final String reviewId; // UUID as String
  final String mediaType; // IMAGE hoặc VIDEO
  final String mediaUrl;
  final int displayOrder;

  const ReviewMediaModel({
    required this.id,
    required this.reviewId,
    required this.mediaType,
    required this.mediaUrl,
    this.displayOrder = 0,
  });

  factory ReviewMediaModel.fromJson(Map<String, dynamic> json) {
    return ReviewMediaModel(
      id: json['id'] as String,
      reviewId:
          json['review_id'] as String? ?? json['reviewId'] as String? ?? '',
      mediaType:
          json['media_type'] as String? ??
          json['mediaType'] as String? ??
          'IMAGE',
      mediaUrl:
          json['media_url'] as String? ?? json['mediaUrl'] as String? ?? '',
      displayOrder:
          json['display_order'] as int? ?? json['displayOrder'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'review_id': reviewId,
      'media_type': mediaType,
      'media_url': mediaUrl,
      'display_order': displayOrder,
    };
  }

  @override
  List<Object?> get props => [id, reviewId, mediaType, mediaUrl, displayOrder];
}
