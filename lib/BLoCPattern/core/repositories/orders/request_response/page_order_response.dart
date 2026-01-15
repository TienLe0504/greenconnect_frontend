// lib/BLoCPattern/core/repositories/orders/request_response/page_order_response.dart
import 'create_order_response.dart';

/// 📄 Page Order Response - Paginated orders from backend
class PageOrderResponse {
  final List<CreateOrderResponse> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;
  final bool empty;

  const PageOrderResponse({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.first,
    required this.empty,
  });

  factory PageOrderResponse.fromJson(Map<String, dynamic> json) {
    return PageOrderResponse(
      content:
          (json['content'] as List<dynamic>?)
              ?.map(
                (e) => CreateOrderResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pageNumber: json['pageNumber'] as int? ?? 0,
      pageSize: json['pageSize'] as int? ?? 20,
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      last: json['last'] as bool? ?? false,
      first: json['first'] as bool? ?? false,
      empty: json['empty'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content.map((e) => e.toJson()).toList(),
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'last': last,
      'first': first,
      'empty': empty,
    };
  }

  /// Create empty page
  factory PageOrderResponse.empty() {
    return const PageOrderResponse(
      content: [],
      pageNumber: 0,
      pageSize: 20,
      totalElements: 0,
      totalPages: 0,
      last: true,
      first: true,
      empty: true,
    );
  }
}
