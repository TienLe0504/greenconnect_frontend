// 📦 Footer Models - Quản lý dữ liệu footer từ API
//
// Models:
// - FooterLink: Link/nội dung trong footer section
// - FooterSection: Nhóm footer (Công ty, Cần giúp đỡ, Địa chỉ, Tải ứng dụng)
// - FooterResponse: Response chứa toàn bộ footer data
// - FooterBulkUpdateRequest: Request bulk update cho nút "Lưu tất cả"

import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';

/// FooterLink Model
class FooterLinkModel {
  final String id;
  final String sectionId;
  final FooterIconKey iconKey;
  final String value;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FooterLinkModel({
    required this.id,
    required this.sectionId,
    required this.iconKey,
    required this.value,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory FooterLinkModel.fromJson(Map<String, dynamic> json) {
    return FooterLinkModel(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      iconKey: _parseIconKey(json['iconKey'] as String),
      value: json['value'] as String,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sectionId': sectionId,
      'iconKey': _iconKeyToString(iconKey),
      'value': value,
      'isActive': isActive,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  /// Convert sang FooterLink (UI model)
  FooterLink toFooterLink() {
    return FooterLink(
      id: id,
      sectionId: sectionId,
      iconKey: iconKey,
      value: value,
      isActive: isActive,
    );
  }

  /// Helper: Parse icon key từ string (backend trả về UPPERCASE)
  static FooterIconKey _parseIconKey(String iconKey) {
    switch (iconKey.toUpperCase()) {
      case 'FACEBOOK':
        return FooterIconKey.facebook;
      case 'INSTAGRAM':
        return FooterIconKey.instagram;
      case 'TWITTER':
        return FooterIconKey.twitter;
      case 'PHONE':
        return FooterIconKey.phone;
      case 'EMAIL':
        return FooterIconKey.email;
      case 'ADDRESS':
        return FooterIconKey.address;
      case 'DOWNLOAD':
        return FooterIconKey.download;
      default:
        return FooterIconKey.facebook; // Fallback
    }
  }

  /// Helper: Convert icon key sang string (gửi backend UPPERCASE)
  static String _iconKeyToString(FooterIconKey iconKey) {
    return iconKey.name.toUpperCase();
  }

  FooterLinkModel copyWith({
    String? id,
    String? sectionId,
    FooterIconKey? iconKey,
    String? value,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FooterLinkModel(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      iconKey: iconKey ?? this.iconKey,
      value: value ?? this.value,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// FooterSection Model
class FooterSectionModel {
  final String id;
  final String name;
  final int sortOrder;
  final bool isActive;
  final List<FooterLinkModel> links;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FooterSectionModel({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.isActive = true,
    this.links = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory FooterSectionModel.fromJson(Map<String, dynamic> json) {
    return FooterSectionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      sortOrder: json['sortOrder'] as int,
      isActive: json['isActive'] as bool? ?? true,
      links:
          (json['links'] as List<dynamic>?)
              ?.map(
                (link) =>
                    FooterLinkModel.fromJson(link as Map<String, dynamic>),
              )
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'links': links.map((link) => link.toJson()).toList(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  /// Convert sang FooterSection (UI model)
  FooterSection toFooterSection() {
    return FooterSection(
      id: id,
      name: name,
      sortOrder: sortOrder,
      isActive: isActive,
      links: links.map((link) => link.toFooterLink()).toList(),
    );
  }

  FooterSectionModel copyWith({
    String? id,
    String? name,
    int? sortOrder,
    bool? isActive,
    List<FooterLinkModel>? links,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FooterSectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      links: links ?? this.links,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// FooterResponse Model
class FooterResponseModel {
  final List<FooterSectionModel> sections;

  FooterResponseModel({required this.sections});

  factory FooterResponseModel.fromJson(Map<String, dynamic> json) {
    return FooterResponseModel(
      sections:
          (json['sections'] as List<dynamic>?)
              ?.map(
                (section) => FooterSectionModel.fromJson(
                  section as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'sections': sections.map((section) => section.toJson()).toList()};
  }

  /// Convert sang List<FooterSection> (UI model)
  List<FooterSection> toFooterSections() {
    return sections.map((section) => section.toFooterSection()).toList();
  }
}

/// FooterBulkUpdateRequest - Request cho API bulk update
class FooterBulkUpdateRequest {
  final List<BulkSectionData> sections;
  final List<String> deletedSectionIds;
  final List<String> deletedLinkIds;

  FooterBulkUpdateRequest({
    required this.sections,
    this.deletedSectionIds = const [],
    this.deletedLinkIds = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'sections': sections.map((s) => s.toJson()).toList(),
      'deletedSectionIds': deletedSectionIds,
      'deletedLinkIds': deletedLinkIds,
    };
  }
}

/// BulkSectionData - Section data trong bulk update request
class BulkSectionData {
  final String? id; // null = tạo mới
  final String name;
  final int sortOrder;
  final bool isActive;
  final List<BulkLinkData> links;

  BulkSectionData({
    this.id,
    required this.name,
    required this.sortOrder,
    this.isActive = true,
    this.links = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'links': links.map((l) => l.toJson()).toList(),
    };
  }

  /// Convert từ FooterSection (UI model)
  factory BulkSectionData.fromFooterSection(FooterSection section) {
    return BulkSectionData(
      id: section.id, // ✅ null khi tạo mới, UUID khi cập nhật
      name: section.name,
      sortOrder: section.sortOrder,
      isActive: section.isActive,
      links: section.links
          .map((link) => BulkLinkData.fromFooterLink(link))
          .toList(),
    );
  }
}

/// BulkLinkData - Link data trong bulk update request
class BulkLinkData {
  final String? id; // null = tạo mới
  final String iconKey; // UPPERCASE: FACEBOOK, INSTAGRAM, etc.
  final String value;
  final bool isActive;

  BulkLinkData({
    this.id,
    required this.iconKey,
    required this.value,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {'id': id, 'iconKey': iconKey, 'value': value, 'isActive': isActive};
  }

  /// Convert từ FooterLink (UI model)
  factory BulkLinkData.fromFooterLink(FooterLink link) {
    return BulkLinkData(
      id: link.id, // ✅ null khi tạo mới, UUID khi cập nhật
      iconKey: link.iconKey.name.toUpperCase(), // FACEBOOK, INSTAGRAM, etc.
      value: link.value,
      isActive: link.isActive,
    );
  }
}

/// FooterBulkUpdateResponse - Response từ bulk update API
class FooterBulkUpdateResponse {
  final int sectionsCreated;
  final int sectionsUpdated;
  final int sectionsDeleted;
  final int linksCreated;
  final int linksUpdated;
  final int linksDeleted;

  FooterBulkUpdateResponse({
    required this.sectionsCreated,
    required this.sectionsUpdated,
    required this.sectionsDeleted,
    required this.linksCreated,
    required this.linksUpdated,
    required this.linksDeleted,
  });

  factory FooterBulkUpdateResponse.fromJson(Map<String, dynamic> json) {
    return FooterBulkUpdateResponse(
      sectionsCreated: (json['sectionsCreated'] as int?) ?? 0,
      sectionsUpdated: (json['sectionsUpdated'] as int?) ?? 0,
      sectionsDeleted: (json['sectionsDeleted'] as int?) ?? 0,
      linksCreated: (json['linksCreated'] as int?) ?? 0,
      linksUpdated: (json['linksUpdated'] as int?) ?? 0,
      linksDeleted: (json['linksDeleted'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sectionsCreated': sectionsCreated,
      'sectionsUpdated': sectionsUpdated,
      'sectionsDeleted': sectionsDeleted,
      'linksCreated': linksCreated,
      'linksUpdated': linksUpdated,
      'linksDeleted': linksDeleted,
    };
  }
}
