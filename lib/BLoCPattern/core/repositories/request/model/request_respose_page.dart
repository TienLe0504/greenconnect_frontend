import 'request_model.dart';

/// Page Response cho Order Requests
class PageOrderRequestResponse {
  final List<OrderRequestModel> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;

  PageOrderRequestResponse({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.first,
  });

  factory PageOrderRequestResponse.fromJson(Map<String, dynamic> json) {
    return PageOrderRequestResponse(
      content: (json['content'] as List<dynamic>)
          .map(
            (item) => OrderRequestModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      pageNumber: json['number'] as int,
      pageSize: json['size'] as int,
      totalElements: json['totalElements'] as int,
      totalPages: json['totalPages'] as int,
      last: json['last'] as bool,
      first: json['first'] as bool,
    );
  }

  bool get hasNextPage => !last;
  bool get hasPreviousPage => !first;
}
