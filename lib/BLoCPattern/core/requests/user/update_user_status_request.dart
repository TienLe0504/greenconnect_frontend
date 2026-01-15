import 'package:json_annotation/json_annotation.dart';

part 'update_user_status_request.g.dart';

/// Request DTO để cập nhật trạng thái tài khoản user (ACTIVE/INACTIVE).
/// ADMIN và CUSTOMER_SUPPORT sử dụng để kích hoạt hoặc vô hiệu hóa tài khoản
@JsonSerializable()
class UpdateUserStatusRequest {
  /// Trạng thái mới của tài khoản.
  /// Chỉ cho phép: ACTIVE hoặc INACTIVE
  /// ⚠️ Không cho phép set PENDING_ACTIVATION hoặc BANNED qua endpoint này
  final String status;

  /// Lý do thay đổi trạng thái (optional).
  /// Nên ghi rõ lý do khi vô hiệu hóa tài khoản
  /// Ví dụ: "Vi phạm chính sách", "Yêu cầu của khách hàng", "Tài khoản spam"
  final String? reason;

  UpdateUserStatusRequest({required this.status, this.reason});

  factory UpdateUserStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserStatusRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserStatusRequestToJson(this);
}
