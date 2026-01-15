import 'request_model.dart';

/// Page Response for Order Requests - Server response format
class OrderRequestPageResponse {
  final List<OrderRequestModel> content;
  final int totalElements;
  final int totalPages;
  final int size;
  final int number; // Current page number

  OrderRequestPageResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.size,
    required this.number,
  });

  factory OrderRequestPageResponse.fromJson(Map<String, dynamic> json) {
    return OrderRequestPageResponse(
      content:
          (json['content'] as List<dynamic>?)
              ?.map(
                (item) =>
                    OrderRequestModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      size: json['size'] as int? ?? 20,
      number: json['number'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content.map((item) => item.toJson()).toList(),
      'totalElements': totalElements,
      'totalPages': totalPages,
      'size': size,
      'number': number,
    };
  }

  bool get isEmpty => content.isEmpty;
  bool get isNotEmpty => content.isNotEmpty;
  bool get hasMore => number < totalPages - 1;
}
