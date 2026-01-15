// lib/services/sidebar_service.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_item_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';

class SidebarService {
  // 1. CÁC MỤC CỐ ĐỊNH CHO DESKTOP
  static List<SidebarItemModel> getFixedItems() {
    return [
      SidebarItemModel(icon: Icons.favorite_border, title: "Yêu thích"),
      SidebarItemModel(icon: Icons.local_offer_outlined, title: "Khuyến mãi"),
      SidebarItemModel(icon: Icons.star_border, title: "Nổi bật"),
    ];
  }

  // 1b. CÁC MỤC CHUNG CHO MOBILE (theo thứ tự: Bán chạy, Mới nhất, Khuyến mãi, Yêu thích, Nổi bật, Hỗ trợ)
  static List<SidebarItemModel> getMobileTopItems() {
    return [
      SidebarItemModel(icon: Icons.favorite_border, title: "Yêu thích"),
      SidebarItemModel(icon: Icons.local_offer_outlined, title: "Khuyến mãi"),
      SidebarItemModel(icon: Icons.star_border, title: "Nổi bật"),
      SidebarItemModel(icon: Icons.trending_up, title: "Bán chạy"),
      SidebarItemModel(icon: Icons.new_releases_outlined, title: "Mới nhất"),
      // dia điem
      // lich
    ];
  }

  // 🎯 NEW: Convert CategoryModel từ API thành SidebarItemModel
  static List<SidebarItemModel> convertCategoriesToSidebarItems(
    List<CategoryModel> categories,
  ) {
    return categories.map((category) {
      return SidebarItemModel(
        imageUrl: category.imageUrl, // Cloudinary URL
        title: category.name,
        isNew: false, // Có thể thêm logic check new từ createdAt
        categoryId: category.id, // ✅ Truyền categoryId
      );
    }).toList();
  }

  // 🎯 NEW: Convert PromotionCampaign từ API thành SidebarItemModel (cho banner list)
  static List<SidebarItemModel> convertCampaignsToSidebarItems(
    List<PromotionCampaign> campaigns,
  ) {
    return campaigns
        .where((campaign) {
          // ✅ Chỉ lấy campaigns có coverBannerUrl hợp lệ (Cloudinary)
          final url = campaign.coverBannerUrl;
          return url != null &&
              url.isNotEmpty &&
              (url.contains('cloudinary.com') ||
                  url.contains('res.cloudinary.com'));
        })
        .map((campaign) {
          return SidebarItemModel(
            imageUrl: campaign.coverBannerUrl!, // Banner image URL
            title: campaign.campaignName,
            isNew: false,
            campaignSlug: campaign.slug, // ✅ Truyền slug để navigate
          );
        })
        .toList();
  }

  // 2. DANH SÁCH DANH MỤC CÓ THỂ CUỘN (Fallback - empty list)
  // ⚠️ DEPRECATED: Chỉ dùng khi API lỗi hoặc cache trống
  // Trả về empty list để force sử dụng API data
  static List<SidebarItemModel> getScrollableCategoryItems() {
    // ✅ Return empty list - UI sẽ hiển thị skeleton hoặc chờ API
    // Không dùng hardcoded data nữa để đảm bảo dùng API 100%
    return [];
  }

  // 3. CÁC MỤC CỐ ĐỊNH Ở DƯỚI CÙNG (sử dụng Material Icons và bổ sung đầy đủ)
  static List<SidebarItemModel> getFooterItems() {
    return [
      SidebarItemModel(
        icon: Icons.phone_android_outlined,
        title: "Tải ứng dụng",
      ),
      // SidebarItemModel(icon: Icons.campaign_outlined, title: "Nhà quảng cáo"),
      // SidebarItemModel(icon: Icons.info_outline, title: "Về GreenConnect!"),
      // SidebarItemModel(
      //   icon: Icons.business_center_outlined,
      //   title: "Mua sắm doanh nghiệp",
      // ),
      // SidebarItemModel(icon: Icons.help_outline, title: "Trung tâm giúp đỡ"),
      // SidebarItemModel(icon: Icons.lock_outline, title: "Sự riêng tư"),
      // SidebarItemModel(icon: Icons.gavel_outlined, title: "Điều khoản"),
    ];
  }
}
