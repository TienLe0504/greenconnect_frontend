import 'package:equatable/equatable.dart';

/// Bảng trung gian lưu trữ người nhận và trạng thái đọc của từng thông báo
/// Cho phép 1 notification gửi đến nhiều user, mỗi user có trạng thái đọc riêng
class NotificationRecipientEntity extends Equatable {
  final String? id;

  /// Thông báo (1 notification có nhiều recipients)
  final String? notificationId;

  /// User nhận thông báo
  final String? userId;

  /// Trạng thái đã đọc của user này
  final bool isRead;

  /// Thời điểm user đọc thông báo (null nếu chưa đọc)
  final DateTime? readAt;

  /// Thời điểm tạo recipient (khi gửi thông báo cho user này)
  final DateTime? createdAt;

  const NotificationRecipientEntity({
    this.id,
    this.notificationId,
    this.userId,
    this.isRead = false,
    this.readAt,
    this.createdAt,
  });

  NotificationRecipientEntity copyWith({
    String? id,
    String? notificationId,
    String? userId,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
  }) {
    return NotificationRecipientEntity(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'notificationId': notificationId,
      'userId': userId,
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory NotificationRecipientEntity.fromJson(Map<String, dynamic> json) {
    return NotificationRecipientEntity(
      id: json['id'] as String?,
      notificationId: json['notificationId'] as String?,
      userId: json['userId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      readAt: json['readAt'] != null
          ? DateTime.parse(json['readAt'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    notificationId,
    userId,
    isRead,
    readAt,
    createdAt,
  ];
}
