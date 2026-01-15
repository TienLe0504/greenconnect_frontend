import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 🔍 Response chứa danh sách khách hàng đã lọc
///
/// Tương ứng với FilterCustomersResponse trong backend
class FilterCustomersResponse {
  final List<UserModel> customers;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;

  const FilterCustomersResponse({
    required this.customers,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
  });

  /// Parse từ JSON response
  factory FilterCustomersResponse.fromJson(Map<String, dynamic> json) {
    return FilterCustomersResponse(
      customers: (json['customers'] as List<dynamic>)
          .map((user) => UserModel.fromJson(user as Map<String, dynamic>))
          .toList(),
      totalElements: json['totalElements'] as int,
      totalPages: json['totalPages'] as int,
      currentPage: json['currentPage'] as int,
      pageSize: json['pageSize'] as int,
    );
  }

  /// Convert sang Map
  Map<String, dynamic> toJson() {
    return {
      'customers': customers.map((user) => user.toJson()).toList(),
      'totalElements': totalElements,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'pageSize': pageSize,
    };
  }
}
