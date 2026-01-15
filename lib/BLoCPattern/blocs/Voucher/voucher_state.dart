import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';

/// Base state cho Vouchers
abstract class VouchersState extends Equatable {
  const VouchersState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class VouchersInitial extends VouchersState {}

/// 🔄 Đang tải danh sách vouchers
class VouchersLoading extends VouchersState {}

/// ✅ Đã tải danh sách vouchers thành công
class VouchersLoaded extends VouchersState {
  final List<VoucherModel> vouchers;
  final bool isFromCache;

  const VouchersLoaded({required this.vouchers, this.isFromCache = false});

  @override
  List<Object?> get props => [vouchers, isFromCache];
}

/// ❌ Lỗi khi tải vouchers
class VouchersError extends VouchersState {
  final String message;

  const VouchersError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 🔄 Đang tạo voucher mới
class VoucherCreating extends VouchersState {}

/// ✅ Tạo voucher thành công
class VoucherCreated extends VouchersState {
  final VoucherModel voucher;

  const VoucherCreated(this.voucher);

  @override
  List<Object?> get props => [voucher];
}

/// 🔄 Đang cập nhật voucher
class VoucherUpdating extends VouchersState {}

/// ✅ Cập nhật voucher thành công
class VoucherUpdated extends VouchersState {
  final VoucherModel voucher;

  const VoucherUpdated(this.voucher);

  @override
  List<Object?> get props => [voucher];
}

/// 🔄 Đang xóa voucher
class VoucherDeleting extends VouchersState {}

/// ✅ Xóa voucher thành công
class VoucherDeleted extends VouchersState {
  final String voucherId;

  const VoucherDeleted(this.voucherId);

  @override
  List<Object?> get props => [voucherId];
}

/// ❌ Lỗi thao tác CRUD
class VoucherOperationError extends VouchersState {
  final String message;
  final DateTime timestamp; // ✅ Thêm timestamp để mỗi lần emit là state mới

  VoucherOperationError(this.message) : timestamp = DateTime.now();

  @override
  List<Object?> get props => [message, timestamp]; // ✅ Include timestamp trong props
}

/// ✅ Thao tác thành công - UI nên reload data
///
/// Emit state này sau khi create/update/delete thành công
/// để trigger SWR reload trong list screen
class VoucherOperationSuccess extends VouchersState {
  const VoucherOperationSuccess();

  @override
  List<Object?> get props => [];

  @override
  String toString() => 'VoucherOperationSuccess()';
}

/// 🔄 Đang tải danh sách vouchers có phân trang
class PaginatedVouchersLoading extends VouchersState {}

/// ✅ Tải danh sách vouchers có phân trang thành công
class PaginatedVouchersLoaded extends VouchersState {
  final List<VoucherModel> vouchers;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;
  final String? lockedVoucherId; // 🔒 ID của voucher đang toggle (UI lock)

  const PaginatedVouchersLoaded({
    required this.vouchers,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isFromCache = false,
    this.lockedVoucherId,
  });

  @override
  List<Object?> get props => [
    vouchers,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
    lockedVoucherId,
  ];
}

/// ❌ Lỗi khi tải paginated vouchers
class PaginatedVouchersError extends VouchersState {
  final String message;

  const PaginatedVouchersError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 🔄 Đang tải danh sách vouchers with user usage (có phân trang)
class PaginatedVouchersWithUsageLoading extends VouchersState {}

/// ✅ Tải danh sách vouchers with user usage thành công
class PaginatedVouchersWithUsageLoaded extends VouchersState {
  final List<VoucherWithUsageResponse> vouchers;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;
  final Set<String> appliedVoucherIds; // ✅ Track selected voucher IDs

  const PaginatedVouchersWithUsageLoaded({
    required this.vouchers,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isFromCache = false,
    this.appliedVoucherIds = const {},
  });

  @override
  List<Object?> get props => [
    vouchers,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
    appliedVoucherIds,
  ];

  // ✅ Copy with method to update appliedVoucherIds
  PaginatedVouchersWithUsageLoaded copyWith({
    List<VoucherWithUsageResponse>? vouchers,
    int? currentPage,
    int? totalPages,
    int? totalElements,
    int? pageSize,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isFromCache,
    Set<String>? appliedVoucherIds,
  }) {
    return PaginatedVouchersWithUsageLoaded(
      vouchers: vouchers ?? this.vouchers,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      pageSize: pageSize ?? this.pageSize,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isFromCache: isFromCache ?? this.isFromCache,
      appliedVoucherIds: appliedVoucherIds ?? this.appliedVoucherIds,
    );
  }
}

/// ❌ Lỗi khi tải paginated vouchers with usage
class PaginatedVouchersWithUsageError extends VouchersState {
  final String message;

  const PaginatedVouchersWithUsageError(this.message);

  @override
  List<Object?> get props => [message];
}
