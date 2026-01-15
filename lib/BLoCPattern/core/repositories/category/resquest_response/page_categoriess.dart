import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

/// Paginated Category Response - Ánh xạ từ Spring Data Page<CategoryResponse>
class PageCategoryResponse extends Equatable {
  final List<CategoryModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;
  final bool empty;

  const PageCategoryResponse({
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
  factory PageCategoryResponse.fromJson(Map<String, dynamic> json) {
    return PageCategoryResponse(
      content:
          (json['content'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      page: json['number'] as int? ?? json['page'] as int? ?? 0,
      size: json['size'] as int? ?? 0,
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      last: json['last'] as bool? ?? false,
      first: json['first'] as bool? ?? false,
      empty: json['empty'] as bool? ?? false,
    );
  }

  /// Convert to JSON (for caching)
  Map<String, dynamic> toJson() {
    return {
      'content': content.map((e) => e.toJson()).toList(),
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
  PageCategoryResponse copyWith({
    List<CategoryModel>? content,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? last,
    bool? first,
    bool? empty,
  }) {
    return PageCategoryResponse(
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
    return 'PageCategoryResponse(page: $page, size: $size, total: $totalElements, pages: $totalPages)';
  }
}
