import 'package:equatable/equatable.dart';

/// 📋 Request để lấy danh sách khách hàng (CUSTOMER role)
///
/// Tương ứng với GetCustomersRequest trong backend
class GetCustomersRequest extends Equatable {
  final int pageNumber;
  final int pageSize;
  final String sort;
  final String sortDirection;

  const GetCustomersRequest({
    this.pageNumber = 0,
    this.pageSize = 10,
    this.sort = 'createdAt',
    this.sortDirection = 'DESC',
  });

  /// Convert sang Map để gửi lên API
  Map<String, dynamic> toJson() {
    return {
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'sort': sort,
      'sortDirection': sortDirection,
    };
  }

  @override
  List<Object?> get props => [pageNumber, pageSize, sort, sortDirection];
}
