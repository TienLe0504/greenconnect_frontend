/// 💖 Favorites State - Quản lý trạng thái yêu thích
abstract class FavoritesState {
  const FavoritesState();
}

/// 🔄 Loading - Đang tải danh sách yêu thích từ server
class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

/// ✅ Loaded - Đã tải xong danh sách yêu thích
class FavoritesLoaded extends FavoritesState {
  final Set<String> favoriteProductIds;

  const FavoritesLoaded({required this.favoriteProductIds});

  /// Kiểm tra sản phẩm có được yêu thích không
  bool isFavorite(String productId) => favoriteProductIds.contains(productId);

  /// Tạo state mới với favoriteProductIds mới
  FavoritesLoaded copyWith({Set<String>? favoriteProductIds}) {
    return FavoritesLoaded(
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
    );
  }
}

/// ❌ Error - Lỗi khi tải danh sách yêu thích
class FavoritesError extends FavoritesState {
  final String message;

  const FavoritesError({required this.message});
}
