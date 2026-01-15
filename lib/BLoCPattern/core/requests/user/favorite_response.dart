import 'package:json_annotation/json_annotation.dart';

part 'favorite_response.g.dart';

/// 💖 Favorite Response - Sản phẩm yêu thích của user
@JsonSerializable()
class FavoriteResponse {
  /// ID của favorite
  @JsonKey(name: 'id')
  final String id;

  /// ID sản phẩm
  @JsonKey(name: 'productId')
  final String productId;

  FavoriteResponse({required this.id, required this.productId});

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$FavoriteResponseToJson(this);

  /// Convert from JSON
  factory FavoriteResponse.fromJson(Map<String, dynamic> json) =>
      _$FavoriteResponseFromJson(json);

  @override
  String toString() => 'FavoriteResponse(id: $id, productId: $productId)';
}
