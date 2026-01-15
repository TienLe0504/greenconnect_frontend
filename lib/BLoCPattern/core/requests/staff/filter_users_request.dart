import 'package:json_annotation/json_annotation.dart';

part 'filter_users_request.g.dart';

/// 📝 Request DTO để lọc danh sách users với các tiêu chí nâng cao
///
/// Admin sử dụng endpoint này để lọc users theo: tên/email/điện thoại,
/// trạng thái, vai trò, ngày tạo
///
/// ✅ TẤT CẢ CÁC TRƯỜNG ĐỀU OPTIONAL - Để trống để lấy tất cả
/// ⚠️ DỮ LIỆU NHẬN VÀO LÀ TIẾNG ANH (ENUM VALUES)
@JsonSerializable()
class FilterUsersRequest {
  /// Từ khóa tìm kiếm trong tên, email, hoặc số điện thoại.
  /// Tìm kiếm không phân biệt hoa thường với LIKE %keyword%
  /// ✅ Optional: null hoặc rỗng = không tìm kiếm, lấy tất cả
  @JsonKey(name: 'searchField', includeIfNull: false)
  final String? searchField;

  /// Trạng thái tài khoản (ENUM tiếng Anh).
  /// Giá trị cho phép: "ACTIVE", "INACTIVE", "PENDING_ACTIVATION", "BANNED"
  /// ✅ Optional: null hoặc rỗng = lấy tất cả trạng thái
  @JsonKey(name: 'status', includeIfNull: false)
  final String? status;

  /// Danh sách vai trò (ENUM tiếng Anh) cần lọc.
  /// Giá trị cho phép: CUSTOMER, ADMIN, ORDER_MANAGER, PRODUCT_MANAGER,
  ///                   MARKETING_MANAGER, CUSTOMER_SUPPORT, SHIPPER
  /// ✅ Optional: null hoặc empty = không lọc theo vai trò, lấy tất cả
  @JsonKey(name: 'roles', includeIfNull: false)
  final List<String>? roles;

  /// Ngày bắt đầu tạo tài khoản (inclusive).
  /// Format: yyyy-MM-dd (ví dụ: "2025-01-01")
  /// ✅ Optional: null = không giới hạn ngày bắt đầu
  @JsonKey(name: 'startDate', includeIfNull: false)
  final String? startDate;

  /// Ngày kết thúc tạo tài khoản (inclusive).
  /// Format: yyyy-MM-dd (ví dụ: "2025-12-31")
  /// ✅ Optional: null = không giới hạn ngày kết thúc
  @JsonKey(name: 'endDate', includeIfNull: false)
  final String? endDate;

  /// Số trang (page number) - bắt đầu từ 0.
  /// ✅ Optional: null = sử dụng mặc định 0 (trang đầu tiên)
  @JsonKey(name: 'pageNumber')
  final int pageNumber;

  /// Số lượng records trên mỗi trang.
  /// ✅ Optional: null = sử dụng mặc định 2 (for testing)
  @JsonKey(name: 'pageSize')
  final int pageSize;

  /// Trường để sắp xếp (sort field).
  /// Các giá trị hợp lệ: id, email, fullName, createdAt, updatedAt, status
  /// ✅ Optional: null hoặc rỗng = sử dụng mặc định "createdAt"
  @JsonKey(name: 'sortBy')
  final String sortBy;

  /// Hướng sắp xếp (ASC hoặc DESC).
  /// ✅ Optional: null hoặc rỗng = sử dụng mặc định "DESC"
  @JsonKey(name: 'sortDirection')
  final String sortDirection;

  FilterUsersRequest({
    this.searchField,
    this.status,
    this.roles,
    this.startDate,
    this.endDate,
    this.pageNumber = 0,
    this.pageSize = 2, // Test với 2 users mỗi trang
    this.sortBy = 'createdAt',
    this.sortDirection = 'DESC',
  });

  factory FilterUsersRequest.fromJson(Map<String, dynamic> json) =>
      _$FilterUsersRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FilterUsersRequestToJson(this);

  @override
  String toString() {
    return 'FilterUsersRequest(searchField: $searchField, status: $status, roles: $roles, startDate: $startDate, endDate: $endDate, pageNumber: $pageNumber, pageSize: $pageSize, sortBy: $sortBy, sortDirection: $sortDirection)';
  }
}
