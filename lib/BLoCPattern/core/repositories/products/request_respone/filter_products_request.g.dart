// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_products_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilterProductsRequest _$FilterProductsRequestFromJson(
        Map<String, dynamic> json) =>
    FilterProductsRequest(
      categoryIds: (json['categoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      supplierIds: (json['supplierIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      priceRange: json['priceRange'] as String?,
      isNew: json['isNew'] as bool?,
      isBestSeller: json['isBestSeller'] as bool?,
      isOnSale: json['isOnSale'] as bool?,
      isFeatured: json['isFeatured'] as bool?,
      isHighRating: json['isHighRating'] as bool?,
      campaignSlug: json['campaignSlug'] as String?,
      sortBy: json['sortBy'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 10,
    );

Map<String, dynamic> _$FilterProductsRequestToJson(
        FilterProductsRequest instance) =>
    <String, dynamic>{
      'categoryIds': instance.categoryIds,
      'supplierIds': instance.supplierIds,
      'priceRange': instance.priceRange,
      'isNew': instance.isNew,
      'isBestSeller': instance.isBestSeller,
      'isOnSale': instance.isOnSale,
      'isFeatured': instance.isFeatured,
      'isHighRating': instance.isHighRating,
      'campaignSlug': instance.campaignSlug,
      'sortBy': instance.sortBy,
      'isActive': instance.isActive,
      'page': instance.page,
      'size': instance.size,
    };
