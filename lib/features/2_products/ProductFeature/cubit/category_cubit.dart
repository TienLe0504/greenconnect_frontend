// lib/features/2_products/ProductFeature/cubit/category_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/2_products/ProductFeature/cubit/category_state.dart';
import 'package:green_connect/features/2_products/ProductFeature/data/mock_category_data.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(const CategoryInitial());

  Future<void> loadCategories() async {
    try {
      emit(const CategoryLoading());

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 300));

      final categories = MockCategoryData.featuredCategories;
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}
