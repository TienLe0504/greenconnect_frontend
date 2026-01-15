// lib/models/sidebar_item_model.dart
import 'package:flutter/material.dart'; // Vẫn giữ để dùng IconData cho các mục trên cùng

class SidebarItemModel {
  final IconData? icon; // Có thể null nếu dùng imageUrl
  final String? imageUrl; // Mới: Đường dẫn URL của icon
  final String title;
  final bool isNew;
  final String? categoryId; // ✅ ID của category từ API
  final String?
  campaignSlug; // ✅ Slug của campaign từ API (cho banner navigation)

  SidebarItemModel({
    this.icon,
    this.imageUrl, // Cập nhật constructor
    required this.title,
    this.isNew = false,
    this.categoryId, // ✅ Thêm categoryId
    this.campaignSlug, // ✅ Thêm campaignSlug
  }) : assert(
         icon != null || imageUrl != null,
         'Either icon or imageUrl must be provided',
       );
  // Thêm assert để đảm bảo ít nhất một trong hai được cung cấp
}
