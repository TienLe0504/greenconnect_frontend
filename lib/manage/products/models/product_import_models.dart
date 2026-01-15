/// Model cho kết quả import sản phẩm từ Excel
class ProductImportResultResponse {
  /// Tổng số sản phẩm được xử lý (đọc từ Excel)
  final int totalProcessed;

  /// Số sản phẩm tạo thành công
  final int successCount;

  /// Số sản phẩm thất bại
  final int failedCount;

  /// Chi tiết từng sản phẩm (thành công hoặc lỗi)
  final List<ProductImportDetail> details;

  ProductImportResultResponse({
    required this.totalProcessed,
    required this.successCount,
    required this.failedCount,
    required this.details,
  });

  factory ProductImportResultResponse.fromJson(Map<String, dynamic> json) {
    return ProductImportResultResponse(
      totalProcessed: json['totalProcessed'] as int? ?? 0,
      successCount: json['successCount'] as int? ?? 0,
      failedCount: json['failedCount'] as int? ?? 0,
      details:
          (json['details'] as List<dynamic>?)
              ?.map(
                (item) =>
                    ProductImportDetail.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalProcessed': totalProcessed,
      'successCount': successCount,
      'failedCount': failedCount,
      'details': details.map((item) => item.toJson()).toList(),
    };
  }
}

/// Chi tiết kết quả import của từng sản phẩm
class ProductImportDetail {
  /// Mã nhóm sản phẩm (Ref ID) từ Excel
  final String refId;

  /// Tên sản phẩm
  final String productName;

  /// Trạng thái: SUCCESS hoặc FAILED
  final String status;

  /// Thông báo (nếu thành công)
  final String? message;

  /// Danh sách lỗi (nếu thất bại)
  final List<String>? errors;

  ProductImportDetail({
    required this.refId,
    required this.productName,
    required this.status,
    this.message,
    this.errors,
  });

  factory ProductImportDetail.fromJson(Map<String, dynamic> json) {
    return ProductImportDetail(
      refId: json['refId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      status: json['status'] as String? ?? 'UNKNOWN',
      message: json['message'] as String?,
      errors: (json['errors'] as List<dynamic>?)
          ?.map((item) => item.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refId': refId,
      'productName': productName,
      'status': status,
      'message': message,
      'errors': errors,
    };
  }

  /// Check xem sản phẩm có import thành công không
  bool get isSuccess => status == 'SUCCESS';

  /// Check xem sản phẩm có import thất bại không
  bool get isFailed => status == 'FAILED';
}
