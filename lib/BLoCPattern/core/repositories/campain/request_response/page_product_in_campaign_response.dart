import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/PageProductInCampaignResponse.dart';

/// 📄 Page response cho danh sách ProductInCampaignResponse
///
/// Dùng cho API: GET /promotion-campaigns/{campaignId}/products/page
class PageProductInCampaignResponse {
  final List<ProductInCampaignResponse> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;
  final bool empty;

  PageProductInCampaignResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.first,
    required this.empty,
  });

  factory PageProductInCampaignResponse.fromJson(Map<String, dynamic> json) {
    return PageProductInCampaignResponse(
      content: (json['content'] as List<dynamic>)
          .map(
            (item) => ProductInCampaignResponse.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      page:
          (json['number'] ?? json['page'] ?? 0)
              as int, // Spring Boot uses 'number', fallback to 'page'
      size: (json['size'] ?? 10) as int,
      totalElements: (json['totalElements'] ?? 0) as int,
      totalPages: (json['totalPages'] ?? 1) as int,
      last: (json['last'] ?? true) as bool,
      first: (json['first'] ?? true) as bool,
      empty: (json['empty'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() => {
    'content': content.map((item) => item.toJson()).toList(),
    'page': page,
    'size': size,
    'totalElements': totalElements,
    'totalPages': totalPages,
    'last': last,
    'first': first,
    'empty': empty,
  };

  @override
  String toString() =>
      'PageProductInCampaignResponse(page: $page, size: $size, total: $totalElements, items: ${content.length})';
}
