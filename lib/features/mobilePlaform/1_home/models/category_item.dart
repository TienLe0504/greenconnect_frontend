import 'package:equatable/equatable.dart';

/// 🎯 Enum để phân biệt 3 loại danh mục
enum CategoryType {
  special, // 5 danh mục đặc biệt (Mới nhất, Bán chạy, ...)
  banner, // Danh mục từ banner
  regular, // Danh mục gốc từ API
}

/// Model cho mỗi category item trong scroll panel
class CategoryItem extends Equatable {
  final String id;
  final String name;
  final String?
  imageUrl; // ✅ Optional - chỉ banner và regular categories có ảnh
  final CategoryType type; // ✅ Loại danh mục
  final DateTime? createdAt; // ✅ Ngày tạo (để check NEW tag)
  final bool isFlashSale; // ✅ Tag khuyến mãi

  const CategoryItem({
    required this.id,
    required this.name,
    this.imageUrl, // ✅ Optional parameter
    this.type = CategoryType.regular,
    this.createdAt,
    this.isFlashSale = false,
  });

  /// ✅ Check nếu category là "MỚI" (tối thiểu 5 ngày trở lại đây)
  bool get isNew {
    if (createdAt == null) return false;
    final daysDiff = DateTime.now().difference(createdAt!).inDays;
    return daysDiff <= 5;
  }

  @override
  List<Object?> get props => [id, name, imageUrl, type, createdAt, isFlashSale];
}
