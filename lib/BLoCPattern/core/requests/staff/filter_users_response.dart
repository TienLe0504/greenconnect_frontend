import 'package:json_annotation/json_annotation.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

part 'filter_users_response.g.dart';

/// 📝 Response DTO cho danh sách users đã lọc
///
/// Wrapper chứa thông tin phân trang và danh sách users lọc
@JsonSerializable()
class FilterUsersResponse {
  /// Danh sách users đã lọc
  @JsonKey(name: 'users')
  final List<UserModel> users;

  /// Tổng số lượng users tìm thấy
  @JsonKey(name: 'totalElements')
  final int totalElements;

  /// Tổng số trang
  @JsonKey(name: 'totalPages')
  final int totalPages;

  /// Trang hiện tại (0-indexed)
  @JsonKey(name: 'currentPage')
  final int currentPage;

  /// Số lượng records trên trang
  @JsonKey(name: 'pageSize')
  final int pageSize;

  FilterUsersResponse({
    required this.users,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
  });

  factory FilterUsersResponse.fromJson(Map<String, dynamic> json) =>
      _$FilterUsersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FilterUsersResponseToJson(this);

  /// 💾 Convert to JSON for caching (deep conversion)
  /// Hive cần Map<String, dynamic> thuần túy, không chứa custom objects
  Map<String, dynamic> toJsonForCache() {
    return {
      'users': users.map((user) => user.toJson()).toList(),
      'totalElements': totalElements,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'pageSize': pageSize,
    };
  }

  @override
  String toString() {
    return 'FilterUsersResponse(users: ${users.length}, totalElements: $totalElements, totalPages: $totalPages, currentPage: $currentPage, pageSize: $pageSize)';
  }
}
