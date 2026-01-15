// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// import 'package:green_connect/manage/layout/admin_layout.dart';
// import 'package:green_connect/manage/user/model/userTestModel.dart';

// // Bảng màu (Giữ nguyên)
// class _AdminColors {
//   static const Color primary = Color(0xFF2196F3);
//   static const Color background = Color(0xFFFAFAFA);
//   static const Color white = Colors.white;
//   static const Color border = Color(0xFFE0E0E0);
//   static const Color textPrimary = Color(0xFF000000);
//   static const Color textSecondary = Color(0xFF666666);
//   static const Color success = Color(0xFF4CAF50);
//   static const Color error = Color(0xFFF44336);
//   static const Color warning = Color(0xFFFF9800);
//   static const Color info = Color(0xFF2196F3);
// }

// // Model giả để code chạy được
// String enumToString(Object o) => o.toString().split('.').last;
// String orderStatusToString(OrderStatus status) => enumToString(status);

// class AdminCustomerViewScreen extends StatefulWidget {
//   final String userId;
//   const AdminCustomerViewScreen({super.key, required this.userId});

//   @override
//   State<AdminCustomerViewScreen> createState() =>
//       _AdminCustomerViewScreenState();
// }

// class _AdminCustomerViewScreenState extends State<AdminCustomerViewScreen> {
//   late User _user;
//   late List<Order> _orders;
//   int _currentPage = 1;
//   final int _itemsPerPage = 8;

//   // Trạng thái tạm cho chỉnh sửa
//   late UserStatus _tempStatus;
//   late double _tempLoyaltyPoints;
//   bool _hasChanges = false;

//   @override
//   void initState() {
//     super.initState();
//     // Tìm khách hàng trong danh sách
//     _user = testUsers.firstWhere(
//       (u) =>
//           u.id == widget.userId &&
//           u.roles.any((r) => r.role == UserRoleType.CUSTOMER),
//       orElse: () => testUsers.first,
//     );
//     _orders = _user.orders;
//     _orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));

//     _tempStatus = _user.status;
//     _tempLoyaltyPoints = _user.loyaltyPoints;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AdminLayout(
//       pageTitle: 'Chi Tiết Khách Hàng',
//       currentRoute: '/manage/customers',
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             _buildHeader(),
//             const SizedBox(height: 24),
//             LayoutBuilder(
//               builder: (context, constraints) {
//                 if (constraints.maxWidth > 1000) {
//                   return Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         flex: 4,
//                         child: Column(
//                           children: [
//                             _buildPersonalInfoCard(),
//                             const SizedBox(height: 20),
//                             _buildAdminActionsCard(),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 20),
//                       Expanded(
//                         flex: 6,
//                         child: Column(
//                           children: [
//                             _buildAddressCard(),
//                             const SizedBox(height: 20),
//                             _buildLoyaltyPointsCard(),
//                             const SizedBox(height: 20),
//                             _buildPurchaseHistoryCard(),
//                           ],
//                         ),
//                       ),
//                     ],
//                   );
//                 } else {
//                   return Column(
//                     children: [
//                       _buildPersonalInfoCard(),
//                       const SizedBox(height: 20),
//                       _buildAddressCard(),
//                       const SizedBox(height: 20),
//                       _buildAdminActionsCard(),
//                       const SizedBox(height: 20),
//                       _buildLoyaltyPointsCard(),
//                       const SizedBox(height: 20),
//                       _buildPurchaseHistoryCard(),
//                     ],
//                   );
//                 }
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // =========================================================================
//   // ==                CÁC WIDGET GỐC - GIỮ NGUYÊN HOÀN TOÀN                 ==
//   // =========================================================================
//   Widget _buildHeader() {
//     return Row(
//       children: [
//         IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         const SizedBox(width: 8),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               _user.fullName,
//               style: GoogleFonts.montserrat(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: _AdminColors.textPrimary,
//               ),
//             ),
//             Text(
//               'Khách hàng #${_user.userCode}',
//               style: GoogleFonts.montserrat(
//                 fontSize: 12,
//                 color: _AdminColors.textSecondary,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildInfoCard({
//     required String title,
//     required List<Widget> children,
//   }) {
//     return Card(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: const BorderSide(color: _AdminColors.border),
//       ),
//       elevation: 0,
//       color: _AdminColors.white,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: GoogleFonts.montserrat(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: _AdminColors.textPrimary,
//               ),
//             ),
//             const Divider(height: 24),
//             ...children,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6.0),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: _AdminColors.textSecondary),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.montserrat(
//                     fontSize: 10,
//                     color: _AdminColors.textSecondary,
//                   ),
//                 ),
//                 Text(
//                   value,
//                   style: GoogleFonts.montserrat(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPersonalInfoCard() {
//     return _buildInfoCard(
//       title: 'Thông tin cá nhân',
//       children: [
//         Center(
//           child: Column(
//             children: [
//               CircleAvatar(
//                 radius: 50,
//                 backgroundImage: NetworkImage(_user.avatarUrl ?? ''),
//               ),
//               const SizedBox(height: 12),
//               _buildStatusBadge(_user.status),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//         _buildInfoRow(Icons.person, 'Tên', _user.fullName),
//         _buildInfoRow(Icons.email, 'Email', _user.email),
//         _buildInfoRow(Icons.phone, 'SĐT', _user.phoneNumber ?? 'Chưa cập nhật'),
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 6.0),
//           child: Row(
//             children: [
//               const Icon(Icons.star, size: 18, color: _AdminColors.warning),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Vai trò',
//                       style: GoogleFonts.montserrat(
//                         fontSize: 10,
//                         color: _AdminColors.textSecondary,
//                       ),
//                     ),
//                     Text(
//                       'Khách hàng',
//                       style: GoogleFonts.montserrat(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//         _buildInfoRow(
//           Icons.calendar_today,
//           'Ngày tạo',
//           DateFormat('dd/MM/yyyy').format(_user.createdAt),
//         ),
//       ],
//     );
//   }

//   Widget _buildAddressCard() {
//     return _buildInfoCard(
//       title: 'Địa chỉ giao hàng',
//       children: [
//         if (_user.defaultAddress != null)
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 _user.defaultAddress!.fullName,
//                 style: GoogleFonts.montserrat(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 _user.defaultAddress!.phoneNumber,
//                 style: GoogleFonts.montserrat(
//                   fontSize: 11,
//                   color: _AdminColors.textSecondary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 '${_user.defaultAddress!.street}, ${_user.defaultAddress!.city}, ${_user.defaultAddress!.country}',
//                 style: GoogleFonts.montserrat(fontSize: 11),
//               ),
//             ],
//           )
//         else
//           Text(
//             'Chưa có địa chỉ giao hàng',
//             style: GoogleFonts.montserrat(
//               fontSize: 11,
//               color: _AdminColors.textSecondary,
//               fontStyle: FontStyle.italic,
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildAdminActionsCard() {
//     return _buildInfoCard(
//       title: 'Thao tác quản trị',
//       children: [
//         // Chỉnh sửa trạng thái
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Trạng thái tài khoản',
//                   style: GoogleFonts.montserrat(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 _buildStatusBadge(_tempStatus),
//               ],
//             ),
//             ElevatedButton(
//               onPressed: _showEditStatusDialog,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: _AdminColors.primary,
//                 foregroundColor: _AdminColors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//               ),
//               child: const Text('Chỉnh sửa'),
//             ),
//           ],
//         ),
//         const Divider(height: 24),

//         // Điểm tích lũy
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Điểm tích lũy',
//                   style: GoogleFonts.montserrat(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '${_tempLoyaltyPoints.toStringAsFixed(0)} điểm',
//                   style: GoogleFonts.montserrat(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: _AdminColors.warning,
//                   ),
//                 ),
//               ],
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 showDialog(
//                   context: context,
//                   builder: (context) {
//                     final controller = TextEditingController(
//                       text: _tempLoyaltyPoints.toStringAsFixed(0),
//                     );
//                     return AlertDialog(
//                       title: Text(
//                         'Chỉnh sửa điểm tích lũy',
//                         style: GoogleFonts.montserrat(),
//                       ),
//                       content: TextField(
//                         controller: controller,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: 'Điểm'),
//                       ),
//                       actions: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: const Text('Hủy'),
//                         ),
//                         ElevatedButton(
//                           onPressed: () {
//                             setState(() {
//                               _tempLoyaltyPoints =
//                                   double.tryParse(controller.text) ??
//                                   _tempLoyaltyPoints;
//                               _hasChanges = true;
//                             });
//                             Navigator.pop(context);
//                           },
//                           child: const Text('Lưu'),
//                         ),
//                       ],
//                     );
//                   },
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: _AdminColors.primary,
//                 foregroundColor: _AdminColors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//               ),
//               child: const Text('Chỉnh sửa'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),

//         // Nút áp dụng
//         SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: _hasChanges ? _applyChanges : null,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: _AdminColors.success,
//               foregroundColor: _AdminColors.white,
//               padding: const EdgeInsets.symmetric(vertical: 12),
//             ),
//             child: const Text('Áp dụng thay đổi'),
//           ),
//         ),
//       ],
//     );
//   }

//   void _showEditStatusDialog() {
//     showDialog(
//       context: context,
//       builder: (context) {
//         UserStatus selectedStatus = _tempStatus;
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return AlertDialog(
//               title: Text(
//                 'Chỉnh sửa trạng thái',
//                 style: GoogleFonts.montserrat(),
//               ),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   RadioListTile<UserStatus>(
//                     title: const Text('Hoạt động'),
//                     value: UserStatus.ACTIVE,
//                     groupValue: selectedStatus,
//                     onChanged: (value) {
//                       setState(() {
//                         selectedStatus = value!;
//                       });
//                     },
//                   ),
//                   RadioListTile<UserStatus>(
//                     title: const Text('Không hoạt động'),
//                     value: UserStatus.INACTIVE,
//                     groupValue: selectedStatus,
//                     onChanged: (value) {
//                       setState(() {
//                         selectedStatus = value!;
//                       });
//                     },
//                   ),
//                   RadioListTile<UserStatus>(
//                     title: const Text('Bị cấm'),
//                     value: UserStatus.BANNED,
//                     groupValue: selectedStatus,
//                     onChanged: (value) {
//                       setState(() {
//                         selectedStatus = value!;
//                       });
//                     },
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text('Hủy'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     this.setState(() {
//                       _tempStatus = selectedStatus;
//                       _hasChanges = true;
//                     });
//                     Navigator.pop(context);
//                   },
//                   child: const Text('Lưu'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   void _applyChanges() {
//     setState(() {
//       _user.status = _tempStatus;
//       _user.loyaltyPoints = _tempLoyaltyPoints;
//       _hasChanges = false;
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'Đã cập nhật thông tin khách hàng thành công',
//           style: GoogleFonts.montserrat(),
//         ),
//         backgroundColor: _AdminColors.success,
//       ),
//     );
//   }

//   Widget _buildLoyaltyPointsCard() {
//     return _buildInfoCard(
//       title: 'Điểm tích lũy',
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text('Điểm hiện tại:', style: GoogleFonts.montserrat(fontSize: 12)),
//             Text(
//               '${_user.loyaltyPoints.toStringAsFixed(0)} điểm',
//               style: GoogleFonts.montserrat(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: _AdminColors.warning,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   // =========================================================================
//   // ==                PHẦN CODE ĐƯỢC CẬP NHẬT RESPONSIVE                   ==
//   // =========================================================================

//   Widget _buildPurchaseHistoryCard() {
//     final totalPages = (_orders.length / _itemsPerPage).ceil();
//     final startIndex = (_currentPage - 1) * _itemsPerPage;
//     final endIndex = (startIndex + _itemsPerPage).clamp(0, _orders.length);
//     final paginatedOrders = _orders.sublist(startIndex, endIndex);

//     return _buildInfoCard(
//       title: 'Lịch sử mua hàng (${_orders.length} đơn)',
//       children: [
//         LayoutBuilder(
//           builder: (context, constraints) {
//             // Ngưỡng để xác định là màn hình mobile
//             const mobileBreakpoint = 600;

//             if (constraints.maxWidth < mobileBreakpoint) {
//               // ----- GIAO DIỆN MOBILE: DẠNG CARD -----
//               if (paginatedOrders.isEmpty) {
//                 return const Center(child: Text('Không có đơn hàng nào.'));
//               }
//               return Column(
//                 children: paginatedOrders
//                     .map((order) => _buildOrderCardForMobile(order))
//                     .toList(),
//               );
//             } else {
//               // ----- GIAO DIỆN DESKTOP: DẠNG DATATABLE CUỘN NGANG (Y NHƯ CŨ) -----
//               return SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(minWidth: constraints.maxWidth),
//                   child: DataTable(
//                     columnSpacing: 16,
//                     horizontalMargin: 0,
//                     dataRowHeight: 56,
//                     headingRowHeight: 48,
//                     columns: [
//                       DataColumn(
//                         label: Text(
//                           'Mã đơn',
//                           style: GoogleFonts.montserrat(
//                             fontSize: 11,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Text(
//                           'Sản phẩm',
//                           style: GoogleFonts.montserrat(
//                             fontSize: 11,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Text(
//                           'Trạng thái',
//                           style: GoogleFonts.montserrat(
//                             fontSize: 11,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Text(
//                           'Tổng tiền',
//                           style: GoogleFonts.montserrat(
//                             fontSize: 11,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Text(
//                           'Ngày đặt',
//                           style: GoogleFonts.montserrat(
//                             fontSize: 11,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       DataColumn(
//                         label: Text(
//                           'Hành động',
//                           style: GoogleFonts.montserrat(
//                             fontSize: 11,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                     rows: paginatedOrders.map((order) {
//                       return DataRow(
//                         cells: [
//                           DataCell(
//                             Text(
//                               order.id,
//                               style: GoogleFonts.montserrat(fontSize: 10),
//                             ),
//                           ),
//                           DataCell(
//                             Text(
//                               order.summary,
//                               style: GoogleFonts.montserrat(fontSize: 10),
//                             ),
//                           ),
//                           DataCell(_buildOrderStatusBadge(order.status)),
//                           DataCell(
//                             Text(
//                               NumberFormat.currency(
//                                 locale: 'vi_VN',
//                                 symbol: '₫',
//                               ).format(order.total),
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                           DataCell(
//                             Text(
//                               DateFormat('dd/MM/yyyy').format(order.orderDate),
//                               style: GoogleFonts.montserrat(fontSize: 10),
//                             ),
//                           ),
//                           DataCell(
//                             _buildViewOrderButton(order), // Sử dụng helper
//                           ),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               );
//             }
//           },
//         ),
//         // PHẦN PHÂN TRANG: Được đặt bên ngoài LayoutBuilder để hiển thị cho cả hai giao diện
//         if (totalPages > 1) ...[
//           const SizedBox(height: 16),
//           _buildPagination(totalPages),
//         ],
//       ],
//     );
//   }

//   // WIDGET MỚI: Dành riêng cho giao diện mobile
//   Widget _buildOrderCardForMobile(Order order) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(color: _AdminColors.border.withOpacity(0.5)),
//       ),
//       elevation: 0,
//       color: _AdminColors.white,
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Text(
//                     order.id,
//                     style: GoogleFonts.montserrat(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                       color: _AdminColors.primary,
//                     ),
//                   ),
//                 ),
//                 _buildOrderStatusBadge(order.status),
//               ],
//             ),
//             const Divider(height: 16),
//             _buildMobileInfoRow('Sản phẩm:', order.summary),
//             _buildMobileInfoRow(
//               'Ngày đặt:',
//               DateFormat('dd/MM/yyyy').format(order.orderDate),
//             ),
//             _buildMobileInfoRow(
//               'Tổng tiền:',
//               NumberFormat.currency(
//                 locale: 'vi_VN',
//                 symbol: '₫',
//               ).format(order.total),
//             ),
//             const SizedBox(height: 8),
//             Align(
//               alignment: Alignment.centerRight,
//               child: _buildViewOrderButton(order),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // HELPER WIDGET: Dùng trong Card Mobile
//   Widget _buildMobileInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 80, // Cố định chiều rộng của label
//             child: Text(
//               label,
//               style: GoogleFonts.montserrat(
//                 fontSize: 12,
//                 color: _AdminColors.textSecondary,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: GoogleFonts.montserrat(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // HELPER WIDGET: Tái sử dụng nút xem chi tiết
//   Widget _buildViewOrderButton(Order order) {
//     return IconButton(
//       icon: const Icon(
//         Icons.visibility_outlined,
//         size: 18,
//         color: _AdminColors.primary,
//       ),
//       onPressed: () {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Xem chi tiết đơn hàng ${order.id}',
//               style: GoogleFonts.montserrat(),
//             ),
//           ),
//         );
//       },
//       tooltip: 'Xem chi tiết đơn hàng',
//     );
//   }

//   // =========================================================================
//   // ==             CÁC WIDGET GỐC CÒN LẠI - GIỮ NGUYÊN HOÀN TOÀN           ==
//   // =========================================================================

//   Widget _buildStatusBadge(UserStatus status) {
//     Color color;
//     String text = enumToString(status);
//     switch (status) {
//       case UserStatus.ACTIVE:
//         color = _AdminColors.success;
//         break;
//       case UserStatus.INACTIVE:
//         color = _AdminColors.warning;
//         break;
//       case UserStatus.BANNED:
//         color = _AdminColors.error;
//         break;
//       case UserStatus.PENDING_ACTIVATION:
//         color = _AdminColors.info;
//         break;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(
//         text,
//         style: GoogleFonts.montserrat(
//           fontSize: 10,
//           fontWeight: FontWeight.w600,
//           color: color,
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderStatusBadge(OrderStatus status) {
//     Color color;
//     String text = orderStatusToString(status);
//     switch (status) {
//       case OrderStatus.DELIVERED:
//         color = _AdminColors.success;
//         break;
//       case OrderStatus.CANCELED:
//         color = _AdminColors.error;
//         break;
//       case OrderStatus.SHIPPED:
//       case OrderStatus.PROCESSING:
//         color = _AdminColors.warning;
//         break;
//       default:
//         color = _AdminColors.textSecondary;
//         break;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(
//         text,
//         style: GoogleFonts.montserrat(
//           fontSize: 10,
//           fontWeight: FontWeight.w600,
//           color: color,
//         ),
//       ),
//     );
//   }

//   Widget _buildPagination(int totalPages) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.end,
//       children: [
//         IconButton(
//           icon: const Icon(Icons.chevron_left),
//           onPressed: _currentPage > 1
//               ? () {
//                   setState(() {
//                     _currentPage--;
//                   });
//                 }
//               : null,
//         ),
//         Text(
//           'Trang $_currentPage / $totalPages',
//           style: GoogleFonts.montserrat(fontSize: 12),
//         ),
//         IconButton(
//           icon: const Icon(Icons.chevron_right),
//           onPressed: _currentPage < totalPages
//               ? () {
//                   setState(() {
//                     _currentPage++;
//                   });
//                 }
//               : null,
//         ),
//       ],
//     );
//   }
// }
