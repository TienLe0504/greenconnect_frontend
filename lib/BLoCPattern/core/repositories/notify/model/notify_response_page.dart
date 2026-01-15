import 'package:equatable/equatable.dart';
import 'notify_response.dart';

/// Response DTO cho Notification - Dùng cho phân trang
class NotificationResponsePage extends Equatable {
  final List<NotificationResponse>? content;
  final int? pageNumber;
  final int? pageSize;
  final int? totalElements;
  final int? totalPages;
  final bool? isLast;
  final bool? isFirst;

  const NotificationResponsePage({
    this.content,
    this.pageNumber,
    this.pageSize,
    this.totalElements,
    this.totalPages,
    this.isLast,
    this.isFirst,
  });

  NotificationResponsePage copyWith({
    List<NotificationResponse>? content,
    int? pageNumber,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isFirst,
  }) {
    return NotificationResponsePage(
      content: content ?? this.content,
      pageNumber: pageNumber ?? this.pageNumber,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isFirst: isFirst ?? this.isFirst,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content?.map((e) => e.toJson()).toList(),
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'isLast': isLast,
      'isFirst': isFirst,
    };
  }

  factory NotificationResponsePage.fromJson(Map<String, dynamic> json) {
    return NotificationResponsePage(
      content: (json['content'] as List<dynamic>?)
          ?.map((e) => NotificationResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      pageNumber: json['number'] as int?, // Spring Boot uses 'number'
      pageSize: json['size'] as int?, // Spring Boot uses 'size'
      totalElements: json['totalElements'] as int?,
      totalPages: json['totalPages'] as int?,
      isLast: json['last'] as bool?, // Spring Boot uses 'last'
      isFirst: json['first'] as bool?, // Spring Boot uses 'first'
    );
  }

  @override
  List<Object?> get props => [
    content,
    pageNumber,
    pageSize,
    totalElements,
    totalPages,
    isLast,
    isFirst,
  ];
}
