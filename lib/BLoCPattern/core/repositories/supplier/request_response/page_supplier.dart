import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';

/// Paginated Supplier Response - Ánh xạ từ Spring Data Page<SupplierResponse>
class PageSupplierResponse extends Equatable {
  final List<SupplierModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;
  final bool empty;

  const PageSupplierResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.first,
    required this.empty,
  });

  /// Factory constructor from JSON (API Response)
  factory PageSupplierResponse.fromJson(Map<String, dynamic> json) {
    return PageSupplierResponse(
      content:
          (json['content'] as List<dynamic>?)
              ?.map(
                (item) => SupplierModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      page: json['number'] as int? ?? json['page'] as int? ?? 0,
      size: json['size'] as int? ?? 0,
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      last: json['last'] as bool? ?? true,
      first: json['first'] as bool? ?? true,
      empty: json['empty'] as bool? ?? true,
    );
  }

  /// Convert to JSON (for caching)
  Map<String, dynamic> toJson() {
    return {
      'content': content.map((item) => item.toJson()).toList(),
      'number': page,
      'size': size,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'last': last,
      'first': first,
      'empty': empty,
    };
  }

  /// Copy with
  PageSupplierResponse copyWith({
    List<SupplierModel>? content,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? last,
    bool? first,
    bool? empty,
  }) {
    return PageSupplierResponse(
      content: content ?? this.content,
      page: page ?? this.page,
      size: size ?? this.size,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      last: last ?? this.last,
      first: first ?? this.first,
      empty: empty ?? this.empty,
    );
  }

  /// Check if has next page
  bool get hasNextPage => !last && page < totalPages - 1;

  /// Check if has previous page
  bool get hasPreviousPage => !first && page > 0;

  @override
  List<Object?> get props => [
    content,
    page,
    size,
    totalElements,
    totalPages,
    last,
    first,
    empty,
  ];

  @override
  String toString() {
    return 'PageSupplierResponse(page: $page, size: $size, total: $totalElements, pages: $totalPages)';
  }
}
