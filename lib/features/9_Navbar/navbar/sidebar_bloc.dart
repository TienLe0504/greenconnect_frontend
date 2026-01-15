import 'package:flutter_bloc/flutter_bloc.dart';

import 'sidebar_event.dart';
import 'sidebar_state.dart';

class SidebarBloc extends Bloc<SidebarEvent, SidebarState> {
  // Khởi tạo Bloc với trạng thái ban đầu
  SidebarBloc() : super(const SidebarState()) {
    // Đăng ký hàm xử lý cho sự kiện SelectSidebarItem
    on<SelectSidebarItem>((event, emit) {
      // Khi nhận được sự kiện này, phát ra một trạng thái mới
      // với title của mục được chọn
      emit(SidebarState(activeItemTitle: event.selectedItemTitle));
    });

    // 🎯 Reset selection khi về trang home
    on<ResetSidebarSelection>((event, emit) {
      emit(const SidebarState(activeItemTitle: ""));
    });
  }
}
