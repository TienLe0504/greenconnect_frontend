import 'package:json_annotation/json_annotation.dart';

part 'get_non_customer_users_request.g.dart';

/// 📝 Request DTO để lấy danh sách users không phải CUSTOMER role
///
/// Admin sử dụng endpoint này để lấy danh sách tất cả staff
/// (ORDER_MANAGER, PRODUCT_MANAGER, etc.)
@JsonSerializable()
class GetNonCustomerUsersRequest {
  /// Trang (page number) - từ 0 trở đi.
  /// Giá trị mặc định: 0
  @JsonKey(name: 'pageNumber')
  final int pageNumber;

  /// Số lượng records trên mỗi trang.
  /// Giá trị mặc định: 2 (for testing)
  @JsonKey(name: 'pageSize')
  final int pageSize;

  /// Trường để sắp xếp (sort field).
  /// Giá trị mặc định: createdAt
  /// Các giá trị hợp lệ: id, email, fullName, createdAt, updatedAt
  @JsonKey(name: 'sort')
  final String sort;

  /// Hướng sắp xếp (ASC hoặc DESC).
  /// Giá trị mặc định: DESC (giảm dần, mới nhất trước)
  @JsonKey(name: 'sortDirection')
  final String sortDirection;

  GetNonCustomerUsersRequest({
    this.pageNumber = 0,
    this.pageSize = 2, // Test với 2 users mỗi trang
    this.sort = 'createdAt',
    this.sortDirection = 'DESC',
  });

  factory GetNonCustomerUsersRequest.fromJson(Map<String, dynamic> json) =>
      _$GetNonCustomerUsersRequestFromJson(json);

  Map<String, dynamic> toJson() => _$GetNonCustomerUsersRequestToJson(this);

  @override
  String toString() {
    return 'GetNonCustomerUsersRequest(pageNumber: $pageNumber, pageSize: $pageSize, sort: $sort, sortDirection: $sortDirection)';
  }
}
