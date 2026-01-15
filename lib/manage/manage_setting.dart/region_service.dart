// /// File: region_service.dart
// /// Purpose: Quản lý logic CRUD cho Region và RegionAddress
// ///
// /// Tách logic khỏi Widget để dễ test và maintain
// /// Khi có BLoC, chỉ cần thay service này mà không cần sửa UI

// import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';

// /// Service quản lý tất cả tương tác với Region & RegionAddress
// class RegionService {
//   /// Danh sách regions (in-memory, sau sẽ kết nối DB)
//   final List<Region> regions;

//   /// Danh sách region addresses (in-memory, sau sẽ kết nối DB)
//   final List<RegionAddress> regionAddresses;

//   RegionService({required this.regions, required this.regionAddresses});

//   // ========== REGION CRUD ==========

//   /// Thêm region mới
//   void addRegion(String name, String slug) {
//     final newRegion = Region(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       name: name,
//       slug: slug,
//       sortOrder: regions.length,
//       isActive: true,
//     );
//     regions.add(newRegion);
//   }

//   /// Cập nhật region (name, slug, isActive)
//   void updateRegion(
//     String regionId, {
//     required String name,
//     required String slug,
//     required bool isActive,
//   }) {
//     final index = regions.indexWhere((r) => r.id == regionId);
//     if (index >= 0) {
//       final oldRegion = regions[index];
//       regions[index] = Region(
//         id: oldRegion.id,
//         name: name,
//         slug: slug,
//         sortOrder: oldRegion.sortOrder,
//         isActive: isActive,
//       );
//     }
//   }

//   /// Xóa region + tất cả địa chỉ con (cascade delete)
//   void deleteRegion(String regionId) {
//     regions.removeWhere((r) => r.id == regionId);
//     regionAddresses.removeWhere((a) => a.regionId == regionId);
//   }

//   /// Lấy region theo ID
//   Region? getRegion(String regionId) {
//     try {
//       return regions.firstWhere((r) => r.id == regionId);
//     } catch (e) {
//       return null;
//     }
//   }

//   /// Lấy số địa chỉ của 1 khu vực
//   int getAddressCountByRegion(String regionId) {
//     return regionAddresses.where((a) => a.regionId == regionId).length;
//   }

//   // ========== REGION ADDRESS CRUD ==========

//   /// Thêm địa chỉ mới vào khu vực
//   void addRegionAddress({
//     required String regionId,
//     required String fullAddress,
//     String? city,
//     String? district,
//     String? ward,
//     String? cityNew,
//     String? wardNew,
//     required String addressType, // 'OLD' or 'NEW'
//     required bool isActive,
//   }) {
//     final newAddress = RegionAddress(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       regionId: regionId,
//       fullAddress: fullAddress,
//       city: city,
//       district: district,
//       ward: ward,
//       cityNew: cityNew,
//       wardNew: wardNew,
//       addressType: addressType,
//       sortOrder: regionAddresses.length,
//       isActive: isActive,
//     );
//     regionAddresses.add(newAddress);
//   }

//   /// Cập nhật địa chỉ hiện có
//   void updateRegionAddress(
//     String addressId, {
//     required String fullAddress,
//     String? city,
//     String? district,
//     String? ward,
//     String? cityNew,
//     String? wardNew,
//     required String addressType,
//     required bool isActive,
//   }) {
//     final index = regionAddresses.indexWhere((a) => a.id == addressId);
//     if (index >= 0) {
//       final oldAddress = regionAddresses[index];
//       regionAddresses[index] = RegionAddress(
//         id: oldAddress.id,
//         regionId: oldAddress.regionId,
//         fullAddress: fullAddress,
//         city: city,
//         district: district,
//         ward: ward,
//         cityNew: cityNew,
//         wardNew: wardNew,
//         addressType: addressType,
//         sortOrder: oldAddress.sortOrder,
//         isActive: isActive,
//       );
//     }
//   }

//   /// Xóa 1 địa chỉ
//   void deleteRegionAddress(String addressId) {
//     regionAddresses.removeWhere((a) => a.id == addressId);
//   }

//   /// Lấy địa chỉ theo ID
//   RegionAddress? getRegionAddress(String addressId) {
//     try {
//       return regionAddresses.firstWhere((a) => a.id == addressId);
//     } catch (e) {
//       return null;
//     }
//   }

//   /// Lấy tất cả địa chỉ của 1 khu vực
//   List<RegionAddress> getAddressesByRegion(String regionId) {
//     return regionAddresses.where((a) => a.regionId == regionId).toList();
//   }

//   /// Kiểm tra region có địa chỉ không
//   bool hasAddresses(String regionId) {
//     return regionAddresses.any((a) => a.regionId == regionId);
//   }

//   /// Đếm địa chỉ active của 1 khu vực
//   int getActiveAddressCount(String regionId) {
//     return regionAddresses
//         .where((a) => a.regionId == regionId && a.isActive)
//         .length;
//   }

//   // ========== HELPER METHODS ==========

//   /// Lấy thống kê về khu vực
//   Map<String, dynamic> getRegionStats(String regionId) {
//     final addresses = getAddressesByRegion(regionId);
//     final activeCount = addresses.where((a) => a.isActive).length;

//     return {
//       'totalAddresses': addresses.length,
//       'activeAddresses': activeCount,
//       'inactiveAddresses': addresses.length - activeCount,
//       'hasOldSystem': addresses.any((a) => a.addressType == 'OLD'),
//       'hasNewSystem': addresses.any((a) => a.addressType == 'NEW'),
//     };
//   }

//   /// Kiểm tra slug đã tồn tại không
//   bool slugExists(String slug, [String? excludeRegionId]) {
//     return regions.any(
//       (r) =>
//           r.slug == slug &&
//           (excludeRegionId == null || r.id != excludeRegionId),
//     );
//   }
// }
