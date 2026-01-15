// // lib/manage/notifications/models/notification_model.dart

// // Dùng tên AppNotification để tránh trùng lặp với class Notification của Flutter
// class AppNotification {
//   final String id;
//   final String userId;
//   final String type; // ENUM: order, message, refund, review...
//   final String title;
//   final String message;
//   final String? link;
//   bool isRead; // Để có thể cập nhật
//   final DateTime createdAt;

//   AppNotification({
//     required this.id,
//     required this.userId,
//     required this.type,
//     required this.title,
//     required this.message,
//     this.link,
//     required this.isRead,
//     required this.createdAt,
//   });
// }
