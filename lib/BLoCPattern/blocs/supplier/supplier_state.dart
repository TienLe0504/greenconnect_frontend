import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';

/// Base state cho Suppliers
abstract class SuppliersState extends Equatable {
  const SuppliersState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class SuppliersInitial extends SuppliersState {}

/// 🔄 Đang tải danh sách suppliers
class SuppliersLoading extends SuppliersState {}

/// ✅ Đã tải danh sách suppliers thành công
class SuppliersLoaded extends SuppliersState {
  final List<SupplierModel> suppliers;
  final bool isFromCache;

  const SuppliersLoaded({required this.suppliers, this.isFromCache = false});

  @override
  List<Object?> get props => [suppliers, isFromCache];
}

/// ❌ Lỗi khi tải suppliers
class SuppliersError extends SuppliersState {
  final String message;

  const SuppliersError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 🔄 Đang tạo supplier mới
class SupplierCreating extends SuppliersState {}

/// ✅ Tạo supplier thành công
class SupplierCreated extends SuppliersState {
  final SupplierModel supplier;

  const SupplierCreated(this.supplier);

  @override
  List<Object?> get props => [supplier];
}

/// 🔄 Đang cập nhật supplier
class SupplierUpdating extends SuppliersState {}

/// ✅ Cập nhật supplier thành công
class SupplierUpdated extends SuppliersState {
  final SupplierModel supplier;

  const SupplierUpdated(this.supplier);

  @override
  List<Object?> get props => [supplier];
}

/// 🔄 Đang xóa supplier
class SupplierDeleting extends SuppliersState {}

/// ✅ Xóa supplier thành công
class SupplierDeleted extends SuppliersState {
  final String supplierId;

  const SupplierDeleted(this.supplierId);

  @override
  List<Object?> get props => [supplierId];
}

/// ❌ Lỗi thao tác CRUD
class SupplierOperationError extends SuppliersState {
  final String message;

  const SupplierOperationError(this.message);

  @override
  List<Object?> get props => [message];
}

/// ✅ Thao tác thành công - UI nên reload data
///
/// Emit state này sau khi create/update/delete thành công
/// để trigger SWR reload trong list screen
class SupplierOperationSuccess extends SuppliersState {
  const SupplierOperationSuccess();

  @override
  List<Object?> get props => [];

  @override
  String toString() => 'SupplierOperationSuccess()';
}

/// 🔄 Đang tải danh sách suppliers có phân trang
class PaginatedSuppliersLoading extends SuppliersState {}

/// ✅ Tải danh sách suppliers có phân trang thành công
class PaginatedSuppliersLoaded extends SuppliersState {
  final List<SupplierModel> suppliers;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;
  final String? lockedSupplierId; // 🔒 ID của supplier đang toggle (UI lock)

  const PaginatedSuppliersLoaded({
    required this.suppliers,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isFromCache = false,
    this.lockedSupplierId,
  });

  @override
  List<Object?> get props => [
    suppliers,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
    lockedSupplierId,
  ];
}

/// ❌ Lỗi khi tải paginated suppliers
class PaginatedSuppliersError extends SuppliersState {
  final String message;

  const PaginatedSuppliersError(this.message);

  @override
  List<Object?> get props => [message];
}
