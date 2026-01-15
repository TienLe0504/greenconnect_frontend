import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

/// Base state cho Categories
abstract class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => [];
}

///  Trạng thái khởi tạo
class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

///  Đang tải danh sách categories
class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

///  Đã tải danh sách categories thành công
class CategoriesLoaded extends CategoriesState {
  final List<CategoryModel> categories;
  final bool isFromCache; // true nếu data từ cache

  const CategoriesLoaded({required this.categories, this.isFromCache = false});

  @override
  List<Object?> get props => [categories, isFromCache];

  @override
  String toString() {
    return 'CategoriesLoaded(count: ${categories.length}, fromCache: $isFromCache)';
  }
}

///  Lỗi khi tải categories
class CategoriesError extends CategoriesState {
  final String message;
  final int? errorCode;
  final List<CategoryModel>? cachedCategories; // Fallback data từ cache

  const CategoriesError({
    required this.message,
    this.errorCode,
    this.cachedCategories,
  });

  @override
  List<Object?> get props => [message, errorCode, cachedCategories];

  @override
  String toString() {
    return 'CategoriesError(message: $message, errorCode: $errorCode, hasCachedData: ${cachedCategories != null})';
  }
}

///  Đang tạo category mới
class CategoryCreating extends CategoriesState {
  const CategoryCreating();
}

///  Tạo category thành công
class CategoryCreated extends CategoriesState {
  final CategoryModel category;

  const CategoryCreated(this.category);

  @override
  List<Object?> get props => [category];
}

///  Đang cập nhật category
class CategoryUpdating extends CategoriesState {
  const CategoryUpdating();
}

///  Cập nhật category thành công
class CategoryUpdated extends CategoriesState {
  final CategoryModel category;

  const CategoryUpdated(this.category);

  @override
  List<Object?> get props => [category];
}

///  Đang xóa category
class CategoryDeleting extends CategoriesState {
  const CategoryDeleting();
}

///  Xóa category thành công
class CategoryDeleted extends CategoriesState {
  final String categoryId;

  const CategoryDeleted(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

///  Lỗi thao tác CRUD
class CategoryOperationError extends CategoriesState {
  final String message;
  final int? errorCode;

  const CategoryOperationError({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

/// ✅ Thao tác thành công - UI nên reload data
///
/// Emit state này sau khi create/update/delete thành công
/// để trigger SWR reload trong list screen
class CategoryOperationSuccess extends CategoriesState {
  const CategoryOperationSuccess();

  @override
  List<Object?> get props => [];

  @override
  String toString() => 'CategoryOperationSuccess()';
}

///  Đang tải danh sách categories có phân trang
class PaginatedCategoriesLoading extends CategoriesState {
  const PaginatedCategoriesLoading();
}

///  Tải danh sách categories có phân trang thành công
class PaginatedCategoriesLoaded extends CategoriesState {
  final List<CategoryModel> categories;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool isFromCache; // true nếu data từ cache
  final String? lockedCategoryId; // ID của category đang cập nhật (khóa UI)

  const PaginatedCategoriesLoaded({
    required this.categories,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.isFromCache = false,
    this.lockedCategoryId, // ?? Category ID being updated
  });

  @override
  List<Object?> get props => [
    categories,
    page,
    size,
    totalElements,
    totalPages,
    isFromCache,
    lockedCategoryId,
  ];

  @override
  String toString() {
    return 'PaginatedCategoriesLoaded(page: $page, count: ${categories.length}, total: $totalElements, fromCache: $isFromCache, locked: $lockedCategoryId)';
  }
}

///  Lỗi khi tải paginated categories
class PaginatedCategoriesError extends CategoriesState {
  final String message;
  final int? errorCode;
  final List<CategoryModel>? cachedCategories; // Fallback data từ cache

  const PaginatedCategoriesError({
    required this.message,
    this.errorCode,
    this.cachedCategories,
  });

  @override
  List<Object?> get props => [message, errorCode, cachedCategories];

  @override
  String toString() {
    return 'PaginatedCategoriesError(message: $message, errorCode: $errorCode, hasCachedData: ${cachedCategories != null})';
  }
}
