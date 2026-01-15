import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

/// 💖 Favorites Cubit - Quản lý trạng thái yêu thích toàn cục
///
/// Sử dụng Optimistic UI pattern:
/// 1. Cập nhật UI ngay lập tức (thêm/xóa từ Set)
/// 2. Gọi API ngầm ở background
/// 3. Rollback nếu API thất bại
class FavoritesCubit extends Cubit<FavoritesState> {
  final AuthCubit _authCubit;
  final LoggerService _logger = LoggerService();

  FavoritesCubit({required AuthCubit authCubit})
    : _authCubit = authCubit,
      super(const FavoritesLoading()) {
    // ✅ Listen to auth changes - auto reset favorites when logout
    _authCubit.stream.listen((authState) {
      if (authState is AuthUnauthenticated || authState is AuthLogoutSuccess) {
        _logger.info(
          '🚪 [Favorites] User logged out - resetting favorites',
          'FAVORITES',
        );
        emit(const FavoritesLoaded(favoriteProductIds: {}));
      }
    });
  }

  /// 🔄 Khởi tạo danh sách yêu thích từ AuthCubit (khi đăng nhập)
  /// Gọi method này ngay sau khi user đăng nhập thành công
  void initializeFromAuth() {
    try {
      _logger.info('💖 [Favorites] Khởi tạo từ AuthCubit', 'FAVORITES');

      // Debug: Kiểm tra AuthCubit state
      final authState = _authCubit.state;
      _logger.debug(
        '🔍 AuthCubit state: ${authState.runtimeType}',
        'FAVORITES',
      );

      final favoriteIds = _authCubit.getFavoriteProductIds();
      _logger.debug('📋 Raw favorite IDs: $favoriteIds', 'FAVORITES');

      final favoriteSet = Set<String>.from(favoriteIds);

      _logger.success(
        '✅ Khởi tạo ${favoriteSet.length} sản phẩm yêu thích',
        'FAVORITES',
      );

      emit(FavoritesLoaded(favoriteProductIds: favoriteSet));
    } catch (e, stackTrace) {
      _logger.error('❌ Lỗi khởi tạo favorites', e, stackTrace, 'FAVORITES');
      emit(FavoritesError(message: e.toString()));
    }
  }

  /// ✨ Sync favorites từ login response (raw data)
  /// Gọi ngay sau khi login thành công để sync favorites vào state
  void syncFromLoginResponse(List<dynamic>? favoritesFromServer) {
    try {
      print('🔍 [FavoritesCubit] syncFromLoginResponse called');
      print('   Raw data: $favoritesFromServer');

      if (favoritesFromServer == null || favoritesFromServer.isEmpty) {
        _logger.info(
          '💖 [Favorites] Không có favorites từ server',
          'FAVORITES',
        );
        print('   ⚠️ Empty or null - emitting empty set');
        emit(const FavoritesLoaded(favoriteProductIds: {}));
        return;
      }

      // Extract productId từ favorites list
      final favoriteProductIds = favoritesFromServer
          .map((fav) => fav['productId'] as String?)
          .where((id) => id != null)
          .cast<String>()
          .toSet();

      print('   ✅ Extracted ${favoriteProductIds.length} product IDs');
      print('   IDs: $favoriteProductIds');

      _logger.success(
        '✅ Sync ${favoriteProductIds.length} favorites từ server',
        'FAVORITES',
      );
      _logger.debug('📋 Product IDs: $favoriteProductIds', 'FAVORITES');

      emit(FavoritesLoaded(favoriteProductIds: favoriteProductIds));
      print('   ✅ State emitted: FavoritesLoaded');
    } catch (e, stackTrace) {
      print('   ❌ Error: $e');
      _logger.error('❌ Lỗi sync favorites', e, stackTrace, 'FAVORITES');
      emit(FavoritesError(message: e.toString()));
    }
  }

  /// 🔄 Load favorites mới nhất từ server (Background Sync)
  ///
  /// ⚡ OPTIMIZED: Chỉ lấy danh sách IDs (không load toàn bộ sản phẩm)
  ///
  /// Flow:
  /// 1. Gọi API getFavoriteIds từ AuthCubit (endpoint nhẹ)
  /// 2. Extract productIds từ response
  /// 3. Emit FavoritesLoaded với dữ liệu mới
  ///
  /// **Backend endpoint:** GET /users/{userId}/favorites/list
  Future<void> loadFavorites(String userId) async {
    try {
      print('🔄 [FavoritesCubit] loadFavorites called for userId: $userId');
      _logger.info('💖 [Favorites] Loading fresh IDs from server', 'FAVORITES');

      // 🔥 Sử dụng endpoint mới - chỉ lấy IDs (nhẹ hơn 10-20x)
      final response = await _authCubit.getFavoriteIds(userId);

      print('   📦 Response received: ${response['code']}');

      if (response['code'] == 1000) {
        final favorites =
            (response['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];

        print('   📋 Favorites count: ${favorites.length}');

        // Extract productIds từ [{id: "...", productId: "..."}]
        final favoriteProductIds = favorites
            .map((fav) => fav['productId'] as String?)
            .where((id) => id != null)
            .cast<String>()
            .toSet();

        print(
          '   ✅ Loaded ${favoriteProductIds.length} fresh favorites IDs from server',
        );
        print('   IDs: $favoriteProductIds');

        _logger.success(
          '✅ Loaded ${favoriteProductIds.length} favorites from server',
          'FAVORITES',
        );

        emit(FavoritesLoaded(favoriteProductIds: favoriteProductIds));
      } else {
        print('   ⚠️ API returned error code: ${response['code']}');
        _logger.warning(
          '⚠️ API returned error code: ${response['code']}',
          'FAVORITES',
        );
        // Giữ nguyên state hiện tại nếu API lỗi
      }
    } catch (e, stackTrace) {
      print('   ❌ Error loading favorites: $e');
      _logger.error(
        '❌ Lỗi load favorites từ server',
        e,
        stackTrace,
        'FAVORITES',
      );
      // Giữ nguyên state hiện tại nếu có lỗi (không emit error để tránh crash UI)
    }
  }

  /// 💖 Thêm sản phẩm vào yêu thích (Optimistic UI)
  ///
  /// 1. Cập nhật UI ngay (thêm vào Set)
  /// 2. Gọi API ngầm
  /// 3. Rollback nếu thất bại
  Future<void> addFavorite(String productId) async {
    if (state is! FavoritesLoaded) {
      _logger.warning('⚠️ State không phải FavoritesLoaded', 'FAVORITES');
      return;
    }

    final currentState = state as FavoritesLoaded;
    final oldSet = Set<String>.from(currentState.favoriteProductIds);

    // ✅ Kiểm tra đã tồn tại chưa - tránh gọi API trùng
    if (oldSet.contains(productId)) {
      _logger.info(
        'ℹ️ Sản phẩm $productId đã có trong favorites, skip',
        'FAVORITES',
      );
      return; // Không làm gì cả
    }

    // ✅ Bước 1: Optimistic Update - Cập nhật UI ngay
    final newSet = Set<String>.from(oldSet)..add(productId);
    emit(FavoritesLoaded(favoriteProductIds: newSet));
    _logger.info('💖 [Optimistic] Thêm $productId vào UI', 'FAVORITES');

    // ✅ Bước 2: Gọi API ngầm
    try {
      await _authCubit.addFavorite(productId);
      _logger.success('✅ API addFavorite thành công', 'FAVORITES');
    } catch (e, stackTrace) {
      // ❌ Bước 3: Rollback nếu thất bại
      _logger.error(
        '❌ API addFavorite thất bại - Rollback',
        e,
        stackTrace,
        'FAVORITES',
      );
      emit(FavoritesLoaded(favoriteProductIds: oldSet));

      // Throw error để UI có thể hiển thị Snackbar
      rethrow;
    }
  }

  /// 💔 Xóa sản phẩm khỏi yêu thích (Optimistic UI)
  ///
  /// 1. Cập nhật UI ngay (xóa khỏi Set)
  /// 2. Gọi API ngầm
  /// 3. Rollback nếu thất bại
  Future<void> removeFavorite(String productId) async {
    if (state is! FavoritesLoaded) {
      _logger.warning('⚠️ State không phải FavoritesLoaded', 'FAVORITES');
      return;
    }

    final currentState = state as FavoritesLoaded;
    final oldSet = Set<String>.from(currentState.favoriteProductIds);

    // ✅ Kiểm tra có tồn tại không - tránh gọi API không cần thiết
    if (!oldSet.contains(productId)) {
      _logger.info(
        'ℹ️ Sản phẩm $productId không có trong favorites, skip',
        'FAVORITES',
      );
      return; // Không làm gì cả
    }

    // ✅ Bước 1: Optimistic Update - Cập nhật UI ngay
    final newSet = Set<String>.from(oldSet)..remove(productId);
    emit(FavoritesLoaded(favoriteProductIds: newSet));
    _logger.info('💔 [Optimistic] Xóa $productId khỏi UI', 'FAVORITES');

    // ✅ Bước 2: Gọi API ngầm
    try {
      await _authCubit.removeFavorite(productId);
      _logger.success('✅ API removeFavorite thành công', 'FAVORITES');
    } catch (e, stackTrace) {
      // ❌ Bước 3: Rollback nếu thất bại
      _logger.error(
        '❌ API removeFavorite thất bại - Rollback',
        e,
        stackTrace,
        'FAVORITES',
      );
      emit(FavoritesLoaded(favoriteProductIds: oldSet));

      // Throw error để UI có thể hiển thị Snackbar
      rethrow;
    }
  }

  /// ✅ Toggle favorite (thêm nếu chưa có, xóa nếu đã có)
  Future<void> toggleFavorite(String productId) async {
    if (state is! FavoritesLoaded) return;

    final currentState = state as FavoritesLoaded;
    if (currentState.isFavorite(productId)) {
      await removeFavorite(productId);
    } else {
      await addFavorite(productId);
    }
  }

  /// 🔍 Kiểm tra sản phẩm có được yêu thích không
  bool isFavorite(String productId) {
    if (state is FavoritesLoaded) {
      return (state as FavoritesLoaded).isFavorite(productId);
    }
    return false;
  }

  /// 📊 Lấy số lượng sản phẩm yêu thích
  int getFavoriteCount() {
    if (state is FavoritesLoaded) {
      return (state as FavoritesLoaded).favoriteProductIds.length;
    }
    return 0;
  }

  /// 📋 Lấy danh sách ID sản phẩm yêu thích
  Set<String> getFavoriteProductIds() {
    if (state is FavoritesLoaded) {
      return Set<String>.from((state as FavoritesLoaded).favoriteProductIds);
    }
    return {};
  }

  /// 🔄 Reset favorites (khi logout)
  void reset() {
    _logger.info('🔄 Reset favorites', 'FAVORITES');
    emit(const FavoritesLoaded(favoriteProductIds: {}));
  }

  /// 🗑️ Clear all favorites data (khi logout)
  /// Reset về trạng thái initial và xóa tất cả dữ liệu
  void clearAllData() {
    _logger.info(
      '🗑️ [Favorites] Clearing all favorites data for logout',
      'FAVORITES',
    );
    emit(const FavoritesLoaded(favoriteProductIds: {}));
    print('✅ [FavoritesCubit] All favorites data cleared');
  }
}
