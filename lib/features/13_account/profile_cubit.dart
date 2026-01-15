import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_service.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(const ProfileInitial());

  /// Load categories từ SidebarService và emit trạng thái Loaded ngay lập tức
  void loadCategories({int initialTabIndex = 0}) {
    try {
      // ✅ BƯỚC 1: Xóa bỏ `emit(ProfileLoading())` vì không cần thiết nữa.

      // Lấy danh mục từ SidebarService
      final categoryItems = SidebarService.getScrollableCategoryItems();

      // Chuyển SidebarItemModel list thành String list (lấy title)
      final categoryTitles = categoryItems.map((item) => item.title).toList();

      // ✅ BƯỚC 2: Xóa bỏ `Future.delayed` và emit trực tiếp.
      // Dữ liệu sẽ được hiển thị ngay lập tức.
      emit(
        ProfileLoaded(
          categories: categoryTitles,
          selectedCategoryIndex: initialTabIndex,
        ),
      );
    } catch (e) {
      emit(ProfileError('Lỗi tải danh mục: $e'));
    }
  }

  /// Change selected category
  void selectCategory(int index) {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      // Chỉ emit lại state nếu index thực sự thay đổi để tối ưu hiệu suất
      if (currentState.selectedCategoryIndex != index) {
        emit(currentState.copyWith(selectedCategoryIndex: index));
      }
    }
  }
}
