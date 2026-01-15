import 'package:json_annotation/json_annotation.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

part 'update_user_status_response.g.dart';

/// Response DTO sau khi cập nhật trạng thái tài khoản user.
/// Chứa thông tin user và trạng thái mới sau khi cập nhật
@JsonSerializable()
class UpdateUserStatusResponse {
  /// Thông tin user đã được cập nhật
  final UserModel user;

  /// Trạng thái cũ trước khi cập nhật
  final String previousStatus;

  /// Trạng thái mới sau khi cập nhật
  final String newStatus;

  /// Lý do thay đổi trạng thái
  final String? reason;

  /// Thời gian thực hiện thay đổi
  final String updatedAt;

  /// Email của admin/support thực hiện thay đổi
  final String updatedBy;

  UpdateUserStatusResponse({
    required this.user,
    required this.previousStatus,
    required this.newStatus,
    this.reason,
    required this.updatedAt,
    required this.updatedBy,
  });

  factory UpdateUserStatusResponse.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserStatusResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserStatusResponseToJson(this);
}
