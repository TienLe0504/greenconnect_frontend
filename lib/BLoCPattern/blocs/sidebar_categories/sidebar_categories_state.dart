// lib/BLoCPattern/blocs/sidebar_categories/sidebar_categories_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

/// 🎯 Sidebar Categories State
///
/// States cho loading danh mục sidebar (public endpoint)
abstract class SidebarCategoriesState extends Equatable {
  const SidebarCategoriesState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class SidebarCategoriesInitial extends SidebarCategoriesState {}

/// Loading state (first load or refresh)
class SidebarCategoriesLoading extends SidebarCategoriesState {}

/// Loaded state với danh sách categories
class SidebarCategoriesLoaded extends SidebarCategoriesState {
  final List<CategoryModel> categories;
  final bool isFromCache;

  const SidebarCategoriesLoaded({
    required this.categories,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [categories, isFromCache];

  SidebarCategoriesLoaded copyWith({
    List<CategoryModel>? categories,
    bool? isFromCache,
  }) {
    return SidebarCategoriesLoaded(
      categories: categories ?? this.categories,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

/// Error state
class SidebarCategoriesError extends SidebarCategoriesState {
  final String message;

  const SidebarCategoriesError(this.message);

  @override
  List<Object?> get props => [message];
}
