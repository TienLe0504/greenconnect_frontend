import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/user/model/userTestModel.dart';

// Copy bảng màu để sử dụng
class _AdminColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color background = Color(0xFFFAFAFA);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
}

class AdminUserViewScreen extends StatefulWidget {
  final String userId;
  const AdminUserViewScreen({super.key, required this.userId});

  @override
  State<AdminUserViewScreen> createState() => _AdminUserViewScreenState();
}

class _AdminUserViewScreenState extends State<AdminUserViewScreen> {
  late User _user;
  late List<Order> _orders;
  int _currentPage = 1;
  final int _itemsPerPage = 8;

  // Trạng thái tạm cho chỉnh sửa
  late UserStatus _tempStatus;
  late List<UserRoleType> _tempRoles;
  late double _tempLoyaltyPoints;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    // Tìm người dùng trong danh sách dữ liệu giả
    _user = testUsers.firstWhere(
      (u) => u.id == widget.userId,
      orElse: () => testUsers.first,
    ); // fallback
    _orders = _user.orders;
    // Sắp xếp đơn hàng mới nhất lên đầu
    _orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));

    // Khởi tạo giá trị tạm
    _tempStatus = _user.status;
    _tempRoles = _user.roles.map((r) => r.role).toList();
    _tempLoyaltyPoints = _user.loyaltyPoints;
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Chi Tiết Người Dùng',
      currentRoute: '/manage/users',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  // Layout 2 cột cho màn hình lớn
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            _buildPersonalInfoCard(),
                            const SizedBox(height: 20),
                            _buildAdminActionsCard(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            _buildRolesAndAddressCard(),
                            const SizedBox(height: 20),
                            _buildLoyaltyPointsCard(),
                            const SizedBox(height: 20),
                            _buildPurchaseHistoryCard(),
                          ],
                        ),
                      ),
                    ],
                  );
                } else {
                  // Layout 1 cột cho màn hình nhỏ
                  return Column(
                    children: [
                      _buildPersonalInfoCard(),
                      const SizedBox(height: 20),
                      _buildRolesAndAddressCard(),
                      const SizedBox(height: 20),
                      _buildAdminActionsCard(),
                      const SizedBox(height: 20),
                      _buildLoyaltyPointsCard(),
                      const SizedBox(height: 20),
                      _buildPurchaseHistoryCard(),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Người dùng: ${_user.fullName}',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Mã người dùng: #${_user.userCode}',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: _AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _AdminColors.border),
      ),
      elevation: 0,
      color: _AdminColors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _AdminColors.textSecondary),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: _AdminColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return _buildInfoCard(
      title: 'Thông tin cá nhân',
      children: [
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(_user.avatarUrl ?? ''),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: _AdminColors.primary,
                  child: IconButton(
                    icon: const Icon(
                      Icons.camera_alt,
                      size: 14,
                      color: Colors.white,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      /* TODO: Handle Avatar Upload */
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoRow(Icons.person, 'Tên', _user.fullName),
        _buildInfoRow(Icons.email, 'Email', _user.email),
        _buildInfoRow(Icons.phone, 'SĐT', _user.phoneNumber ?? 'Chưa cập nhật'),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user,
                size: 16,
                color: _AdminColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Text(
                'Trạng thái: ',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: _AdminColors.textSecondary,
                ),
              ),
              _buildStatusBadge(_user.status),
            ],
          ),
        ),
        _buildInfoRow(
          Icons.calendar_today,
          'Ngày tạo',
          DateFormat('dd/MM/yyyy').format(_user.createdAt),
        ),
      ],
    );
  }

  Widget _buildRolesAndAddressCard() {
    return _buildInfoCard(
      title: 'Vai trò & Địa chỉ',
      children: [
        Text(
          'Vai trò hiện tại:',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: _user.roles
              .map(
                (role) => Chip(
                  label: Text(
                    enumToString(role.role),
                    style: GoogleFonts.montserrat(fontSize: 11),
                  ),
                  backgroundColor: _AdminColors.primary.withOpacity(0.1),
                  side: BorderSide.none,
                ),
              )
              .toList(),
        ),
        const Divider(height: 24),
        Text(
          'Địa chỉ giao hàng mặc định:',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        if (_user.defaultAddress != null)
          Text(
            '${_user.defaultAddress!.street}, ${_user.defaultAddress!.city}, ${_user.defaultAddress!.country}',
            style: GoogleFonts.montserrat(fontSize: 13),
          )
        else
          Text(
            'Chưa có địa chỉ.',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: _AdminColors.textSecondary,
            ),
          ),
      ],
    );
  }

  Widget _buildAdminActionsCard() {
    return _buildInfoCard(
      title: 'Thao tác quản trị',
      children: [
        // 1. Trạng thái tài khoản
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_user,
                  size: 16,
                  color: _AdminColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Trạng thái:',
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(_tempStatus),
              ],
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit, size: 14),
              label: Text('Sửa', style: GoogleFonts.montserrat(fontSize: 11)),
              onPressed: () => _showEditStatusDialog(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 24),

        // 2. Vai trò
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.people,
                        size: 16,
                        color: _AdminColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Vai trò:',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: _tempRoles
                        .map(
                          (role) => Chip(
                            label: Text(
                              enumToString(role),
                              style: GoogleFonts.montserrat(fontSize: 11),
                            ),
                            backgroundColor: _AdminColors.primary.withOpacity(
                              0.1,
                            ),
                            side: BorderSide.none,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit, size: 14),
              label: Text('Sửa', style: GoogleFonts.montserrat(fontSize: 11)),
              onPressed: () => _showEditRolesDialog(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 24),

        // 3. Điểm tích lũy
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.stars,
                  size: 16,
                  color: _AdminColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Điểm tích lũy:',
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  NumberFormat('#,##0').format(_tempLoyaltyPoints),
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _AdminColors.primary,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  iconSize: 24,
                  color: _AdminColors.error,
                  onPressed: () {
                    setState(() {
                      if (_tempLoyaltyPoints >= 100) {
                        _tempLoyaltyPoints -= 100;
                        _hasChanges = true;
                      }
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  iconSize: 24,
                  color: _AdminColors.success,
                  onPressed: () {
                    setState(() {
                      _tempLoyaltyPoints += 100;
                      _hasChanges = true;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Nút áp dụng
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check, size: 18),
            label: Text(
              'Áp dụng thay đổi',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: _hasChanges ? _applyChanges : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _AdminColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              disabledBackgroundColor: _AdminColors.border,
            ),
          ),
        ),
      ],
    );
  }

  void _showEditStatusDialog() {
    showDialog(
      context: context,
      builder: (context) {
        UserStatus selectedStatus = _tempStatus;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text(
                'Chỉnh sửa trạng thái',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: UserStatus.values.map((status) {
                  return RadioListTile<UserStatus>(
                    title: Row(
                      children: [
                        _buildStatusBadge(status),
                        const SizedBox(width: 8),
                        Text(
                          enumToString(status),
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    value: status,
                    groupValue: selectedStatus,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedStatus = value!;
                      });
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Hủy',
                    style: GoogleFonts.montserrat(color: Colors.black),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _tempStatus = selectedStatus;
                      _hasChanges = true;
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _AdminColors.primary,
                  ),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditRolesDialog() {
    showDialog(
      context: context,
      builder: (context) {
        List<UserRoleType> selectedRoles = List.from(_tempRoles);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text(
                'Chỉnh sửa vai trò',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width > 600
                      ? 400
                      : MediaQuery.of(context).size.width * 0.8,
                  maxHeight: 300,
                ),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width > 600
                      ? 400
                      : MediaQuery.of(context).size.width * 0.8,
                  child: ListView(
                    shrinkWrap: true,
                    children: UserRoleType.values.map((role) {
                      final isSelected = selectedRoles.contains(role);
                      return CheckboxListTile(
                        title: Text(
                          enumToString(role),
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: Colors.black,
                          ),
                        ),
                        value: isSelected,
                        onChanged: (value) {
                          setDialogState(() {
                            if (value == true) {
                              selectedRoles.add(role);
                            } else {
                              if (selectedRoles.length > 1) {
                                selectedRoles.remove(role);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Người dùng phải có ít nhất 1 vai trò',
                                      style: GoogleFonts.montserrat(),
                                    ),
                                  ),
                                );
                              }
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Hủy',
                    style: GoogleFonts.montserrat(color: Colors.black),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _tempRoles = selectedRoles;
                      _hasChanges = true;
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _AdminColors.primary,
                  ),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _applyChanges() {
    // TODO: Gọi API để cập nhật thông tin người dùng
    setState(() {
      _user.status = _tempStatus;
      _user.loyaltyPoints = _tempLoyaltyPoints;

      // Cập nhật roles
      final updatedRoles = _tempRoles.map((roleType) {
        // Tìm UserRole hiện tại có cùng role type
        final existingRole = _user.roles.firstWhere(
          (r) => r.role == roleType,
          orElse: () => UserRole(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            userId: _user.id,
            role: roleType,
            isPrimary: false,
            assignedAt: DateTime.now(),
          ),
        );
        return existingRole;
      }).toList();

      // Xóa roles cũ và thêm roles mới
      _user.roles.clear();
      _user.roles.addAll(updatedRoles);

      _hasChanges = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã cập nhật thông tin người dùng thành công!',
          style: GoogleFonts.montserrat(),
        ),
        backgroundColor: _AdminColors.success,
      ),
    );
  }

  Widget _buildLoyaltyPointsCard() {
    return _buildInfoCard(
      title: 'Điểm tích lũy',
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Tổng điểm:', style: GoogleFonts.montserrat(fontSize: 14)),
            Text(
              NumberFormat('#,##0').format(_user.loyaltyPoints),
              style: GoogleFonts.montserrat(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _AdminColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPurchaseHistoryCard() {
    final totalPages = (_orders.length / _itemsPerPage).ceil();
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, _orders.length);
    final paginatedOrders = _orders.sublist(startIndex, endIndex);

    return _buildInfoCard(
      title: 'Lịch sử mua hàng (${_orders.length} đơn)',
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 20,
            headingRowHeight: 40,
            dataRowMinHeight: 36,
            dataRowMaxHeight: 48,
            columns: [
              DataColumn(
                label: Text(
                  'Mã đơn',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Tóm tắt',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Trạng thái',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Tổng tiền',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Ngày đặt',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Hành động',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            rows: paginatedOrders.map((order) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(order.id, style: GoogleFonts.montserrat(fontSize: 12)),
                  ),
                  DataCell(
                    SizedBox(
                      width: 150,
                      child: Text(
                        order.summary,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.montserrat(fontSize: 12),
                      ),
                    ),
                  ),
                  DataCell(_buildOrderStatusBadge(order.status)),
                  DataCell(
                    Text(
                      NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: '₫',
                      ).format(order.total),
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                  ),
                  DataCell(
                    Text(
                      DateFormat('dd/MM/yyyy').format(order.orderDate),
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                  ),
                  DataCell(
                    IconButton(
                      icon: const Icon(Icons.visibility, size: 18),
                      onPressed: () {
                        /* TODO: Go to Order Details */
                      },
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        if (totalPages > 1) ...[
          const Divider(height: 24),
          _buildPagination(totalPages),
        ],
      ],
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
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOrderStatusBadge(OrderStatus status) {
    Color color;
    String text = orderStatusToString(status);
    switch (status) {
      case OrderStatus.DELIVERED:
        color = _AdminColors.success;
        break;
      case OrderStatus.CANCELED:
        color = _AdminColors.error;
        break;
      case OrderStatus.SHIPPED:
      case OrderStatus.PROCESSING:
        color = _AdminColors.warning;
        break;
      default:
        color = _AdminColors.textSecondary;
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
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPagination(int totalPages) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: _currentPage > 1
              ? () => setState(() => _currentPage--)
              : null,
        ),
        Text(
          'Trang $_currentPage / $totalPages',
          style: GoogleFonts.montserrat(fontSize: 12),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _currentPage < totalPages
              ? () => setState(() => _currentPage++)
              : null,
        ),
      ],
    );
  }
}
