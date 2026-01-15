const Map<String, String> viLocalization = {
  'support_center': 'Trung tâm hỗ trợ',
  'support_requests': 'Yêu cầu hỗ trợ',
  'send_support_request': 'Gửi yêu cầu hỗ trợ',
  'view_support_requests': 'Xem yêu cầu hỗ trợ',
  'processing': 'Đang xử lý',
  'closed': 'Đã đóng',
  'order_delivery': 'Đơn hàng & Giao hàng',
  'product_quality': 'Chất lượng sản phẩm',
  'product_consultation': 'Tư vấn sản phẩm',
  'app_error': 'Lỗi ứng dụng',
  'other': 'Khác',
  'status_processing': 'Đang xử lý',
  'status_closed': 'Đã đóng',
  'category': 'Danh mục',
  'title': 'Tiêu đề',
  'description': 'Mô tả',
  'date': 'Ngày gửi',
  'replies': 'Trả lời',
  'no_requests_yet': 'Chưa có yêu cầu hỗ trợ nào',
  'loading': 'Đang tải...',
  'error': 'Có lỗi xảy ra',
  'retry': 'Thử lại',
};

class AppLocalizations {
  static String translate(String key, {Map<String, String>? params}) {
    String value = viLocalization[key] ?? key;

    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }

    return value;
  }
}
