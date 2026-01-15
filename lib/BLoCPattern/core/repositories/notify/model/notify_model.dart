import 'package:equatable/equatable.dart';

/// Enum cho phân loại người nhận thông báo
enum NotificationRecipient { customer, staff, admin }

/// Đại diện cho một thông báo gửi tới người dùng
/// (đơn hàng, tin nhắn, hoàn tiền, đánh giá, v.v.)
class Notification extends Equatable {
  final String? id;
  final String? userId; // User nhận thông báo
  final String? type; // order, message, refund, review, etc.
  final String? title;
  final String? message;
  final String? link; // URL để mở chi tiết (VD: /order/12345)
  final NotificationRecipient recipient;
  final DateTime? createdAt;

  const Notification({
    this.id,
    this.userId,
    this.type,
    this.title,
    this.message,
    this.link,
    this.recipient = NotificationRecipient.customer,
    this.createdAt,
  });

  Notification copyWith({
    String? id,
    String? userId,
    String? type,
    String? title,
    String? message,
    String? link,
    NotificationRecipient? recipient,
    DateTime? createdAt,
  }) {
    return Notification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      link: link ?? this.link,
      recipient: recipient ?? this.recipient,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'title': title,
      'message': message,
      'link': link,
      'recipient': recipient.toString().split('.').last,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] as String?,
      userId: json['userId'] as String?,
      type: json['type'] as String?,
      title: json['title'] as String?,
      message: json['message'] as String?,
      link: json['link'] as String?,
      recipient: _parseRecipient(json['recipient']),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  static NotificationRecipient _parseRecipient(dynamic value) {
    if (value == null) return NotificationRecipient.customer;
    final stringValue = value.toString().toLowerCase();
    switch (stringValue) {
      case 'staff':
        return NotificationRecipient.staff;
      case 'admin':
        return NotificationRecipient.admin;
      default:
        return NotificationRecipient.customer;
    }
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    type,
    title,
    message,
    link,
    recipient,
    createdAt,
  ];
}
