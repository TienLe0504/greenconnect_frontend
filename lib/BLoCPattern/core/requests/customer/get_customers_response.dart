import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 📋 Response chứa danh sách khách hàng
///
/// Tương ứng với GetCustomersResponse trong backend
class GetCustomersResponse {
  final List<UserModel> customers;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;

  const GetCustomersResponse({
    required this.customers,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.isLastPage,
  });

  /// Parse từ JSON response
  factory GetCustomersResponse.fromJson(Map<String, dynamic> json) {
    return GetCustomersResponse(
      customers: (json['customers'] as List<dynamic>)
          .map((user) => UserModel.fromJson(user as Map<String, dynamic>))
          .toList(),
      totalElements: json['totalElements'] as int,
      totalPages: json['totalPages'] as int,
      currentPage: json['currentPage'] as int,
      pageSize: json['pageSize'] as int,
      isLastPage: json['isLastPage'] as bool,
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
      'isLastPage': isLastPage,
    };
  }
}
