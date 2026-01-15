// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:green_connect/manage/common/admin_colors.dart';
// import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';
// import 'package:green_connect/manage/manage_setting.dart/region_service.dart';
// import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
// import 'package:green_connect/features/13_account/Profile/widgets/admin_add_address_dialog.dart';
// import 'package:green_connect/features/13_account/Profile/services/address_data_service.dart';

// class RegionSettingsTab extends StatefulWidget {
//   final List<Region> regions;
//   final List<RegionAddress> regionAddresses;
//   final RegionService regionService;
//   final Map<String, bool> expandedRegions;
//   final VoidCallback onDataChanged; // Callback khi dữ liệu thay đổi

//   const RegionSettingsTab({
//     Key? key,
//     required this.regions,
//     required this.regionAddresses,
//     required this.regionService,
//     required this.expandedRegions,
//     required this.onDataChanged,
//   }) : super(key: key);

//   @override
//   State<RegionSettingsTab> createState() => _RegionSettingsTabState();
// }

// class _RegionSettingsTabState extends State<RegionSettingsTab> {
//   late Map<String, bool> _expandedRegions;

//   @override
//   void initState() {
//     super.initState();
//     _expandedRegions = Map.from(widget.expandedRegions);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _buildCard(
//           title: 'Khu vực Giao hàng',
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Danh sách khu vực
//               ...widget.regions.map((region) {
//                 final isExpanded = _expandedRegions[region.id] ?? false;
//                 final addresses = widget.regionService.getAddressesByRegion(
//                   region.id,
//                 );

//                 return Column(
//                   children: [
//                     // ===== HEADER KHU VỰC =====
//                     Container(
//                       margin: const EdgeInsets.only(bottom: 8),
//                       decoration: BoxDecoration(
//                         color: AdminColors.white,
//                         border: Border.all(color: AdminColors.border),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: InkWell(
//                         onTap: () {
//                           setState(() {
//                             _expandedRegions[region.id] = !isExpanded;
//                             widget.expandedRegions[region.id] = !isExpanded;
//                           });
//                         },
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 10,
//                           ),
//                           child: Row(
//                             children: [
//                               // Icon mở rộng
//                               Icon(
//                                 isExpanded
//                                     ? Icons.expand_less
//                                     : Icons.expand_more,
//                                 size: 20,
//                                 color: AdminColors.primary,
//                               ),
//                               const SizedBox(width: 8),

//                               // Tên khu vực + số địa chỉ + status
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Row(
//                                       children: [
//                                         Expanded(
//                                           child: Text(
//                                             region.name,
//                                             style: GoogleFonts.montserrat(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.w600,
//                                               color: AdminColors.textPrimary,
//                                             ),
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Container(
//                                           padding: const EdgeInsets.symmetric(
//                                             horizontal: 6,
//                                             vertical: 2,
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: region.isActive
//                                                 ? Colors.green.shade100
//                                                 : Colors.grey.shade200,
//                                             borderRadius: BorderRadius.circular(
//                                               12,
//                                             ),
//                                           ),
//                                           child: Text(
//                                             region.isActive ? '✓ Bật' : '○ Tắt',
//                                             style: GoogleFonts.montserrat(
//                                               fontSize: 9,
//                                               fontWeight: FontWeight.w600,
//                                               color: region.isActive
//                                                   ? Colors.green.shade800
//                                                   : Colors.grey.shade800,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 2),
//                                     Text(
//                                       '${addresses.length} địa chỉ',
//                                       style: GoogleFonts.montserrat(
//                                         fontSize: 11,
//                                         color: AdminColors.textSecondary,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),

//                               // Nút sửa (Edit)
//                               SizedBox(
//                                 width: 40,
//                                 child: IconButton(
//                                   icon: Icon(
//                                     Icons.edit,
//                                     size: 16,
//                                     color: AdminColors.primary,
//                                   ),
//                                   onPressed: () {
//                                     _showRegionDialog(region);
//                                   },
//                                   splashRadius: 20,
//                                   padding: EdgeInsets.zero,
//                                 ),
//                               ),

//                               // Toggle Active/Inactive
//                               Transform.scale(
//                                 scale: 0.8,
//                                 child: Switch(
//                                   value: region.isActive,
//                                   onChanged: (value) {
//                                     _toggleRegionActive(region);
//                                   },
//                                   activeColor: AdminColors.success,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),

//                     // ===== NỘI DUNG (ĐỊA CHỈ) - KHI MỞ RỘNG =====
//                     if (isExpanded)
//                       Container(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade50,
//                           border: Border(
//                             left: BorderSide(
//                               color: AdminColors.primary,
//                               width: 3,
//                             ),
//                           ),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Danh sách địa chỉ
//                             if (addresses.isEmpty)
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 12,
//                                 ),
//                                 child: Text(
//                                   'Chưa có địa chỉ',
//                                   style: GoogleFonts.montserrat(
//                                     fontSize: 12,
//                                     color: AdminColors.textSecondary,
//                                     fontStyle: FontStyle.italic,
//                                   ),
//                                 ),
//                               )
//                             else
//                               ...addresses.map((addr) {
//                                 return Container(
//                                   margin: const EdgeInsets.only(bottom: 8),
//                                   padding: const EdgeInsets.all(10),
//                                   decoration: BoxDecoration(
//                                     color: AdminColors.white,
//                                     border: Border.all(
//                                       color: AdminColors.border,
//                                     ),
//                                     borderRadius: BorderRadius.circular(6),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Expanded(
//                                         child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               addr.fullAddress,
//                                               style: GoogleFonts.montserrat(
//                                                 fontSize: 12,
//                                                 fontWeight: FontWeight.w500,
//                                                 color: AdminColors.textPrimary,
//                                               ),
//                                               maxLines: 2,
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                             const SizedBox(height: 4),
//                                             Row(
//                                               children: [
//                                                 // Badge loại
//                                                 Container(
//                                                   padding:
//                                                       const EdgeInsets.symmetric(
//                                                         horizontal: 6,
//                                                         vertical: 2,
//                                                       ),
//                                                   decoration: BoxDecoration(
//                                                     color:
//                                                         addr.addressType ==
//                                                             'OLD'
//                                                         ? Colors.blue.shade100
//                                                         : Colors.green.shade100,
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           12,
//                                                         ),
//                                                   ),
//                                                   child: Text(
//                                                     addr.addressType == 'OLD'
//                                                         ? '63 tỉnh'
//                                                         : '34 tỉnh',
//                                                     style:
//                                                         GoogleFonts.montserrat(
//                                                           fontSize: 9,
//                                                           fontWeight:
//                                                               FontWeight.w600,
//                                                           color:
//                                                               addr.addressType ==
//                                                                   'OLD'
//                                                               ? Colors
//                                                                     .blue
//                                                                     .shade800
//                                                               : Colors
//                                                                     .green
//                                                                     .shade800,
//                                                         ),
//                                                   ),
//                                                 ),
//                                                 const SizedBox(width: 6),
//                                                 // Badge trạng thái
//                                                 Container(
//                                                   padding:
//                                                       const EdgeInsets.symmetric(
//                                                         horizontal: 6,
//                                                         vertical: 2,
//                                                       ),
//                                                   decoration: BoxDecoration(
//                                                     color: addr.isActive
//                                                         ? Colors.green.shade100
//                                                         : Colors.grey.shade200,
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           12,
//                                                         ),
//                                                   ),
//                                                   child: Text(
//                                                     addr.isActive
//                                                         ? '✓ Hoạt động'
//                                                         : '○ Tắt',
//                                                     style:
//                                                         GoogleFonts.montserrat(
//                                                           fontSize: 9,
//                                                           fontWeight:
//                                                               FontWeight.w600,
//                                                           color: addr.isActive
//                                                               ? Colors
//                                                                     .green
//                                                                     .shade800
//                                                               : Colors
//                                                                     .grey
//                                                                     .shade800,
//                                                         ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       const SizedBox(width: 6),

//                                       // Nút sửa
//                                       SizedBox(
//                                         width: 36,
//                                         child: IconButton(
//                                           icon: Icon(
//                                             Icons.edit,
//                                             size: 14,
//                                             color: AdminColors.primary,
//                                           ),
//                                           onPressed: () {
//                                             _showRegionAddressDialog(
//                                               region,
//                                               addr,
//                                             );
//                                           },
//                                           splashRadius: 16,
//                                           padding: EdgeInsets.zero,
//                                         ),
//                                       ),

//                                       // Toggle Active/Inactive
//                                       Transform.scale(
//                                         scale: 0.7,
//                                         child: Switch(
//                                           value: addr.isActive,
//                                           onChanged: (value) {
//                                             _toggleAddressActive(addr);
//                                           },
//                                           activeColor: AdminColors.success,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               }),

//                             const SizedBox(height: 8),

//                             // Nút thêm địa chỉ - Center
//                             Center(
//                               child: SizedBox(
//                                 width: 300,
//                                 child: OutlinedButton.icon(
//                                   onPressed: () {
//                                     _showRegionAddressDialog(region);
//                                   },
//                                   icon: Icon(Icons.add, size: 14),
//                                   label: Text(
//                                     'Thêm địa chỉ',
//                                     style: GoogleFonts.montserrat(fontSize: 11),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 );
//               }),

//               const SizedBox(height: 12),

//               // Nút thêm khu vực mới - Center
//               Center(
//                 child: SizedBox(
//                   width: 300,
//                   child: OutlinedButton.icon(
//                     onPressed: () {
//                       _showRegionDialog();
//                     },
//                     icon: Icon(Icons.add, size: 14),
//                     label: Text(
//                       'Thêm khu vực mới',
//                       style: GoogleFonts.montserrat(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   // ========================================
//   // HÀM DIALOG & TOGGLE
//   // ========================================

//   /// Toggle Active/Inactive cho Region
//   void _toggleRegionActive(Region region) {
//     widget.regionService.updateRegion(
//       region.id,
//       name: region.name,
//       slug: region.slug,
//       isActive: !region.isActive,
//     );
//     widget.onDataChanged();
//     setState(() {});
//   }

//   /// Toggle Active/Inactive cho Address
//   void _toggleAddressActive(RegionAddress address) {
//     widget.regionService.updateRegionAddress(
//       address.id,
//       fullAddress: address.fullAddress,
//       city: address.city,
//       district: address.district,
//       ward: address.ward,
//       cityNew: address.cityNew,
//       wardNew: address.wardNew,
//       addressType: address.addressType,
//       isActive: !address.isActive,
//     );
//     widget.onDataChanged();
//     setState(() {});
//   }

//   /// Dialog thêm/sửa tên khu vực (Region)
//   Future<void> _showRegionDialog([Region? regionToEdit]) async {
//     final nameController = TextEditingController(
//       text: regionToEdit?.name ?? '',
//     );
//     final slugController = TextEditingController(
//       text: regionToEdit?.slug ?? '',
//     );

//     await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: AdminColors.white,
//         title: Text(
//           regionToEdit == null ? 'Thêm khu vực mới' : 'Sửa khu vực',
//           style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextFormField(
//               controller: nameController,
//               decoration: _buildInputDecoration(label: 'Tên khu vực'),
//             ),
//             const SizedBox(height: 12),
//             TextFormField(
//               controller: slugController,
//               decoration: _buildInputDecoration(
//                 label: 'Slug (URL-friendly)',
//                 hint: 'vd: hcm, mekong',
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Hủy', style: GoogleFonts.montserrat()),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               final nameText = nameController.text.trim();
//               final slugText = slugController.text.trim();

//               // Validation
//               if (nameText.isEmpty) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Vui lòng nhập tên khu vực')),
//                 );
//                 return;
//               }

//               if (slugText.isEmpty) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Vui lòng nhập slug')),
//                 );
//                 return;
//               }

//               // Kiểm tra slug đã tồn tại không
//               if (widget.regionService.slugExists(slugText, regionToEdit?.id)) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Slug này đã tồn tại')),
//                 );
//                 return;
//               }

//               // Thêm hoặc cập nhật
//               if (regionToEdit == null) {
//                 widget.regionService.addRegion(nameText, slugText);
//                 if (widget.regions.isNotEmpty) {
//                   _expandedRegions[widget.regions.last.id] = true;
//                 }
//               } else {
//                 widget.regionService.updateRegion(
//                   regionToEdit.id,
//                   name: nameText,
//                   slug: slugText,
//                   isActive: regionToEdit.isActive,
//                 );
//               }

//               widget.onDataChanged();
//               setState(() {});
//               Navigator.pop(context, true);
//             },
//             child: Text(
//               regionToEdit == null ? 'Thêm' : 'Lưu',
//               style: GoogleFonts.montserrat(),
//             ),
//           ),
//         ],
//       ),
//     );

//     nameController.dispose();
//     slugController.dispose();
//   }

//   /// Dialog thêm/sửa địa chỉ khu vực
//   Future<void> _showRegionAddressDialog(
//     Region region, [
//     RegionAddress? addressToEdit,
//   ]) async {
//     // Chuyển đổi RegionAddress -> Address
//     Address? initialAddress;
//     if (addressToEdit != null) {
//       if (addressToEdit.addressType == 'OLD') {
//         // 63 tỉnh: có tỉnh, huyện, phường
//         // Lookup codes từ names để có thể load districts/wards
//         final provinceCode = await _getProvinceCode63(addressToEdit.city ?? '');
//         final districtCode = await _getDistrictCode63(
//           addressToEdit.district ?? '',
//         );
//         final wardCode = await _getWardCode63(addressToEdit.ward ?? '');

//         initialAddress = Address(
//           id: addressToEdit.id,
//           fullName: 'Địa chỉ khu vực',
//           phoneNumber: '',
//           province: addressToEdit.city ?? '',
//           provinceCode: provinceCode,
//           district: addressToEdit.district ?? '',
//           districtCode: districtCode,
//           ward: addressToEdit.ward ?? '',
//           wardCode: wardCode,
//           detailAddress: addressToEdit.fullAddress,
//           instructions: null,
//           isDefault: false,
//           isPreMerge: true,
//           district63: null,
//           districtCode63: null,
//         );
//       } else {
//         // 34 tỉnh: có tỉnh, phường
//         // Lookup codes từ names để có thể load wards
//         final provinceCode = await _getProvinceCode34(
//           addressToEdit.cityNew ?? '',
//         );
//         final wardCode = await _getWardCode34(addressToEdit.wardNew ?? '');

//         initialAddress = Address(
//           id: addressToEdit.id,
//           fullName: 'Địa chỉ khu vực',
//           phoneNumber: '',
//           province: addressToEdit.cityNew ?? '',
//           provinceCode: provinceCode,
//           district: '',
//           districtCode: null,
//           ward: addressToEdit.wardNew ?? '',
//           wardCode: wardCode,
//           detailAddress: addressToEdit.fullAddress,
//           instructions: null,
//           isDefault: false,
//           isPreMerge: false,
//           // Lưu district63 cũ để nếu convert sang 63 tỉnh
//           district63: addressToEdit.district,
//           districtCode63: null,
//         );
//       }
//     }

//     // Mở AdminAddAddressDialog
//     final newAddressData = await showDialog<Address>(
//       context: context,
//       builder: (dialogContext) {
//         return AdminAddAddressDialog(
//           initialAddress: initialAddress,
//           onSave: (address) async {
//             if (addressToEdit == null) {
//               // THÊM MỚI
//               widget.regionService.addRegionAddress(
//                 regionId: region.id,
//                 fullAddress: address.detailAddress,
//                 city: address.isPreMerge ? address.province : null,
//                 district: address.isPreMerge ? address.district : null,
//                 ward: address.isPreMerge ? address.ward : null,
//                 cityNew: !address.isPreMerge ? address.province : null,
//                 wardNew: !address.isPreMerge ? address.ward : null,
//                 addressType: address.isPreMerge ? 'OLD' : 'NEW',
//                 isActive: true,
//               );
//             } else {
//               // CẬP NHẬT
//               widget.regionService.updateRegionAddress(
//                 address.id,
//                 fullAddress: address.detailAddress,
//                 city: address.isPreMerge ? address.province : null,
//                 district: address.isPreMerge ? address.district : null,
//                 ward: address.isPreMerge ? address.ward : null,
//                 cityNew: !address.isPreMerge ? address.province : null,
//                 wardNew: !address.isPreMerge ? address.ward : null,
//                 addressType: address.isPreMerge ? 'OLD' : 'NEW',
//                 isActive: addressToEdit.isActive,
//               );
//             }

//             print('[Region Settings] Lưu địa chỉ:');
//             print('  - Region: ${region.name}');
//             print('  - Address: ${address.detailAddress}');
//             print(
//               '  - Type: ${address.isPreMerge ? "OLD (63 tỉnh)" : "NEW (34 tỉnh)"}',
//             );
//           },
//         );
//       },
//     );

//     if (newAddressData != null) {
//       widget.onDataChanged();
//       setState(() {});
//     }
//   }

//   // ========================================
//   // HELPER WIDGETS
//   // ========================================

//   Widget _buildCard({required String title, required Widget child}) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 24),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AdminColors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AdminColors.border),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: GoogleFonts.montserrat(
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//               color: AdminColors.textPrimary,
//             ),
//           ),
//           const SizedBox(height: 16),
//           child,
//         ],
//       ),
//     );
//   }

//   InputDecoration _buildInputDecoration({required String label, String? hint}) {
//     return InputDecoration(
//       labelText: label,
//       hintText: hint,
//       labelStyle: GoogleFonts.montserrat(
//         color: AdminColors.textSecondary,
//         fontSize: 12,
//       ),
//       hintStyle: GoogleFonts.montserrat(
//         color: AdminColors.textHint,
//         fontSize: 12,
//       ),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: AdminColors.border),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: AdminColors.border),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: AdminColors.primary, width: 2),
//       ),
//     );
//   }

//   // ========================================
//   // HELPER METHODS - Lookup province/district/ward codes
//   // ========================================

//   /// Get province code từ province name (63 tỉnh) - ✅ Return String
//   Future<String?> _getProvinceCode63(String provinceName) async {
//     return await AddressDataService.getProvinceCode63(provinceName);
//   }

//   /// Get district code từ district name (63 tỉnh) - ✅ Return String
//   Future<String?> _getDistrictCode63(String districtName) async {
//     return await AddressDataService.getDistrictCode63(districtName);
//   }

//   /// Get ward code từ ward name (63 tỉnh) - ✅ Return String
//   Future<String?> _getWardCode63(String wardName) async {
//     return await AddressDataService.getWardCode63(wardName);
//   }

//   /// Get province code từ province name (34 tỉnh) - ✅ Return String
//   Future<String?> _getProvinceCode34(String provinceName) async {
//     return await AddressDataService.getProvinceCode34(provinceName);
//   }

//   /// Get ward code từ ward name (34 tỉnh) - ✅ Return String
//   Future<String?> _getWardCode34(String wardName) async {
//     return await AddressDataService.getWardCode34(wardName);
//   }
// }
