import 'package:json_annotation/json_annotation.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

part 'get_non_customer_users_response.g.dart';

/// 📝 Response DTO cho danh sách users không phải CUSTOMER role
///
/// Wrapper chứa thông tin phân trang và danh sách users
@JsonSerializable()
class GetNonCustomerUsersResponse {
  /// Danh sách users không phải CUSTOMER role
  @JsonKey(name: 'users')
  final List<UserModel> users;

  /// Tổng số lượng users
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

  /// Có phải trang cuối cùng không
  @JsonKey(name: 'isLastPage')
  final bool isLastPage;

  GetNonCustomerUsersResponse({
    required this.users,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.isLastPage,
  });

  factory GetNonCustomerUsersResponse.fromJson(Map<String, dynamic> json) =>
      _$GetNonCustomerUsersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetNonCustomerUsersResponseToJson(this);

  /// 💾 Convert to JSON for caching (deep conversion)
  /// Hive cần Map<String, dynamic> thuần túy, không chứa custom objects
  Map<String, dynamic> toJsonForCache() {
    return {
      'users': users.map((user) => user.toJson()).toList(),
      'totalElements': totalElements,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'pageSize': pageSize,
      'isLastPage': isLastPage,
    };
  }

  @override
  String toString() {
    return 'GetNonCustomerUsersResponse(users: ${users.length}, totalElements: $totalElements, totalPages: $totalPages, currentPage: $currentPage, pageSize: $pageSize, isLastPage: $isLastPage)';
  }
}
