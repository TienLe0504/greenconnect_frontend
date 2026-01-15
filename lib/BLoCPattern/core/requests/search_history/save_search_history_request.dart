/// 💾 Request lưu lịch sử tìm kiếm
class SaveSearchHistoryRequest {
  final String searchKeyword;

  SaveSearchHistoryRequest({required this.searchKeyword});

  Map<String, dynamic> toJson() {
    return {'searchKeyword': searchKeyword.trim()};
  }
}
