import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart'
    as review_model;

/// 📦 Admin Review Response - Thông tin đầy đủ về review cho Admin
class AdminReviewResponse {
  final ProductInfo product;
  final ReviewInfo review;
  final UserInfo user;
  final ShopReplyInfo? shopReply;

  const AdminReviewResponse({
    required this.product,
    required this.review,
    required this.user,
    this.shopReply,
  });

  factory AdminReviewResponse.fromJson(Map<String, dynamic> json) {
    return AdminReviewResponse(
      product: ProductInfo.fromJson(json['product'] as Map<String, dynamic>),
      review: ReviewInfo.fromJson(json['review'] as Map<String, dynamic>),
      user: UserInfo.fromJson(json['user'] as Map<String, dynamic>),
      shopReply: json['shopReply'] != null
          ? ShopReplyInfo.fromJson(json['shopReply'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'review': review.toJson(),
      'user': user.toJson(),
      if (shopReply != null) 'shopReply': shopReply!.toJson(),
    };
  }
}

/// 📦 Product Info
class ProductInfo {
  final String productId;
  final String productName;
  final String? productImageUrl;
  final double price;
  final String unit;

  const ProductInfo({
    required this.productId,
    required this.productName,
    this.productImageUrl,
    required this.price,
    required this.unit,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) {
    return ProductInfo(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productImageUrl: json['productImageUrl'] as String?,
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'productImageUrl': productImageUrl,
      'price': price,
      'unit': unit,
    };
  }
}

/// ⭐ Review Info
class ReviewInfo {
  final String reviewId;
  final int rating;
  final String? comment;
  final DateTime reviewTime;
  final List<MediaInfo> mediaList;

  const ReviewInfo({
    required this.reviewId,
    required this.rating,
    this.comment,
    required this.reviewTime,
    required this.mediaList,
  });

  factory ReviewInfo.fromJson(Map<String, dynamic> json) {
    return ReviewInfo(
      reviewId: json['reviewId'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      reviewTime: DateTime.parse(json['reviewTime'] as String),
      mediaList:
          (json['mediaList'] as List<dynamic>?)
              ?.map((e) => MediaInfo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reviewId': reviewId,
      'rating': rating,
      'comment': comment,
      'reviewTime': reviewTime.toIso8601String(),
      'mediaList': mediaList.map((e) => e.toJson()).toList(),
    };
  }
}

/// 👤 User Info
class UserInfo {
  final String userId;
  final String userName;
  final String? avatarUrl;

  const UserInfo({
    required this.userId,
    required this.userName,
    this.avatarUrl,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'userName': userName, 'avatarUrl': avatarUrl};
  }
}

/// 💬 Shop Reply Info
class ShopReplyInfo {
  final String content;
  final DateTime repliedAt;
  final String replierName;

  const ShopReplyInfo({
    required this.content,
    required this.repliedAt,
    required this.replierName,
  });

  factory ShopReplyInfo.fromJson(Map<String, dynamic> json) {
    return ShopReplyInfo(
      content: json['content'] as String,
      repliedAt: DateTime.parse(json['repliedAt'] as String),
      replierName: json['replierName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'repliedAt': repliedAt.toIso8601String(),
      'replierName': replierName,
    };
  }
}

/// 📷 Media Info
class MediaInfo {
  final String mediaType;
  final String mediaUrl;

  const MediaInfo({required this.mediaType, required this.mediaUrl});

  factory MediaInfo.fromJson(Map<String, dynamic> json) {
    return MediaInfo(
      mediaType: json['mediaType'] as String,
      mediaUrl: json['mediaUrl'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'mediaType': mediaType, 'mediaUrl': mediaUrl};
  }
}

/// 📄 Page Response Type (using PageResponse from product_review_model)
typedef AdminReviewPageResponse =
    review_model.PageResponse<AdminReviewResponse>;
