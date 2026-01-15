import 'support_request.dart';

class SupportRequestMock {
  static const List<Map<String, dynamic>> mockProcessingRequests = [
    {
      'id': '1',
      'title': 'Đơn hàng #123456 chưa giao',
      'description': 'Đơn hàng đặt ngày hôm qua nhưng chưa nhận được hàng',
      'category': 'Đơn hàng & Giao hàng',
      'date': '2 ngày trước',
      'replies': 2,
      'status': 'processing',
    },
    {
      'id': '2',
      'title': 'Sản phẩm bị lỗi',
      'description': 'App bị crash khi tôi cố mở ứng dụng',
      'category': 'Lỗi ứng dụng',
      'date': '1 ngày trước',
      'replies': 1,
      'status': 'processing',
    },
    {
      'id': '3',
      'title': 'Tư vấn về chương trình',
      'description': 'Muốn biết thêm về các chương trình khuyến mãi hiện có',
      'category': 'Tư vấn sản phẩm',
      'date': '12 giờ trước',
      'replies': 0,
      'status': 'processing',
    },
  ];

  static const List<Map<String, dynamic>> mockClosedRequests = [
    {
      'id': '4',
      'title': 'Sản phẩm bị lỗi',
      'description': 'Sản phẩm nhận được bị hỏng',
      'category': 'Chất lượng sản phẩm',
      'date': '5 ngày trước',
      'replies': 3,
      'status': 'closed',
    },
    {
      'id': '5',
      'title': 'Không thể thanh toán',
      'description': 'Lỗi khi nhập thông tin thẻ',
      'category': 'Lỗi ứng dụng',
      'date': '1 tuần trước',
      'replies': 2,
      'status': 'closed',
    },
  ];

  static List<SupportRequest> generateMockRequests(int count, String status) {
    final List<SupportRequest> requests = [];
    final categories = [
      'Đơn hàng & Giao hàng',
      'Chất lượng sản phẩm',
      'Tư vấn sản phẩm',
      'Lỗi ứng dụng',
      'Khác',
    ];

    for (int i = 0; i < count; i++) {
      requests.add(
        SupportRequest(
          id: '${i + 100}',
          title: 'Yêu cầu #${i + 100}',
          description: 'Mô tả yêu cầu hỗ trợ ${i + 100}',
          category: categories[i % categories.length],
          date: '${i + 1} giờ trước',
          replies: i % 3,
          status: status,
        ),
      );
    }
    return requests;
  }
}
