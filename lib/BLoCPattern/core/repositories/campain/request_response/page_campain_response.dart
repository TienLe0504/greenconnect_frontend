import 'package:equatable/equatable.dart';
import 'campain_response.dart';

/// 📄 PagePromotionCampaignResponse - Response phân trang cho danh sách campaigns
///
/// Được sử dụng bởi các endpoint pagination như:
/// - GET /promotion-campaigns/active/latest/page
/// - GET /promotion-campaigns/admin/all/latest/page
/// - v.v.
class PagePromotionCampaignResponse extends Equatable {
  final List<PromotionCampaignResponse> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isEmpty;

  const PagePromotionCampaignResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.isLast = false,
    this.isEmpty = false,
  });

  /// Convert from JSON (server response)
  factory PagePromotionCampaignResponse.fromJson(Map<String, dynamic> json) {
    final contentList = json['content'] as List? ?? [];
    return PagePromotionCampaignResponse(
      content: contentList
          .map(
            (item) => PromotionCampaignResponse.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: json['page'] as int? ?? 0,
      size: json['size'] as int? ?? 20,
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      isLast: json['isLast'] as bool? ?? false,
      isEmpty: json['isEmpty'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'content': content.map((c) => c.toJson()).toList(),
    'page': page,
    'size': size,
    'totalElements': totalElements,
    'totalPages': totalPages,
    'isLast': isLast,
    'isEmpty': isEmpty,
  };

  /// Copy with modifications
  PagePromotionCampaignResponse copyWith({
    List<PromotionCampaignResponse>? content,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isEmpty,
  }) {
    return PagePromotionCampaignResponse(
      content: content ?? this.content,
      page: page ?? this.page,
      size: size ?? this.size,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isEmpty: isEmpty ?? this.isEmpty,
    );
  }

  @override
  List<Object?> get props => [
    content,
    page,
    size,
    totalElements,
    totalPages,
    isLast,
    isEmpty,
  ];

  @override
  String toString() =>
      'PagePromotionCampaignResponse(page: $page, size: $size, totalElements: $totalElements, totalPages: $totalPages, items: ${content.length})';
}
