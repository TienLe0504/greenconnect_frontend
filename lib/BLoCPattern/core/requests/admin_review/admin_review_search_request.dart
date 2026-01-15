/// 🔍 Admin Review Search Request
///
/// Request DTO cho API tìm kiếm và lọc reviews (Admin)
class AdminReviewSearchRequest {
  final String? keyword;
  final String? replyStatus; // "all", "replied", "not_replied"
  final String? rating; // "all" (default), "1", "2", "3", "4", "5"
  final bool? hasMedia;
  final int pageNumber;
  final int pageSize;

  const AdminReviewSearchRequest({
    this.keyword,
    this.replyStatus,
    this.rating,
    this.hasMedia,
    this.pageNumber = 0,
    this.pageSize = 10,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {'page': pageNumber, 'size': pageSize};

    if (keyword != null && keyword!.isNotEmpty) {
      json['keyword'] = keyword;
    }

    // ✅ Backend validation: "all", "replied", "not_replied"
    if (replyStatus != null && replyStatus!.isNotEmpty) {
      json['replyStatus'] = replyStatus;
    }

    // ✅ Rating: "all" (default), "1", "2", "3", "4", "5"
    if (rating != null && rating!.isNotEmpty && rating != 'all') {
      json['rating'] = rating;
    }

    if (hasMedia != null) {
      json['hasMedia'] = hasMedia;
    }

    return json;
  }

  AdminReviewSearchRequest copyWith({
    String? keyword,
    String? replyStatus,
    String? rating,
    bool? hasMedia,
    int? pageNumber,
    int? pageSize,
  }) {
    return AdminReviewSearchRequest(
      keyword: keyword ?? this.keyword,
      replyStatus: replyStatus ?? this.replyStatus,
      rating: rating ?? this.rating,
      hasMedia: hasMedia ?? this.hasMedia,
      pageNumber: pageNumber ?? this.pageNumber,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  @override
  String toString() {
    return 'AdminReviewSearchRequest(keyword: $keyword, replyStatus: $replyStatus, rating: $rating, hasMedia: $hasMedia, page: $pageNumber, size: $pageSize)';
  }
}
