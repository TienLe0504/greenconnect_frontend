/// 🔍 Response lịch sử tìm kiếm
class SearchHistoryResponse {
  final String id;
  final String searchKeyword;
  final DateTime createdAt;

  SearchHistoryResponse({
    required this.id,
    required this.searchKeyword,
    required this.createdAt,
  });

  factory SearchHistoryResponse.fromJson(Map<String, dynamic> json) {
    return SearchHistoryResponse(
      id: json['id'] as String,
      searchKeyword: json['searchKeyword'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'searchKeyword': searchKeyword,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
