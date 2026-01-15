import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/user/model/userTestModel.dart';

// LẤY BẢNG MÀU TỪ FILE THAM KHẢO
class _AdminColors {
  static const Color primary = Color(0xFF2196F3); // Xanh nước biển
  static const Color background = Color(0xFFFAFAFA);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFE0E0E0);

  static const Color textPrimary = Color(0xFF000000); // Đen đậm
  static const Color textSecondary = Color(0xFF666666);
  static const Color textHint = Color(0xFF999999);

  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
}

class AdminUserScreen extends StatefulWidget {
  const AdminUserScreen({Key? key}) : super(key: key);

  @override
  State<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  late List<User> _allUsers;
  late List<User> _filteredUsers;

  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  final int _itemsPerPage = 20;

  // Trạng thái cho bộ lọc (đã áp dụng)
  UserStatus? _selectedStatus;
  List<UserRoleType> _selectedRoles = []; // Đổi thành List để chọn nhiều
  DateTimeRange? _selectedDateRange;

  // Trạng thái tạm cho bộ lọc (chưa áp dụng)
  UserStatus? _tempSelectedStatus;
  List<UserRoleType> _tempSelectedRoles = [];
  DateTimeRange? _tempSelectedDateRange;

  // Trạng thái sắp xếp
  int _sortColumnIndex = 5; // Cột Ngày tạo
  bool _sortAscending = false; // Mới nhất lên trước

  @override
  void initState() {
    super.initState();
    _allUsers = List.of(testUsers);
    _filteredUsers = _allUsers;
    _applySort(); // Sắp xếp ban đầu
    _searchController.addListener(_applyFilters);

    // Khởi tạo giá trị tạm bằng giá trị thực
    _tempSelectedStatus = _selectedStatus;
    _tempSelectedRoles = List.from(_selectedRoles);
    _tempSelectedDateRange = _selectedDateRange;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      _filteredUsers = _allUsers.where((user) {
        final searchQuery = _searchController.text.toLowerCase();
        final matchesSearch =
            searchQuery.isEmpty ||
            user.fullName.toLowerCase().contains(searchQuery) ||
            user.email.toLowerCase().contains(searchQuery) ||
            (user.phoneNumber?.contains(searchQuery) ?? false);

        final matchesStatus =
            _selectedStatus == null || user.status == _selectedStatus;
        final matchesRole =
            _selectedRoles.isEmpty ||
            user.roles.any((role) => _selectedRoles.contains(role.role));

        final matchesDate =
            _selectedDateRange == null ||
            (user.createdAt.isAfter(_selectedDateRange!.start) &&
                user.createdAt.isBefore(
                  _selectedDateRange!.end.add(const Duration(days: 1)),
                ));

        return matchesSearch && matchesStatus && matchesRole && matchesDate;
      }).toList();
      _applySort();
      _currentPage = 1;
    });
  }

  void _applySort() {
    _filteredUsers.sort((a, b) {
      final compare = a.createdAt.compareTo(b.createdAt);
      return _sortAscending ? compare : -compare;
    });
  }

  // Dialog lọc vai trò với checkbox
  Future<void> _showRoleFilterDialog(BuildContext context) async {
    List<UserRoleType> tempSelectedRoles = List.from(_tempSelectedRoles);

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: _AdminColors.white,
              child: Container(
                width: MediaQuery.of(context).size.width > 768
                    ? 400
                    : MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxHeight: 500),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Chọn vai trò',
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _AdminColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                          color: _AdminColors.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: UserRoleType.values.map((role) {
                            final isSelected = tempSelectedRoles.contains(role);
                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (bool? value) {
                                setDialogState(() {
                                  if (value == true) {
                                    tempSelectedRoles.add(role);
                                  } else {
                                    tempSelectedRoles.remove(role);
                                  }
                                });
                              },
                              title: Text(
                                enumToString(role),
                                style: GoogleFonts.montserrat(fontSize: 13),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              dense: true,
                              activeColor: _AdminColors.primary,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _tempSelectedRoles.clear();
                            });
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            'Xóa bộ lọc',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: _AdminColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _tempSelectedRoles = tempSelectedRoles;
                            });
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _AdminColors.primary,
                            foregroundColor: _AdminColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            'Áp dụng',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onSort(int columnIndex, bool ascending) {
    if (columnIndex == 5) {
      setState(() {
        _sortColumnIndex = columnIndex;
        _sortAscending = ascending;
        _applySort();
      });
    }
  }

  void _resendInvitation(User user) {
    // Logic gửi lại lời mời (hiện tại chỉ giả lập)
    print('Resending invitation to: ${user.email}');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã gửi lại lời mời đến ${user.email}',
          style: GoogleFonts.montserrat(),
        ),
        backgroundColor: _AdminColors.success,
      ),
    );
  }

  // **LẤY DIALOG LỌC NGÀY TỪ FILE THAM KHẢO**
  Future<void> _showDateRangePicker(BuildContext context) async {
    DateTime? tempStartDate = _tempSelectedDateRange?.start;
    DateTime? tempEndDate = _tempSelectedDateRange?.end;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: _AdminColors.white,
              child: Container(
                width: MediaQuery.of(context).size.width > 768
                    ? 600
                    : MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxHeight: 500),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Chọn khoảng thời gian',
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _AdminColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                          color: _AdminColors.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Từ ngày',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _AdminColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        tempStartDate ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setDialogState(() {
                                      tempStartDate = picked;
                                      if (tempEndDate != null &&
                                          tempEndDate!.isBefore(picked)) {
                                        tempEndDate = null;
                                      }
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _AdminColors.border,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 18,
                                        color: _AdminColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        tempStartDate != null
                                            ? DateFormat(
                                                'dd/MM/yyyy',
                                              ).format(tempStartDate!)
                                            : 'Chọn ngày',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: tempStartDate != null
                                              ? _AdminColors.textPrimary
                                              : _AdminColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đến ngày',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _AdminColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: tempStartDate == null
                                    ? null
                                    : () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate:
                                              tempEndDate ?? tempStartDate!,
                                          firstDate: tempStartDate!,
                                          lastDate: DateTime.now(),
                                        );
                                        if (picked != null) {
                                          setDialogState(
                                            () => tempEndDate = picked,
                                          );
                                        }
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _AdminColors.border,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    color: tempStartDate == null
                                        ? _AdminColors.background
                                        : _AdminColors.white,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 18,
                                        color: tempStartDate == null
                                            ? _AdminColors.textSecondary
                                            : _AdminColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        tempEndDate != null
                                            ? DateFormat(
                                                'dd/MM/yyyy',
                                              ).format(tempEndDate!)
                                            : 'Chọn ngày',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: tempEndDate != null
                                              ? _AdminColors.textPrimary
                                              : _AdminColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() => _tempSelectedDateRange = null);
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            'Xóa bộ lọc',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _AdminColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed:
                              (tempStartDate != null &&
                                  tempEndDate != null &&
                                  !tempEndDate!.isBefore(tempStartDate!))
                              ? () {
                                  setState(
                                    () =>
                                        _tempSelectedDateRange = DateTimeRange(
                                          start: tempStartDate!,
                                          end: tempEndDate!,
                                        ),
                                  );
                                  Navigator.of(context).pop();
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _AdminColors.primary,
                            foregroundColor: _AdminColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            'Áp dụng',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (_filteredUsers.length / _itemsPerPage).ceil();
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(
      0,
      _filteredUsers.length,
    );
    final paginatedUsers = _filteredUsers.sublist(startIndex, endIndex);

    return AdminLayout(
      pageTitle: 'Quản lý Người Dùng',
      currentRoute: '/manage/users',
      child: SingleChildScrollView(
        // **ÁP DỤNG PADDING TỪ FILE THAM KHẢO**
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSearchAndFilters(),
            const SizedBox(height: 20),
            _buildResponsiveBody(paginatedUsers),
            const SizedBox(height: 20),
            if (totalPages > 1) _buildPagination(totalPages),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh sách người dùng',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tổng: ${_filteredUsers.length} người dùng',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: _AdminColors.textSecondary,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () {
            context.goNamed('admin-user-add');
          },
          icon: const Icon(Icons.add, size: 16),
          label: Text(
            'Thêm mới',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _AdminColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo Tên, Email, SĐT...',
              hintStyle: GoogleFonts.montserrat(
                color: _AdminColors.textHint,
                fontSize: 12,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: _AdminColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _AdminColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _AdminColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _AdminColors.primary),
              ),
            ),
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildDropdownFilter<UserStatus>(
                        hintText: 'Trạng thái',
                        value: _tempSelectedStatus,
                        items: UserStatus.values,
                        onChanged: (value) => setState(() {
                          _tempSelectedStatus = value;
                        }),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.people_outline, size: 14),
                        label: Text(
                          _tempSelectedRoles.isEmpty
                              ? 'Vai trò'
                              : 'Vai trò (${_tempSelectedRoles.length})',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                        onPressed: () => _showRoleFilterDialog(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _AdminColors.textPrimary,
                          side: const BorderSide(color: _AdminColors.border),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 14),
                        label: Text(
                          _tempSelectedDateRange == null
                              ? 'Lọc theo ngày'
                              : '${DateFormat('dd/MM/yyyy').format(_tempSelectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_tempSelectedDateRange!.end)}',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                        onPressed: () => _showDateRangePicker(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _AdminColors.textPrimary,
                          side: const BorderSide(color: _AdminColors.border),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.clear_all, size: 14),
                        label: Text(
                          'Xóa tất cả',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedStatus = null;
                            _selectedRoles.clear();
                            _selectedDateRange = null;
                            _tempSelectedStatus = null;
                            _tempSelectedRoles.clear();
                            _tempSelectedDateRange = null;
                            _applyFilters();
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF44336), // Red color
                          side: const BorderSide(color: Color(0xFFF44336)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check, size: 14),
                        label: Text(
                          'Áp dụng',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedStatus = _tempSelectedStatus;
                            _selectedRoles = List.from(_tempSelectedRoles);
                            _selectedDateRange = _tempSelectedDateRange;
                            _applyFilters();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _AdminColors.primary, // Blue ocean color
                          foregroundColor: _AdminColors.white,
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter<T>({
    required String hintText,
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: _AdminColors.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(hintText, style: GoogleFonts.montserrat(fontSize: 11)),
          style: GoogleFonts.montserrat(
            fontSize: 11,
            color: _AdminColors.textPrimary,
          ),
          dropdownColor: _AdminColors.white,
          items: [
            DropdownMenuItem<T>(
              value: null,
              child: Text(
                'Tất cả',
                style: GoogleFonts.montserrat(fontSize: 11),
              ),
            ),
            ...items.map(
              (item) => DropdownMenuItem<T>(
                value: item,
                child: Text(
                  enumToString(item!),
                  style: GoogleFonts.montserrat(fontSize: 11),
                ),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildResponsiveBody(List<User> users) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return _buildUserListView(users);
        } else {
          return _buildUserTable(users);
        }
      },
    );
  }

  Widget _buildUserTable(List<User> users) {
    final List<Map<String, dynamic>> columns = [
      {'label': 'Người dùng', 'flex': 3},
      {'label': 'Liên hệ', 'flex': 3},
      {'label': 'Trạng thái', 'flex': 2},
      {'label': 'Vai trò', 'flex': 2},
      {'label': 'Ngày tạo', 'flex': 2, 'sortable': true},
      {'label': 'Hành động', 'flex': 1},
    ];

    return Container(
      decoration: BoxDecoration(
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: _AdminColors.background,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: _AdminColors.border)),
            ),
            child: Row(
              children: columns.asMap().entries.map((entry) {
                int idx = entry.key;
                Map<String, dynamic> col = entry.value;
                return Expanded(
                  flex: col['flex'],
                  child: (col['sortable'] ?? false)
                      ? InkWell(
                          onTap: () => _onSort(idx + 1, !_sortAscending),
                          child: Row(
                            children: [
                              _buildHeaderCell(col['label']),
                              const SizedBox(width: 4),
                              if (_sortColumnIndex == idx + 1)
                                Icon(
                                  _sortAscending
                                      ? Icons.arrow_upward
                                      : Icons.arrow_downward,
                                  size: 14,
                                  color: _AdminColors.textPrimary,
                                ),
                            ],
                          ),
                        )
                      : _buildHeaderCell(col['label']),
                );
              }).toList(),
            ),
          ),
          if (users.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'Không có dữ liệu phù hợp.',
                style: GoogleFonts.montserrat(
                  color: _AdminColors.textSecondary,
                ),
              ),
            )
          else
            ...users.map((user) => _buildUserTableRow(user)),
        ],
      ),
    );
  }

  Widget _buildUserTableRow(User user) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _AdminColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(user.avatarUrl ?? ''),
                  radius: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    user.fullName,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email, style: GoogleFonts.montserrat(fontSize: 12)),
                Text(
                  user.phoneNumber ?? 'Chưa có SĐT',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: _buildStatusBadge(user.status)),
          Expanded(
            flex: 2,
            child: Text(
              user.roles.map((r) => enumToString(r.role)).join(', '),
              style: GoogleFonts.montserrat(fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              DateFormat('dd/MM/yyyy').format(user.createdAt),
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 18,
                      color: _AdminColors.info,
                    ),
                    tooltip: 'Quản lý',
                    onPressed: () {
                      context.goNamed(
                        'admin-user-view',
                        pathParameters: {'id': user.id},
                      );
                    },
                  ),
                  if (user.status == UserStatus.PENDING_ACTIVATION)
                    IconButton(
                      icon: const Icon(
                        Icons.send_outlined,
                        size: 18,
                        color: _AdminColors.success,
                      ),
                      tooltip: 'Gửi lại lời mời',
                      onPressed: () {
                        _resendInvitation(user);
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserListView(List<User> users) {
    if (users.isEmpty) {
      return Center(
        child: Text(
          'Không có dữ liệu phù hợp.',
          style: GoogleFonts.montserrat(color: _AdminColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _AdminColors.border),
          ),
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(user.avatarUrl ?? ''),
                      radius: 25,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            user.email,
                            style: GoogleFonts.montserrat(
                              color: _AdminColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(user.status),
                  ],
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  Icons.phone_outlined,
                  user.phoneNumber ?? 'Chưa cập nhật',
                ),
                _buildInfoRow(
                  Icons.verified_user_outlined,
                  'Vai trò: ${user.roles.map((r) => enumToString(r.role)).join(', ')}',
                ),
                _buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Ngày tạo: ${DateFormat('dd/MM/yyyy').format(user.createdAt)}',
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.settings_outlined, size: 16),
                      label: const Text('Quản lý'),
                      onPressed: () {
                        context.goNamed(
                          'admin-user-view',
                          pathParameters: {'id': user.id},
                        );
                      },
                    ),
                    if (user.status == UserStatus.PENDING_ACTIVATION)
                      TextButton.icon(
                        icon: const Icon(Icons.send_outlined, size: 16),
                        label: const Text('Gửi lại'),
                        style: TextButton.styleFrom(
                          foregroundColor: _AdminColors.success,
                        ),
                        onPressed: () {
                          _resendInvitation(user);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: _AdminColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.montserrat(fontSize: 12),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(UserStatus status) {
    Color color;
    String text = enumToString(status);
    switch (status) {
      case UserStatus.ACTIVE:
        color = _AdminColors.success;
        break;
      case UserStatus.INACTIVE:
        color = _AdminColors.warning;
        break;
      case UserStatus.BANNED:
        color = _AdminColors.error;
        break;
      case UserStatus.PENDING_ACTIVATION:
        color = _AdminColors.info;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: _AdminColors.textSecondary,
      ),
    );
  }

  Widget _buildPagination(int totalPages) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang $_currentPage / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: _AdminColors.textSecondary,
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _AdminColors.border),
                    color: _currentPage > 1
                        ? _AdminColors.white
                        : _AdminColors.background,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    onPressed: _currentPage > 1
                        ? () => setState(() => _currentPage--)
                        : null,
                    icon: Icon(
                      Icons.chevron_left,
                      color: _currentPage > 1
                          ? _AdminColors.textPrimary
                          : _AdminColors.textSecondary,
                    ),
                  ),
                ),
                ...List.generate(totalPages <= 5 ? totalPages : 5, (index) {
                  final pageNum = index + 1;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() => _currentPage = pageNum),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _currentPage == pageNum
                                ? _AdminColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _currentPage == pageNum
                                  ? _AdminColors.primary
                                  : _AdminColors.border,
                            ),
                          ),
                          child: Text(
                            '$pageNum',
                            style: GoogleFonts.montserrat(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _currentPage == pageNum
                                  ? Colors.white
                                  : _AdminColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _AdminColors.border),
                    color: _currentPage < totalPages
                        ? _AdminColors.white
                        : _AdminColors.background,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    onPressed: _currentPage < totalPages
                        ? () => setState(() => _currentPage++)
                        : null,
                    icon: Icon(
                      Icons.chevron_right,
                      color: _currentPage < totalPages
                          ? _AdminColors.textPrimary
                          : _AdminColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
