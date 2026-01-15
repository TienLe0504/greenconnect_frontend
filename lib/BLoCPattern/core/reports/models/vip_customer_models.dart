// 👑 VIP Customer Models - Paginated Response
// Endpoint: GET /api/reports/analytical/vip-customers
//
// Query Parameters:
// - preset: SEVEN_DAYS, THIRTY_DAYS, NINETY_DAYS, THIS_YEAR, CUSTOM
// - startDate: yyyy-MM-dd (required if preset=CUSTOM)
// - endDate: yyyy-MM-dd (required if preset=CUSTOM)
// - page: 0-indexed (default: 0)
// - size: default 10

import 'package:json_annotation/json_annotation.dart';

part 'vip_customer_models.g.dart';

/// Paginated response từ backend
@JsonSerializable(explicitToJson: true)
class VipCustomerPageResponse {
  final List<VipCustomerData> content;
  final int totalElements;
  final int totalPages;
  final int size;
  final int number; // Current page (0-indexed)
  final int numberOfElements;
  final bool first;
  final bool last;
  final bool empty;

  VipCustomerPageResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.size,
    required this.number,
    required this.numberOfElements,
    required this.first,
    required this.last,
    required this.empty,
  });

  factory VipCustomerPageResponse.fromJson(Map<String, dynamic> json) =>
      _$VipCustomerPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VipCustomerPageResponseToJson(this);
}

/// VIP Customer data model
@JsonSerializable()
class VipCustomerData {
  final String customerId;
  final String name;
  final String email;
  final double totalSpent;
  final int orderCount;
  final double averageRating;

  VipCustomerData({
    required this.customerId,
    required this.name,
    required this.email,
    required this.totalSpent,
    required this.orderCount,
    required this.averageRating,
  });

  factory VipCustomerData.fromJson(Map<String, dynamic> json) =>
      _$VipCustomerDataFromJson(json);

  Map<String, dynamic> toJson() => _$VipCustomerDataToJson(this);
}

/// Date range preset enum
enum DateRangePreset {
  @JsonValue('SEVEN_DAYS')
  sevenDays,
  @JsonValue('THIRTY_DAYS')
  thirtyDays,
  @JsonValue('NINETY_DAYS')
  ninetyDays,
  @JsonValue('THIS_YEAR')
  thisYear,
  @JsonValue('CUSTOM')
  custom,
}

extension DateRangePresetExtension on DateRangePreset {
  String get value {
    switch (this) {
      case DateRangePreset.sevenDays:
        return 'SEVEN_DAYS';
      case DateRangePreset.thirtyDays:
        return 'THIRTY_DAYS';
      case DateRangePreset.ninetyDays:
        return 'NINETY_DAYS';
      case DateRangePreset.thisYear:
        return 'THIS_YEAR';
      case DateRangePreset.custom:
        return 'CUSTOM';
    }
  }

  String get label {
    switch (this) {
      case DateRangePreset.sevenDays:
        return '7 ngày gần nhất';
      case DateRangePreset.thirtyDays:
        return '30 ngày gần nhất';
      case DateRangePreset.ninetyDays:
        return '90 ngày gần nhất';
      case DateRangePreset.thisYear:
        return 'Năm nay';
      case DateRangePreset.custom:
        return 'Tùy chỉnh';
    }
  }
}
