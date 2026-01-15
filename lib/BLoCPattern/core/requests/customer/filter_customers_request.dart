import 'package:equatable/equatable.dart';

/// 🔍 Request để lọc danh sách khách hàng với các tiêu chí nâng cao
///
/// Tương ứng với FilterCustomersRequest trong backend
class FilterCustomersRequest extends Equatable {
  final String? searchField;
  final String? status; // ACTIVE, INACTIVE, PENDING_ACTIVATION, BANNED
  final DateTime? startDate;
  final DateTime? endDate;
  final int pageNumber;
  final int pageSize;
  final String sortBy;
  final String sortDirection;

  const FilterCustomersRequest({
    this.searchField,
    this.status,
    this.startDate,
    this.endDate,
    this.pageNumber = 0,
    this.pageSize = 10,
    this.sortBy = 'createdAt',
    this.sortDirection = 'DESC',
  });

  /// Convert sang Map để gửi lên API
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'sortBy': sortBy,
      'sortDirection': sortDirection,
    };

    if (searchField != null && searchField!.isNotEmpty) {
      map['searchField'] = searchField;
    }

    if (status != null && status!.isNotEmpty) {
      map['status'] = status;
    }

    if (startDate != null) {
      map['startDate'] = startDate!.toIso8601String().split(
        'T',
      )[0]; // yyyy-MM-dd
    }

    if (endDate != null) {
      map['endDate'] = endDate!.toIso8601String().split('T')[0]; // yyyy-MM-dd
    }

    return map;
  }

  @override
  List<Object?> get props => [
    searchField,
    status,
    startDate,
    endDate,
    pageNumber,
    pageSize,
    sortBy,
    sortDirection,
  ];
}
