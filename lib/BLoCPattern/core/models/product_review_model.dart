/// 👤 User Info - Thông tin người đánh giá
class UserInfo {
  final String userId;
  final String fullName;
  final String? avatarUrl;

  UserInfo({required this.userId, required this.fullName, this.avatarUrl});

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      userId: json['userId'] ?? '',
      fullName: json['fullName'] ?? 'Anonymous',
      avatarUrl: json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'fullName': fullName, 'avatarUrl': avatarUrl};
  }
}

/// 📸 Media Info - Thông tin ảnh/video đánh giá
class MediaInfo {
  final String mediaType; // "IMAGE" or "VIDEO"
  final String mediaUrl;

  MediaInfo({required this.mediaType, required this.mediaUrl});

  factory MediaInfo.fromJson(Map<String, dynamic> json) {
    return MediaInfo(
      mediaType: json['mediaType'] ?? 'IMAGE',
      mediaUrl: json['mediaUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'mediaType': mediaType, 'mediaUrl': mediaUrl};
  }
}

/// 💬 Shop Reply Info - Thông tin phản hồi của shop
class ShopReplyInfo {
  final String content;
  final DateTime repliedAt;
  final String replierName;

  ShopReplyInfo({
    required this.content,
    required this.repliedAt,
    required this.replierName,
  });

  factory ShopReplyInfo.fromJson(Map<String, dynamic> json) {
    return ShopReplyInfo(
      content: json['content'] ?? '',
      repliedAt: json['repliedAt'] != null
          ? DateTime.parse(json['repliedAt'])
          : DateTime.now(),
      replierName: json['replierName'] ?? 'Shop',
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

/// ⭐ Product Review Response
///
/// Model đánh giá sản phẩm từ backend
class ProductReviewResponse {
  final String id;
  final int rating; // 1-5 (short trong Java)
  final String? comment;
  final DateTime reviewTime;
  final UserInfo user;
  final List<MediaInfo>? mediaList;
  final ShopReplyInfo? shopReply;

  ProductReviewResponse({
    required this.id,
    required this.rating,
    this.comment,
    required this.reviewTime,
    required this.user,
    this.mediaList,
    this.shopReply,
  });

  factory ProductReviewResponse.fromJson(Map<String, dynamic> json) {
    return ProductReviewResponse(
      id: json['id'] ?? '',
      rating: (json['rating'] ?? 5) is int
          ? json['rating']
          : int.tryParse(json['rating'].toString()) ?? 5,
      comment: json['comment'],
      reviewTime: json['reviewTime'] != null
          ? DateTime.parse(json['reviewTime'])
          : DateTime.now(),
      user: json['user'] != null
          ? UserInfo.fromJson(json['user'])
          : UserInfo(userId: '', fullName: 'Anonymous'),
      mediaList: json['mediaList'] != null
          ? (json['mediaList'] as List)
                .map((e) => MediaInfo.fromJson(e))
                .toList()
          : null,
      shopReply: json['shopReply'] != null
          ? ShopReplyInfo.fromJson(json['shopReply'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rating': rating,
      'comment': comment,
      'reviewTime': reviewTime.toIso8601String(),
      'user': user.toJson(),
      'mediaList': mediaList?.map((e) => e.toJson()).toList(),
      'shopReply': shopReply?.toJson(),
    };
  }

  // ✅ Helper getters để dễ dàng truy cập thông tin user
  String get userId => user.userId;
  String get fullName => user.fullName;
  String? get avatarUrl => user.avatarUrl;

  // ✅ Helper getters cho shop reply
  bool get hasShopReply => shopReply != null;
  String? get shopReplyContent => shopReply?.content;
  DateTime? get shopReplyAt => shopReply?.repliedAt;
  String? get replierName => shopReply?.replierName;
}

/// 📊 Page Response
class PageResponse<T> {
  final List<T> content;
  final int totalElements;
  final int totalPages;
  final int number; // current page
  final int size;
  final bool first;
  final bool last;
  final bool empty;

  PageResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
    required this.first,
    required this.last,
    required this.empty,
  });

  factory PageResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PageResponse(
      content: json['content'] != null
          ? (json['content'] as List)
                .map((e) => fromJsonT(e as Map<String, dynamic>))
                .toList()
          : [],
      totalElements: json['totalElements'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      number: json['number'] ?? 0,
      size: json['size'] ?? 0,
      first: json['first'] ?? true,
      last: json['last'] ?? true,
      empty: json['empty'] ?? true,
    );
  }
}
