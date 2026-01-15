// lib/manage/settings/models/setting_models.dart

import 'package:flutter/material.dart';

// Footer link icon keys
enum FooterIconKey {
  facebook,
  phone,
  email,
  instagram,
  twitter,
  address,
  download,
}

// Extension để lấy label từ icon key
extension FooterIconKeyExtension on FooterIconKey {
  String get label {
    switch (this) {
      case FooterIconKey.facebook:
        return 'Facebook';
      case FooterIconKey.phone:
        return 'Số điện thoại';
      case FooterIconKey.email:
        return 'Email';
      case FooterIconKey.instagram:
        return 'Instagram';
      case FooterIconKey.twitter:
        return 'Twitter';
      case FooterIconKey.address:
        return 'Địa chỉ';
      case FooterIconKey.download:
        return 'Tải ứng dụng';
    }
  }
}

// Footer link - Đơn giản hóa cho footer settings
class FooterLink {
  final String? id; // ✅ Nullable: null = tạo mới, UUID = cập nhật
  final String? sectionId; // ✅ Nullable: Backend tự set khi tạo mới
  FooterIconKey iconKey; // Icon/loại nội dung
  String value; // Giá trị (URL, text...)
  bool isActive; // ✅ Thêm isActive field

  FooterLink({
    this.id, // ✅ Không required - null khi tạo mới
    this.sectionId, // ✅ Không required - null khi tạo mới
    required this.iconKey,
    required this.value,
    this.isActive = true, // ✅ Mặc định active
  });
}

// Footer section - Tiêu đề cố định (Công ty, Cần giúp đỡ, Địa chỉ, Tải ứng dụng)
class FooterSection {
  final String? id; // ✅ Nullable: null = tạo mới, UUID = cập nhật
  String name; // Tiêu đề (có thể edit)
  int sortOrder; // Thứ tự hiển thị
  bool isActive; // ✅ Thêm isActive field
  List<FooterLink> links; // Các item có thể chỉnh sửa

  FooterSection({
    this.id, // ✅ Không required - null khi tạo mới
    required this.name,
    required this.sortOrder,
    this.isActive = true, // ✅ Mặc định active
    List<FooterLink>? links,
  }) : links = links ?? [];
}

// Dựa trên bảng: regions
class Region {
  final String id;
  final String name;
  final String slug;
  final int sortOrder;
  bool isActive;

  Region({
    required this.id,
    required this.name,
    required this.slug,
    required this.sortOrder,
    required this.isActive,
  });
}

// Dựa trên bảng: region_addresses
class RegionAddress {
  final String id;
  final String regionId;
  final String fullAddress;
  final String? ward;
  final String? district;
  final String? city;
  final String? wardNew;
  final String? cityNew;
  final String addressType; // OLD, NEW
  final int sortOrder;
  bool isActive;

  RegionAddress({
    required this.id,
    required this.regionId,
    required this.fullAddress,
    this.ward,
    this.district,
    this.city,
    this.wardNew,
    this.cityNew,
    required this.addressType,
    required this.sortOrder,
    required this.isActive,
  });
}

// Dựa trên bảng: shipping_time_slots
class ShippingTimeSlot {
  final String id;
  final String slug;
  String serviceName;
  TimeOfDay startTime;
  TimeOfDay endTime;
  TimeOfDay cutoffTime;
  bool isActive;

  ShippingTimeSlot({
    required this.id,
    required this.slug,
    required this.serviceName,
    required this.startTime,
    required this.endTime,
    required this.cutoffTime,
    required this.isActive,
  });
}
