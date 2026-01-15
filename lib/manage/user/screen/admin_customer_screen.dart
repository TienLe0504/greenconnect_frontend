// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:go_router/go_router.dart';

// import 'package:green_connect/manage/layout/admin_layout.dart';
// import 'package:green_connect/manage/user/model/userTestModel.dart';

// // Bảng màu
// class _AdminColors {
//   static const Color primary = Color(0xFF2196F3);
//   static const Color background = Color(0xFFFAFAFA);
//   static const Color white = Colors.white;
//   static const Color border = Color(0xFFE0E0E0);

//   static const Color textPrimary = Color(0xFF000000);
//   static const Color textSecondary = Color(0xFF666666);
//   static const Color textHint = Color(0xFF999999);

//   static const Color success = Color(0xFF4CAF50);
//   static const Color error = Color(0xFFF44336);
//   static const Color warning = Color(0xFFFF9800);
//   static const Color info = Color(0xFF2196F3);
// }

// class AdminCustomerScreen extends StatefulWidget {
//   const AdminCustomerScreen({Key? key}) : super(key: key);

//   @override
//   State<AdminCustomerScreen> createState() => _AdminCustomerScreenState();
// }

// class _AdminCustomerScreenState extends State<AdminCustomerScreen> {
//   late List<User> _allCustomers;
//   late List<User> _filteredCustomers;

//   final TextEditingController _searchController = TextEditingController();
//   int _currentPage = 1;
//   final int _itemsPerPage = 20;

//   // Trạng thái cho bộ lọc (đã áp dụng)
//   UserStatus? _selectedStatus;
//   DateTimeRange? _selectedDateRange;

//   // Trạng thái tạm cho bộ lọc (chưa áp dụng)
//   UserStatus? _tempSelectedStatus;
//   DateTimeRange? _tempSelectedDateRange;

//   // Trạng thái sắp xếp
//   int _sortColumnIndex = 5; // Cột Ngày tạo
//   bool _sortAscending = false; // Mới nhất lên trước

//   @override
//   void initState() {
//     super.initState();
//     // Chỉ lấy khách hàng (có role CUSTOMER)
//     _allCustomers = testUsers.where((user) {
//       return user.roles.any((role) => role.role == UserRoleType.CUSTOMER);
//     }).toList();
//     _filteredCustomers = _allCustomers;
//     _applySort();
//     _searchController.addListener(_applyFilters);

//     _tempSelectedStatus = _selectedStatus;
//     _tempSelectedDateRange = _selectedDateRange;
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _applyFilters() {
//     setState(() {
//       _filteredCustomers = _allCustomers.where((user) {
//         final searchQuery = _searchController.text.toLowerCase();
//         final matchesSearch =
//             searchQuery.isEmpty ||
//             user.fullName.toLowerCase().contains(searchQuery) ||
//             user.email.toLowerCase().contains(searchQuery) ||
//             (user.phoneNumber?.contains(searchQuery) ?? false);

//         final matchesStatus =
//             _selectedStatus == null || user.status == _selectedStatus;

//         final matchesDate =
//             _selectedDateRange == null ||
//             (user.createdAt.isAfter(_selectedDateRange!.start) &&
//                 user.createdAt.isBefore(
//                   _selectedDateRange!.end.add(const Duration(days: 1)),
//                 ));

//         return matchesSearch && matchesStatus && matchesDate;
//       }).toList();
//       _applySort();
//       _currentPage = 1;
//     });
//   }

//   void _applySort() {
//     _filteredCustomers.sort((a, b) {
//       final compare = a.createdAt.compareTo(b.createdAt);
//       return _sortAscending ? compare : -compare;
//     });
//   }

//   Future<void> _showDateRangePicker(BuildContext context) async {
//     DateTime? tempStartDate = _tempSelectedDateRange?.start;
//     DateTime? tempEndDate = _tempSelectedDateRange?.end;

//     await showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return Dialog(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               backgroundColor: _AdminColors.white,
//               child: Container(
//                 width: MediaQuery.of(context).size.width > 768
//                     ? 500
//                     : MediaQuery.of(context).size.width * 0.9,
//                 constraints: const BoxConstraints(maxHeight: 500),
//                 padding: const EdgeInsets.all(24),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Chọn khoảng thời gian',
//                       style: GoogleFonts.montserrat(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: _AdminColors.textPrimary,
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Từ ngày',
//                                 style: GoogleFonts.montserrat(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               InkWell(
//                                 onTap: () async {
//                                   final picked = await showDatePicker(
//                                     context: context,
//                                     initialDate:
//                                         tempStartDate ?? DateTime.now(),
//                                     firstDate: DateTime(2020),
//                                     lastDate: DateTime.now(),
//                                   );
//                                   if (picked != null) {
//                                     setDialogState(() {
//                                       tempStartDate = picked;
//                                     });
//                                   }
//                                 },
//                                 child: Container(
//                                   padding: const EdgeInsets.all(12),
//                                   decoration: BoxDecoration(
//                                     border: Border.all(
//                                       color: _AdminColors.border,
//                                     ),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       const Icon(
//                                         Icons.calendar_today,
//                                         size: 16,
//                                       ),
//                                       const SizedBox(width: 8),
//                                       Text(
//                                         tempStartDate != null
//                                             ? DateFormat(
//                                                 'dd/MM/yyyy',
//                                               ).format(tempStartDate!)
//                                             : 'Chọn ngày',
//                                         style: GoogleFonts.montserrat(
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Đến ngày',
//                                 style: GoogleFonts.montserrat(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               InkWell(
//                                 onTap: () async {
//                                   final picked = await showDatePicker(
//                                     context: context,
//                                     initialDate: tempEndDate ?? DateTime.now(),
//                                     firstDate: tempStartDate ?? DateTime(2020),
//                                     lastDate: DateTime.now(),
//                                   );
//                                   if (picked != null) {
//                                     setDialogState(() {
//                                       tempEndDate = picked;
//                                     });
//                                   }
//                                 },
//                                 child: Container(
//                                   padding: const EdgeInsets.all(12),
//                                   decoration: BoxDecoration(
//                                     border: Border.all(
//                                       color: _AdminColors.border,
//                                     ),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       const Icon(
//                                         Icons.calendar_today,
//                                         size: 16,
//                                       ),
//                                       const SizedBox(width: 8),
//                                       Text(
//                                         tempEndDate != null
//                                             ? DateFormat(
//                                                 'dd/MM/yyyy',
//                                               ).format(tempEndDate!)
//                                             : 'Chọn ngày',
//                                         style: GoogleFonts.montserrat(
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 24),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         TextButton(
//                           onPressed: () {
//                             setDialogState(() {
//                               tempStartDate = null;
//                               tempEndDate = null;
//                             });
//                           },
//                           child: Text(
//                             'Xóa',
//                             style: GoogleFonts.montserrat(
//                               color: _AdminColors.error,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: Text(
//                             'Hủy',
//                             style: GoogleFonts.montserrat(
//                               color: _AdminColors.textPrimary,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: () {
//                             if (tempStartDate != null && tempEndDate != null) {
//                               setState(() {
//                                 _tempSelectedDateRange = DateTimeRange(
//                                   start: tempStartDate!,
//                                   end: tempEndDate!,
//                                 );
//                               });
//                               Navigator.pop(context);
//                             }
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: _AdminColors.primary,
//                             foregroundColor: _AdminColors.white,
//                           ),
//                           child: const Text('Áp dụng'),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   void _onSort(int columnIndex, bool ascending) {
//     if (columnIndex == 5) {
//       setState(() {
//         _sortColumnIndex = columnIndex;
//         _sortAscending = ascending;
//         _applySort();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final totalPages = (_filteredCustomers.length / _itemsPerPage).ceil();
//     final startIndex = (_currentPage - 1) * _itemsPerPage;
//     final endIndex = (startIndex + _itemsPerPage).clamp(
//       0,
//       _filteredCustomers.length,
//     );
//     final paginatedCustomers = _filteredCustomers.sublist(startIndex, endIndex);

//     return AdminLayout(
//       pageTitle: 'Quản lý Khách hàng',
//       currentRoute: '/manage/customers',
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildHeader(),
//             const SizedBox(height: 24),
//             _buildSearchAndFilters(),
//             const SizedBox(height: 20),
//             _buildResponsiveBody(paginatedCustomers),
//             const SizedBox(height: 20),
//             if (totalPages > 1) _buildPagination(totalPages),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Danh sách khách hàng',
//               style: GoogleFonts.montserrat(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 color: _AdminColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               'Tổng: ${_filteredCustomers.length} khách hàng',
//               style: GoogleFonts.montserrat(
//                 fontSize: 12,
//                 color: _AdminColors.textSecondary,
//               ),
//             ),
//           ],
//         ),
//         // Không có nút "Thêm mới" cho khách hàng
//       ],
//     );
//   }

//   Widget _buildSearchAndFilters() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: _AdminColors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _AdminColors.border),
//       ),
//       child: Column(
//         children: [
//           TextField(
//             controller: _searchController,
//             decoration: InputDecoration(
//               hintText: 'Tìm kiếm theo Tên, Email, SĐT...',
//               hintStyle: GoogleFonts.montserrat(
//                 color: _AdminColors.textHint,
//                 fontSize: 12,
//               ),
//               prefixIcon: const Icon(
//                 Icons.search,
//                 color: _AdminColors.textSecondary,
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: _AdminColors.border),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: _AdminColors.border),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: _AdminColors.primary),
//               ),
//             ),
//             style: GoogleFonts.montserrat(fontSize: 12),
//           ),
//           const SizedBox(height: 16),
//           LayoutBuilder(
//             builder: (context, constraints) {
//               final isSmallScreen = constraints.maxWidth < 768;

//               if (isSmallScreen) {
//                 // Màn hình nhỏ: chia thành 2 hàng
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Hàng 1: Dropdown filters
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         children: [
//                           // Lọc theo trạng thái (BỎ PENDING_ACTIVATION)
//                           _buildDropdownFilter<UserStatus>(
//                             hintText: 'Trạng thái',
//                             value: _tempSelectedStatus,
//                             items: [
//                               UserStatus.ACTIVE,
//                               UserStatus.INACTIVE,
//                               UserStatus.BANNED,
//                             ],
//                             onChanged: (value) {
//                               setState(() {
//                                 _tempSelectedStatus = value;
//                               });
//                             },
//                           ),
//                           const SizedBox(width: 8),
//                           // Lọc theo ngày
//                           OutlinedButton.icon(
//                             icon: const Icon(Icons.date_range, size: 16),
//                             label: Text(
//                               _tempSelectedDateRange != null
//                                   ? '${DateFormat('dd/MM').format(_tempSelectedDateRange!.start)} - ${DateFormat('dd/MM').format(_tempSelectedDateRange!.end)}'
//                                   : 'Ngày tạo',
//                               style: GoogleFonts.montserrat(fontSize: 11),
//                             ),
//                             onPressed: () => _showDateRangePicker(context),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     // Hàng 2: Action buttons (căn trái)
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.start,
//                       children: [
//                         TextButton(
//                           onPressed: () {
//                             setState(() {
//                               _selectedStatus = null;
//                               _selectedDateRange = null;
//                               _tempSelectedStatus = null;
//                               _tempSelectedDateRange = null;
//                               _applyFilters();
//                             });
//                           },
//                           child: Text(
//                             'Xóa bộ lọc',
//                             style: GoogleFonts.montserrat(
//                               fontSize: 11,
//                               color: _AdminColors.error,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: () {
//                             setState(() {
//                               _selectedStatus = _tempSelectedStatus;
//                               _selectedDateRange = _tempSelectedDateRange;
//                               _applyFilters();
//                             });
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: _AdminColors.primary,
//                             foregroundColor: _AdminColors.white,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 10,
//                             ),
//                           ),
//                           child: Text(
//                             'Áp dụng',
//                             style: GoogleFonts.montserrat(fontSize: 11),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 );
//               } else {
//                 // Màn hình lớn: giữ nguyên 1 hàng
//                 return Row(
//                   children: [
//                     Expanded(
//                       child: SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: Row(
//                           children: [
//                             // Lọc theo trạng thái (BỎ PENDING_ACTIVATION)
//                             _buildDropdownFilter<UserStatus>(
//                               hintText: 'Trạng thái',
//                               value: _tempSelectedStatus,
//                               items: [
//                                 UserStatus.ACTIVE,
//                                 UserStatus.INACTIVE,
//                                 UserStatus.BANNED,
//                               ],
//                               onChanged: (value) {
//                                 setState(() {
//                                   _tempSelectedStatus = value;
//                                 });
//                               },
//                             ),
//                             const SizedBox(width: 8),
//                             // Lọc theo ngày
//                             OutlinedButton.icon(
//                               icon: const Icon(Icons.date_range, size: 16),
//                               label: Text(
//                                 _tempSelectedDateRange != null
//                                     ? '${DateFormat('dd/MM').format(_tempSelectedDateRange!.start)} - ${DateFormat('dd/MM').format(_tempSelectedDateRange!.end)}'
//                                     : 'Ngày tạo',
//                                 style: GoogleFonts.montserrat(fontSize: 11),
//                               ),
//                               onPressed: () => _showDateRangePicker(context),
//                             ),
//                             const SizedBox(width: 8),
//                             TextButton(
//                               onPressed: () {
//                                 setState(() {
//                                   _selectedStatus = null;
//                                   _selectedDateRange = null;
//                                   _tempSelectedStatus = null;
//                                   _tempSelectedDateRange = null;
//                                   _applyFilters();
//                                 });
//                               },
//                               child: Text(
//                                 'Xóa bộ lọc',
//                                 style: GoogleFonts.montserrat(
//                                   fontSize: 11,
//                                   color: _AdminColors.error,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             ElevatedButton(
//                               onPressed: () {
//                                 setState(() {
//                                   _selectedStatus = _tempSelectedStatus;
//                                   _selectedDateRange = _tempSelectedDateRange;
//                                   _applyFilters();
//                                 });
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: _AdminColors.primary,
//                                 foregroundColor: _AdminColors.white,
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 16,
//                                   vertical: 10,
//                                 ),
//                               ),
//                               child: Text(
//                                 'Áp dụng',
//                                 style: GoogleFonts.montserrat(fontSize: 11),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDropdownFilter<T>({
//     required String hintText,
//     required T? value,
//     required List<T> items,
//     required ValueChanged<T?> onChanged,
//   }) {
//     return SizedBox(
//       width: 180,
//       child: InputDecorator(
//         decoration: InputDecoration(
//           labelText: hintText,
//           labelStyle: GoogleFonts.montserrat(fontSize: 12),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 8,
//           ),
//           floatingLabelBehavior: FloatingLabelBehavior.always,
//         ),
//         child: DropdownButtonHideUnderline(
//           child: DropdownButton<T>(
//             value: value,
//             hint: Text('Tất cả', style: GoogleFonts.montserrat(fontSize: 11)),
//             style: GoogleFonts.montserrat(
//               fontSize: 11,
//               color: _AdminColors.textPrimary,
//             ),
//             isDense: true,
//             isExpanded: true,
//             dropdownColor: _AdminColors.white,
//             items: [
//               DropdownMenuItem<T>(
//                 child: Text(
//                   'Tất cả',
//                   style: GoogleFonts.montserrat(fontSize: 11),
//                 ),
//               ),
//               ...items.map(
//                 (item) => DropdownMenuItem<T>(
//                   value: item,
//                   child: Text(
//                     enumToString(item as Object),
//                     style: GoogleFonts.montserrat(fontSize: 11),
//                   ),
//                 ),
//               ),
//             ],
//             onChanged: onChanged,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildResponsiveBody(List<User> users) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         if (constraints.maxWidth < 900) {
//           return _buildUserListView(users);
//         } else {
//           return _buildUserTable(users);
//         }
//       },
//     );
//   }

//   Widget _buildUserTable(List<User> users) {
//     final List<Map<String, dynamic>> columns = [
//       {'label': 'Khách hàng', 'flex': 3, 'align': 'left'},
//       {'label': 'Liên hệ', 'flex': 3, 'align': 'left'},
//       {'label': 'Trạng thái', 'flex': 2, 'align': 'center'},
//       {'label': 'Tổng chi tiêu', 'flex': 2, 'align': 'left'},
//       {'label': 'Ngày tạo', 'flex': 2, 'sortable': true, 'align': 'left'},
//       {'label': 'Hành động', 'flex': 1, 'align': 'left'},
//     ];

//     return Container(
//       decoration: BoxDecoration(
//         color: _AdminColors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _AdminColors.border),
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: const BoxDecoration(
//               color: _AdminColors.background,
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//               border: Border(bottom: BorderSide(color: _AdminColors.border)),
//             ),
//             child: Row(
//               children: columns.asMap().entries.map((entry) {
//                 int idx = entry.key;
//                 Map<String, dynamic> col = entry.value;
//                 return Expanded(
//                   flex: col['flex'],
//                   child: col['sortable'] == true
//                       ? InkWell(
//                           onTap: () => _onSort(idx, !_sortAscending),
//                           child: Row(
//                             mainAxisAlignment: col['align'] == 'center'
//                                 ? MainAxisAlignment.center
//                                 : MainAxisAlignment.start,
//                             children: [
//                               _buildHeaderCell(col['label']),
//                               Icon(
//                                 _sortAscending
//                                     ? Icons.arrow_upward
//                                     : Icons.arrow_downward,
//                                 size: 14,
//                                 color: _AdminColors.textSecondary,
//                               ),
//                             ],
//                           ),
//                         )
//                       : Align(
//                           alignment: col['align'] == 'center'
//                               ? Alignment.center
//                               : Alignment.centerLeft,
//                           child: _buildHeaderCell(col['label']),
//                         ),
//                 );
//               }).toList(),
//             ),
//           ),
//           if (users.isEmpty)
//             Padding(
//               padding: const EdgeInsets.all(24.0),
//               child: Text(
//                 'Không có dữ liệu phù hợp.',
//                 style: GoogleFonts.montserrat(
//                   color: _AdminColors.textSecondary,
//                 ),
//               ),
//             )
//           else
//             ...users.map((user) => _buildUserTableRow(user)),
//         ],
//       ),
//     );
//   }

//   Widget _buildUserTableRow(User user) {
//     return Container(
//       decoration: const BoxDecoration(
//         border: Border(bottom: BorderSide(color: _AdminColors.border)),
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 3,
//             child: Row(
//               children: [
//                 CircleAvatar(
//                   backgroundImage: NetworkImage(user.avatarUrl ?? ''),
//                   radius: 20,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         user.fullName,
//                         style: GoogleFonts.montserrat(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       Text(
//                         '#${user.userCode}',
//                         style: GoogleFonts.montserrat(
//                           fontSize: 10,
//                           color: _AdminColors.textSecondary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(user.email, style: GoogleFonts.montserrat(fontSize: 12)),
//                 Text(
//                   user.phoneNumber ?? 'Chưa cập nhật',
//                   style: GoogleFonts.montserrat(
//                     fontSize: 10,
//                     color: _AdminColors.textSecondary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             flex: 2,
//             child: Center(child: _buildStatusBadge(user.status)),
//           ),
//           Expanded(
//             flex: 2,
//             child: Text(
//               NumberFormat.currency(
//                 locale: 'vi_VN',
//                 symbol: '₫',
//               ).format(user.totalSpent),
//               style: GoogleFonts.montserrat(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 2,
//             child: Text(
//               DateFormat('dd/MM/yyyy').format(user.createdAt),
//               style: GoogleFonts.montserrat(fontSize: 12),
//             ),
//           ),
//           Expanded(
//             flex: 1,
//             child: Center(
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.visibility_outlined, size: 18),
//                     onPressed: () {
//                       context.go('/manage/customers/${user.id}');
//                     },
//                     tooltip: 'Xem chi tiết',
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildUserListView(List<User> users) {
//     if (users.isEmpty) {
//       return Center(
//         child: Text(
//           'Không có dữ liệu phù hợp.',
//           style: GoogleFonts.montserrat(color: _AdminColors.textSecondary),
//         ),
//       );
//     }
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: users.length,
//       itemBuilder: (context, index) {
//         final user = users[index];
//         return Card(
//           margin: const EdgeInsets.only(bottom: 12.0),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//             side: const BorderSide(color: _AdminColors.border),
//           ),
//           elevation: 1,
//           shadowColor: Colors.black.withOpacity(0.05),
//           child: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     CircleAvatar(
//                       backgroundImage: NetworkImage(user.avatarUrl ?? ''),
//                       radius: 24,
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             user.fullName,
//                             style: GoogleFonts.montserrat(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           Text(
//                             '#${user.userCode}',
//                             style: GoogleFonts.montserrat(
//                               fontSize: 10,
//                               color: _AdminColors.textSecondary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     _buildStatusBadge(user.status),
//                   ],
//                 ),
//                 const Divider(height: 16),
//                 _buildInfoRow(Icons.email_outlined, user.email),
//                 _buildInfoRow(
//                   Icons.phone_outlined,
//                   user.phoneNumber ?? 'Chưa cập nhật',
//                 ),
//                 _buildInfoRow(
//                   Icons.monetization_on_outlined,
//                   NumberFormat.currency(
//                     locale: 'vi_VN',
//                     symbol: '₫',
//                   ).format(user.totalSpent),
//                 ),
//                 _buildInfoRow(
//                   Icons.calendar_today_outlined,
//                   'Tạo: ${DateFormat('dd/MM/yyyy').format(user.createdAt)}',
//                 ),
//                 const SizedBox(height: 8),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: ElevatedButton.icon(
//                     onPressed: () {
//                       context.go('/manage/customers/${user.id}');
//                     },
//                     icon: const Icon(Icons.visibility_outlined, size: 16),
//                     label: const Text('Xem chi tiết'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: _AdminColors.primary,
//                       foregroundColor: _AdminColors.white,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 8,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 16, color: _AdminColors.textSecondary),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               text,
//               style: GoogleFonts.montserrat(fontSize: 12),
//               maxLines: 3,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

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
//         textAlign: TextAlign.center,
//       ),
//     );
//   }

//   Widget _buildHeaderCell(String text) {
//     return Text(
//       text,
//       style: GoogleFonts.montserrat(
//         fontSize: 11,
//         fontWeight: FontWeight.w700,
//         color: _AdminColors.textSecondary,
//       ),
//     );
//   }

//   Widget _buildPagination(int totalPages) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             'Trang $_currentPage / $totalPages',
//             style: GoogleFonts.montserrat(
//               fontSize: 11,
//               color: _AdminColors.textSecondary,
//             ),
//           ),
//           MouseRegion(
//             cursor: SystemMouseCursors.click,
//             child: Row(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.chevron_left),
//                   onPressed: _currentPage > 1
//                       ? () {
//                           setState(() {
//                             _currentPage--;
//                           });
//                         }
//                       : null,
//                 ),
//                 ...List.generate(totalPages > 5 ? 5 : totalPages, (index) {
//                   int pageNumber;
//                   if (totalPages <= 5) {
//                     pageNumber = index + 1;
//                   } else {
//                     if (_currentPage <= 3) {
//                       pageNumber = index + 1;
//                     } else if (_currentPage >= totalPages - 2) {
//                       pageNumber = totalPages - 4 + index;
//                     } else {
//                       pageNumber = _currentPage - 2 + index;
//                     }
//                   }
//                   return InkWell(
//                     onTap: () {
//                       setState(() {
//                         _currentPage = pageNumber;
//                       });
//                     },
//                     child: Container(
//                       margin: const EdgeInsets.symmetric(horizontal: 4),
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: _currentPage == pageNumber
//                             ? _AdminColors.primary
//                             : Colors.transparent,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: Text(
//                         pageNumber.toString(),
//                         style: GoogleFonts.montserrat(
//                           fontSize: 12,
//                           color: _currentPage == pageNumber
//                               ? _AdminColors.white
//                               : _AdminColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                   );
//                 }),
//                 IconButton(
//                   icon: const Icon(Icons.chevron_right),
//                   onPressed: _currentPage < totalPages
//                       ? () {
//                           setState(() {
//                             _currentPage++;
//                           });
//                         }
//                       : null,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
