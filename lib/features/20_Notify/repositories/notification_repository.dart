import 'package:green_connect/features/20_Notify/models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationItem>> fetchNotifications({
    required int page,
    required int pageSize,
  });
}

class NotificationRepositoryImpl implements NotificationRepository {
  // Mock data - sau này thay bằng API call
  static final List<NotificationItem> _mockNotifications = [
    // ✅ Thông báo với nội dung DÀI để test dropdown
    // NotificationItem(
    //   id: '0-long-1',
    //   title: 'Chính sách Bảo hành Toàn Diện',
    //   content:
    //       'Chúng tôi rất vui mừng thông báo rằng Green Connect đã nâng cấp chính sách bảo hành cho tất cả các sản phẩm sinh thái. Bây giờ, mọi sản phẩm bạn mua sẽ được bảo hành toàn diện trong 24 tháng, bao gồm lỗi kỹ thuật, hư hỏng do sử dụng bình thường và các vấn đề về chất lượng. Ngoài ra, chúng tôi còn cung cấp dịch vụ sửa chữa miễn phí cho các sản phẩm trong 12 tháng đầu tiên. Hãy liên hệ với đội hỗ trợ của chúng tôi nếu bạn có bất kỳ câu hỏi nào.',
    //   type: NotificationType.support,
    //   timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
    //   isRead: false,
    //   actionUrl: '/support',
    // ),
    // NotificationItem(
    //   id: '0-long-2',
    //   title: 'Khuyến mãi Mùa Hè Đặc Biệt 2025',
    //   content:
    //       'Mừng khai mạc mùa hè, Green Connect mang đến cho bạn chương trình khuyến mãi lớn nhất trong năm với giảm giá lên đến 50% cho tất cả các danh mục sản phẩm. Các sản phẩm được chọn lọc kỹ lưỡng từ các thương hiệu uy tín trên toàn thế giới. Thêm vào đó, bạn sẽ nhận được thêm 500 GreenConnect Points cho mỗi đơn hàng trên 500.000 VND. Chương trình này chỉ áp dụng từ ngày 1-31 tháng 6, vì vậy hãy nhanh chóng đặt hàng để không bỏ lỡ cơ hội này.',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
    //   isRead: false,
    //   actionUrl: '/promotions',
    // ),
    // NotificationItem(
    //   id: '0-long-3',
    //   title: 'Cập nhật Chính Sách Giao Hàng',
    //   content:
    //       'Để cải thiện trải nghiệm giao hàng của khách hàng, Green Connect đã ký kết hợp tác với các đơn vị vận chuyển hàng đầu tại Việt Nam. Từ ngày hôm nay, chúng tôi sẽ cung cấp ba lựa chọn giao hàng cho bạn: Giao hàng tiêu chuẩn (3-5 ngày làm việc, miễn phí), Giao hàng nhanh (1-2 ngày làm việc, phí 15.000 VND), và Giao hàng hôm nay (trong vòng 4 giờ, phí 50.000 VND). Tất cả các đơn hàng sẽ được bảo hiểm miễn phí và theo dõi trong thời gian thực.',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
    //   isRead: false,
    //   actionUrl: '/shipping-info',
    // ),
    // NotificationItem(
    //   id: '1',
    //   title: 'Đơn hàng được xác nhận',
    //   content:
    //       'Đơn hàng của bạn #12345 đã được xác nhận và sẽ được giao trong 2-3 ngày',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    //   isRead: false,
    // ),
    // NotificationItem(
    //   id: '2',
    //   title: 'Nhận được tin nhắn từ hỗ trợ',
    //   content:
    //       'Vấn đề của bạn đã được giải quyết. Vui lòng kiểm tra để xác nhận.',
    //   type: NotificationType.support,
    //   timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    //   isRead: false,
    // ),
    // NotificationItem(
    //   id: '3',
    //   title: 'Tin nhắn mới từ người bán',
    //   content: 'Cảm ơn bạn đã mua hàng. Chúng tôi sẽ giao cho bạn sớm nhất',
    //   type: NotificationType.message,
    //   timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    //   isRead: false,
    // ),
    // NotificationItem(
    //   id: '4',
    //   title: '+100 GreenConnect Points',
    //   content: 'Bạn vừa nhận được 100 điểm từ lần mua hàng trước đó',
    //   type: NotificationType.points,
    //   timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    //   isRead: false,
    // ),
    // NotificationItem(
    //   id: '5',
    //   title: 'Đơn hàng đã giao',
    //   content: 'Đơn hàng #12345 đã giao thành công. Cảm ơn bạn!',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(days: 1)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '6',
    //   title: 'Phiếu giảm giá mới',
    //   content: 'Bạn có 1 phiếu giảm giá 20% cho đơn hàng tiếp theo',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(days: 2)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '7',
    //   title: 'Thông báo giao hàng',
    //   content: 'Giao hàng nhanh 2 tiếng - đơn hàng của bạn sắp tới',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(days: 3)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '8',
    //   title: 'Cập nhật chính sách',
    //   content: 'Chúng tôi vừa cập nhật chính sách bảo hành',
    //   type: NotificationType.support,
    //   timestamp: DateTime.now().subtract(const Duration(days: 4)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '9',
    //   title: 'Sản phẩm bạn yêu thích giảm giá',
    //   content: 'Mặt nạ dưỡng da mà bạn đã lưu đang có khuyến mãi 30%',
    //   type: NotificationType.message,
    //   timestamp: DateTime.now().subtract(const Duration(days: 5)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '10',
    //   title: '+50 GreenConnect Points',
    //   content: 'Bạn nhận được 50 điểm khuyến mãi từ tham gia review',
    //   type: NotificationType.points,
    //   timestamp: DateTime.now().subtract(const Duration(days: 6)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '11',
    //   title: 'Đơn hàng được xác nhận',
    //   content: 'Đơn hàng #54321 đã được xác nhận',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(days: 7)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '12',
    //   title: 'Hỗ trợ đơn hàng',
    //   content: 'Liên hệ hỗ trợ về vấn đề với đơn hàng của bạn',
    //   type: NotificationType.support,
    //   timestamp: DateTime.now().subtract(const Duration(days: 8)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '13',
    //   title: 'Tin nhắn từ cửa hàng',
    //   content: 'Cảm ơn bạn đã mua hàng, hãy để lại đánh giá',
    //   type: NotificationType.message,
    //   timestamp: DateTime.now().subtract(const Duration(days: 9)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '14',
    //   title: '+200 GreenConnect Points',
    //   content: 'Bạn đạt mức hạng mới, nhận 200 điểm thưởng',
    //   type: NotificationType.points,
    //   timestamp: DateTime.now().subtract(const Duration(days: 10)),
    //   isRead: true,
    // ),
    // NotificationItem(
    //   id: '15',
    //   title: 'Đơn hàng đã giao',
    //   content: 'Đơn hàng #11111 đã giao thành công',
    //   type: NotificationType.order,
    //   timestamp: DateTime.now().subtract(const Duration(days: 11)),
    //   isRead: true,
    // ),
    // // Thêm các item để test infinite scroll
    // for (int i = 16; i <= 500; i++) // ✅ Tăng từ 100 → 500
    //   NotificationItem(
    //     id: '$i',
    //     title: 'Thông báo #$i',
    //     content:
    //         'Nội dung thông báo số $i - đây là dữ liệu test để kiểm tra infinite scroll và đảm bảo việc tải dữ liệu hoạt động đúng',
    //     type: NotificationType.values[i % 4],
    //     timestamp: DateTime.now().subtract(Duration(days: i)),
    //     isRead: i % 3 != 0,
    //   ),
  ];

  @override
  Future<List<NotificationItem>> fetchNotifications({
    required int page,
    required int pageSize,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    final startIndex = (page - 1) * pageSize;
    final endIndex = startIndex + pageSize;

    if (startIndex >= _mockNotifications.length) {
      return [];
    }

    // Sắp xếp: chưa đọc trước, sau đó theo timestamp
    final sorted = [..._mockNotifications]
      ..sort((a, b) {
        if (a.isRead == b.isRead) {
          return b.timestamp.compareTo(a.timestamp);
        }
        return a.isRead ? 1 : -1;
      });

    return sorted.sublist(
      startIndex,
      endIndex > sorted.length ? sorted.length : endIndex,
    );
  }
}
