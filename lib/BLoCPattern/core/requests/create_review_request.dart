/// 📝 Create Review Request
///
/// Model gửi lên khi tạo đánh giá mới
class CreateReviewRequest {
  final int rating; // 1-5
  final String? comment;
  final String orderDetailId; // UUID
  final List<MediaRequest>? mediaList;

  CreateReviewRequest({
    required this.rating,
    this.comment,
    required this.orderDetailId,
    this.mediaList,
  });

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      if (comment != null && comment!.isNotEmpty) 'comment': comment,
      'orderDetailId': orderDetailId,
      if (mediaList != null && mediaList!.isNotEmpty)
        'mediaList': mediaList!.map((e) => e.toJson()).toList(),
    };
  }
}

/// 📸 Media Request
class MediaRequest {
  final String mediaType; // "IMAGE" or "VIDEO"
  final String mediaUrl;

  MediaRequest({required this.mediaType, required this.mediaUrl});

  Map<String, dynamic> toJson() {
    return {'mediaType': mediaType, 'mediaUrl': mediaUrl};
  }
}
