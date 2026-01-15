import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';

/// 📄 Paginated Voucher Response - Ánh xạ từ Spring Data Page<VoucherResponse>
class PageVoucherResponse extends Equatable {
  final List<VoucherResponse> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;
  final bool empty;

  const PageVoucherResponse({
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
  factory PageVoucherResponse.fromJson(Map<String, dynamic> json) {
    return PageVoucherResponse(
      content:
          (json['content'] as List<dynamic>?)
              ?.map(
                (item) =>
                    VoucherResponse.fromJson(item as Map<String, dynamic>),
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
      'content': content.map((v) => v.toJson()).toList(),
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
  PageVoucherResponse copyWith({
    List<VoucherResponse>? content,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? last,
    bool? first,
    bool? empty,
  }) {
    return PageVoucherResponse(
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
    return 'PageVoucherResponse(page: $page, size: $size, total: $totalElements, pages: $totalPages)';
  }
}

/// 📄 Paginated Voucher With Usage Response - Ánh xạ từ Spring Data Page<VoucherWithUsageResponse>
class PageVoucherWithUsageResponse extends Equatable {
  final List<VoucherWithUsageResponse> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;
  final bool empty;

  const PageVoucherWithUsageResponse({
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
  factory PageVoucherWithUsageResponse.fromJson(Map<String, dynamic> json) {
    return PageVoucherWithUsageResponse(
      content:
          (json['content'] as List<dynamic>?)
              ?.map(
                (item) => VoucherWithUsageResponse.fromJson(
                  item as Map<String, dynamic>,
                ),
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
      'content': content.map((v) => v.toJson()).toList(),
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
  PageVoucherWithUsageResponse copyWith({
    List<VoucherWithUsageResponse>? content,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? last,
    bool? first,
    bool? empty,
  }) {
    return PageVoucherWithUsageResponse(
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
    return 'PageVoucherWithUsageResponse(page: $page, size: $size, total: $totalElements, pages: $totalPages)';
  }
}
