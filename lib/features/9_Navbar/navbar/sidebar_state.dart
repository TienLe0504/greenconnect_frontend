// Lớp định nghĩa trạng thái của Sidebar
import 'package:equatable/equatable.dart';

class SidebarState extends Equatable {
  // Chứa thông tin về mục đang được active
  final String activeItemTitle;

  // Trạng thái ban đầu, không có gì active (empty string)
  const SidebarState({this.activeItemTitle = ""});

  @override
  List<Object> get props => [activeItemTitle];
}
