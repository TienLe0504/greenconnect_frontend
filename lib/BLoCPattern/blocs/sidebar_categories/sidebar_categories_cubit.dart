// lib/BLoCPattern/blocs/sidebar_categories/sidebar_categories_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
import 'sidebar_categories_state.dart';

/// 🎯 Sidebar Categories Cubit
///
/// Quản lý việc load categories cho sidebar (public endpoint - no auth)
/// Strategy: SWR (Stale-While-Revalidate)
class SidebarCategoriesCubit extends Cubit<SidebarCategoriesState> {
  final CategoriesRepository _repository;

  static const int _pageSize = 50; // Load 50 categories cho sidebar

  SidebarCategoriesCubit({required CategoriesRepository repository})
    : _repository = repository,
      super(SidebarCategoriesInitial());

  /// Load sidebar categories với SWR pattern
  ///
  /// Flow:
  /// 1. Emit loading state (first load)
  /// 2. Repository check cache → emit SidebarCategoriesLoaded(isFromCache=true) nếu có
  /// 3. Repository call API → emit SidebarCategoriesLoaded(isFromCache=false) nếu data mới
  Future<void> loadSidebarCategories() async {
    try {
      print('🎯 [SidebarCategoriesCubit] Loading sidebar categories...');

      // Emit loading nếu chưa có data
      if (state is! SidebarCategoriesLoaded) {
        emit(SidebarCategoriesLoading());
      }

      // Call repository với SWR callback
      await _repository.getSidebarActiveCategories(
        page: 0,
        size: _pageSize,
        onDataReceived: (pageData, {required bool isFromCache}) {
          print(
            '🎯 [SidebarCategoriesCubit] Received ${pageData.content.length} categories '
            '(isFromCache: $isFromCache)',
          );

          emit(
            SidebarCategoriesLoaded(
              categories: pageData.content,
              isFromCache: isFromCache,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [SidebarCategoriesCubit] Error loading: $e');
      emit(SidebarCategoriesError('Không thể tải danh mục: $e'));
    }
  }

  /// Refresh sidebar categories (force reload from API)
  Future<void> refreshSidebarCategories() async {
    await loadSidebarCategories();
  }
}
