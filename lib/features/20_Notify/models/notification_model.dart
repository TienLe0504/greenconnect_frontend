// lib/features/20_Notify/models/notification_model.dart

/// Enum loại thông báo
enum NotificationType {
  order, // ✔ Đơn hàng
  support, // ✔ Hỗ trợ
  message, // ✔ Tin nhắn
  points, // ✔ Điểm tích lũy (GreenConnect)
}

/// Model cho một thông báo
class NotificationItem {
  final String id;
  final String title; // Tiêu đề thông báo
  final String content; // Nội dung thông báo
  final NotificationType type; // Loại thông báo
  final DateTime timestamp; // Thời gian nhận thông báo
  final bool isRead; // Đã đọc chưa
  final String? actionUrl; // URL để điều hướng (tùy chọn)

  NotificationItem({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionUrl,
  });

  /// Hiển thị ngày tháng năm (DD/MM/YYYY)
  String get formattedDate {
    return '${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')}/${timestamp.year}';
  }

  /// Tính toán thời gian hiển thị (ví dụ: "2 phút trước")
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return '${(difference.inDays / 7).floor()} tuần trước';
    }
  }

  /// Cắt ngắn nội dung nếu quá dài
  String get truncatedContent {
    const maxLength = 60;
    if (content.length > maxLength) {
      return '${content.substring(0, maxLength)}...';
    }
    return content;
  }

  /// CopyWith method để tạo bản sao với các field thay đổi
  NotificationItem copyWith({
    String? id,
    String? title,
    String? content,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    String? actionUrl,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      actionUrl: actionUrl ?? this.actionUrl,
    );
  }
}
