import 'package:equatable/equatable.dart';

// Lớp cha cho tất cả các sự kiện của Sidebar
abstract class SidebarEvent extends Equatable {
  const SidebarEvent();

  @override
  List<Object> get props => [];
}

// Sự kiện được gửi khi người dùng nhấn vào một mục menu
class SelectSidebarItem extends SidebarEvent {
  // Mang theo thông tin về mục được chọn (dựa vào title)
  final String selectedItemTitle;

  const SelectSidebarItem(this.selectedItemTitle);

  @override
  List<Object> get props => [selectedItemTitle];
}

// 🎯 Sự kiện reset selection khi về trang home
class ResetSidebarSelection extends SidebarEvent {
  const ResetSidebarSelection();
}
