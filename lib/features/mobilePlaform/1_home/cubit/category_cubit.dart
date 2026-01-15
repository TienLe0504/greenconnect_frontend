import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/category/category_state.dart'
    as api_state;
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'dart:async';
import 'category_state.dart';
import '../models/category_item.dart';

/// Cubit quản lý danh sách categories cho scroll panel
/// ✅ Load 5 danh mục đặc biệt + banner + regular categories từ API
class CategoryCubit extends Cubit<CategoryState> {
  final CategoriesCubit _categoriesCubit;
  final CampaignsCubit _campaignsCubit;
  StreamSubscription? _categoriesSubscription;
  StreamSubscription? _campaignsSubscription;

  CategoryCubit({
    required CategoriesCubit categoriesCubit,
    required CampaignsCubit campaignsCubit,
  }) : _categoriesCubit = categoriesCubit,
       _campaignsCubit = campaignsCubit,
       super(CategoryInitial()) {
    // ✅ Listen to categories and campaigns changes to rebuild merged list
    _categoriesSubscription = _categoriesCubit.stream.listen((_) {
      loadCategories();
    });
    _campaignsSubscription = _campaignsCubit.stream.listen((_) {
      loadCategories();
    });
  }

  @override
  Future<void> close() {
    _categoriesSubscription?.cancel();
    _campaignsSubscription?.cancel();
    return super.close();
  }

  /// Load danh sách categories (5 special + banner + regular từ API)
  Future<void> loadCategories() async {
    emit(CategoryLoading());

    try {
      final List<CategoryItem> merged = [];

      // 1. ✅ Thêm 5 danh mục đặc biệt - "Sản phẩm khuyến mãi" ở đầu
      // ⚠️ Không có imageUrl - chỉ banner và regular categories mới có ảnh từ API
      merged.add(
        const CategoryItem(
          id: 'promotion',
          name: 'Sản phẩm khuyến mãi',
          type: CategoryType.special,
          isFlashSale: true, // ✅ Tag khuyến mãi
        ),
      );
      merged.add(
        const CategoryItem(
          id: 'latest',
          name: 'Sản phẩm mới nhất',
          type: CategoryType.special,
        ),
      );
      merged.add(
        const CategoryItem(
          id: 'featured',
          name: 'Sản phẩm nổi bật',
          type: CategoryType.special,
        ),
      );
      merged.add(
        const CategoryItem(
          id: 'best-selling',
          name: 'Sản phẩm bán chạy',
          type: CategoryType.special,
        ),
      );
      merged.add(
        const CategoryItem(
          id: 'top-rated',
          name: 'Sản phẩm đánh giá cao',
          type: CategoryType.special,
        ),
      );

      // 2. ✅ Thêm danh mục từ banner campaigns - Dùng ảnh từ API
      final campaignsState = _campaignsCubit.state;
      if (campaignsState is BannerCampaignsLoaded) {
        for (final campaign in campaignsState.campaigns) {
          merged.add(
            CategoryItem(
              id: campaign.slug,
              name: campaign.campaignName,
              imageUrl: campaign.coverBannerUrl, // ✅ Dùng ảnh từ API
              type: CategoryType.banner,
              createdAt: campaign.createdAt,
              isFlashSale:
                  campaign.discountPercentage != null &&
                  campaign.discountPercentage! > 0,
            ),
          );
        }
      }

      // 3. ✅ Thêm danh mục gốc từ API - Dùng ảnh từ API
      final categoriesState = _categoriesCubit.state;
      if (categoriesState is api_state.CategoriesLoaded) {
        for (final category in categoriesState.categories) {
          merged.add(
            CategoryItem(
              id: category.id,
              name: category.name,
              imageUrl: category.imageUrl, // ✅ Dùng ảnh từ API
              type: CategoryType.regular,
              createdAt: category.createdAt,
            ),
          );
        }
      }

      emit(CategoryLoaded(merged));
    } catch (e) {
      emit(CategoryError('Failed to load categories: $e'));
    }
  }
}
