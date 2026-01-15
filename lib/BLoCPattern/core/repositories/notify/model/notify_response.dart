import 'package:equatable/equatable.dart';

/// Response DTO cho Notification
class NotificationResponse extends Equatable {
  final String? id;
  final String? userId;
  final int? userCode; // Mã code của user gửi thông báo
  final String? type;
  final String? title;
  final String? message;
  final String? link;
  final String? recipient;
  final bool? isRead;
  final DateTime? createdAt;

  const NotificationResponse({
    this.id,
    this.userId,
    this.userCode,
    this.type,
    this.title,
    this.message,
    this.link,
    this.recipient,
    this.isRead,
    this.createdAt,
  });

  NotificationResponse copyWith({
    String? id,
    String? userId,
    int? userCode,
    String? type,
    String? title,
    String? message,
    String? link,
    String? recipient,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationResponse(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userCode: userCode ?? this.userCode,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      link: link ?? this.link,
      recipient: recipient ?? this.recipient,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userCode': userCode,
      'type': type,
      'title': title,
      'message': message,
      'link': link,
      'recipient': recipient,
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      id: json['id'] as String?,
      userId: json['userId'] as String?,
      userCode: json['userCode'] as int?,
      type: json['type'] as String?,
      title: json['title'] as String?,
      message: json['message'] as String?,
      link: json['link'] as String?,
      recipient: json['recipient'] as String?,
      isRead: json['isRead'] as bool?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    userCode,
    type,
    title,
    message,
    link,
    recipient,
    isRead,
    createdAt,
  ];
}
