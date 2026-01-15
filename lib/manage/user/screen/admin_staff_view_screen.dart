import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/staff/staff_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/staff/staff_state.dart';
import 'package:green_connect/BLoCPattern/core/mappers/status_mapper.dart';
import 'package:green_connect/BLoCPattern/core/mappers/role_mapper.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'
    as api_user;
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/manage/user/screen/staff_screen_state_manager.dart'; // THÊM MỚI

// Bảng màu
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

class AdminStaffViewScreen extends StatefulWidget {
  final String userId;
  const AdminStaffViewScreen({Key? key, required this.userId})
    : super(key: key);

  @override
  State<AdminStaffViewScreen> createState() => _AdminStaffViewScreenState();
}

class _AdminStaffViewScreenState extends State<AdminStaffViewScreen> {
  final LoggerService _logger = LoggerService();
  // THÊM MỚI: Lấy instance của Singleton
  final StaffScreenStateManager _stateManager = StaffScreenStateManager();

  api_user.UserModel? _user;
  bool _isLoading = true;

  // Trạng thái tạm để chỉnh sửa
  String? _tempStatus;
  List<String> _tempRoles = [];
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();

    _logger.info('📍 [View Screen] Init - Loading user data', 'STAFF_VIEW');

    _loadUserData();
  }

  /// Load user data từ StaffCubit state
  void _loadUserData() {
    final staffState = context.read<StaffCubit>().state;

    if (staffState is StaffLoaded) {
      // Tìm user trong danh sách đã load
      final foundUser = staffState.staff.firstWhere(
        (user) => user.id == widget.userId,
        orElse: () => api_user.UserModel(
          id: '',
          email: '',
          fullName: '',
          provider: '',
          roles: [],
          primaryRole: '',
          status: '',
          loyaltyPoints: 0,
          totpEnabled: false,
          createdAt: '',
          updatedAt: '',
        ),
      );

      if (foundUser.id.isEmpty) {
        // User không tồn tại, quay về danh sách
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go('/manage/staff');
          }
        });
        return;
      }

      setState(() {
        _user = foundUser;
        // Set _tempStatus = trạng thái hiện tại ban đầu
        _tempStatus = StatusMapper.toVietnamese(foundUser.status);
        _tempRoles = foundUser.roles
            .map((role) => RoleMapper.toVietnamese(role))
            .toList();
        _isLoading = false;
      });
    } else {
      // Chưa có data, load lại danh sách
      context.read<StaffCubit>().getNonCustomerUsers(page: 0, pageSize: 20);

      // Đợi load xong rồi tìm lại
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _loadUserData();
          });
        }
      });
    }
  }

  /// Lấy danh sách staff roles không bao gồm Shipper
  List<String> _getStaffRolesWithoutShipper() {
    return RoleMapper.getAllStaffVietnamese()
        .where((role) => role != 'Shipper')
        .toList();
  }

  /// Xử lý logic chọn role: Admin bao hàm các role khác
  void _handleRoleToggle(String role, bool? value) {
    setState(() {
      if (role == 'Quản trị viên') {
        // Nếu chọn Admin
        if (value == true) {
          // Thêm Admin và bỏ tất cả các role khác
          _tempRoles = ['Quản trị viên'];
        } else {
          // Bỏ Admin (phải có ít nhất 1 role)
          if (_tempRoles.length <= 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Nhân viên phải có ít nhất 1 vai trò.',
                  style: GoogleFonts.montserrat(),
                ),
              ),
            );
            return;
          }
          _tempRoles.remove(role);
        }
      } else {
        // Nếu chọn các role khác (không phải Admin)
        if (value == true) {
          // Thêm role này và bỏ Admin nếu có
          _tempRoles.remove('Quản trị viên');
          _tempRoles.add(role);
        } else {
          // Bỏ role này (phải có ít nhất 1 role)
          if (_tempRoles.length <= 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Nhân viên phải có ít nhất 1 vai trò.',
                  style: GoogleFonts.montserrat(),
                ),
              ),
            );
            return;
          }
          _tempRoles.remove(role);
        }
      }
      _checkForChanges();
    });
  }

  void _checkForChanges() {
    if (_user == null) return;

    final originalRoles = _user!.roles
        .map((role) => RoleMapper.toVietnamese(role))
        .toList();
    final originalStatus = StatusMapper.toVietnamese(_user!.status);

    // Status changed nếu khác với status gốc
    bool statusChanged = originalStatus != _tempStatus;
    bool rolesChanged =
        originalRoles.length != _tempRoles.length ||
        !Set.from(originalRoles).containsAll(_tempRoles);

    if (mounted) {
      setState(() {
        _hasChanges = statusChanged || rolesChanged;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading khi đang load user data
    if (_isLoading || _user == null) {
      return AdminLayout(
        pageTitle: 'Chi tiết Nhân viên',
        currentRoute: '/manage/staff',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return AdminLayout(
      pageTitle: 'Chi tiết Nhân viên',
      currentRoute: '/manage/staff',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  // Giao diện 2 cột cho màn hình lớn
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: _buildPersonalInfoCard()),
                      const SizedBox(width: 20),
                      Expanded(flex: 3, child: _buildAdminActionsCard()),
                    ],
                  );
                } else {
                  // Giao diện 1 cột cho màn hình nhỏ
                  return Column(
                    children: [
                      _buildPersonalInfoCard(),
                      const SizedBox(height: 20),
                      _buildAdminActionsCard(),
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

  /// Navigate về màn hình danh sách với flag `fromChild`
  void _navigateBackToList() {
    _logger.info(
      '🔙 [Navigate Back] Returning to list with fromChild flag',
      'STAFF_VIEW',
    );

    // ✅ Gửi tín hiệu refresh TRƯỚC khi navigate
    _stateManager.triggerRefresh();

    // ✅ Navigate với extra flag để báo "đây là quay lại từ trang con"
    context.go('/manage/staff', extra: {'fromChild': true});
  }

  /// 🔄 Gửi lại email kích hoạt
  void _handleResendInvitation() async {
    if (_user == null) return;

    _logger.info(
      '🔄 [Resend Invitation] START - Email: ${_user!.email}',
      'STAFF_VIEW',
    );

    // ✅ Hiển thị loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _AdminColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Đang gửi email kích hoạt...',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    try {
      // Gọi cubit để resend activation email
      final response = await context.read<StaffCubit>().resendActivation(
        email: _user!.email,
      );

      // ✅ Đóng loading dialog
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Kiểm tra tokenSent để xác định thành công hay thất bại
      if (response.tokenSent) {
        // ✅ Thành công - hiển thị thông báo xanh
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Đã gửi lại email kích hoạt đến ${_user!.email}',
                style: GoogleFonts.montserrat(),
              ),
              backgroundColor: _AdminColors.success,
            ),
          );
        }

        _logger.info(
          '✅ [Resend Invitation] Success - Email sent to ${_user!.email}',
          'STAFF_VIEW',
        );
      } else {
        // ❌ Thất bại - hiển thị thông báo đỏ với lỗi cụ thể
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message.isNotEmpty
                    ? response.message
                    : 'Không thể gửi email. Vui lòng thử lại sau.',
                style: GoogleFonts.montserrat(),
              ),
              backgroundColor: _AdminColors.error,
            ),
          );
        }

        _logger.error(
          '❌ [Resend Invitation] Failed - ${response.message}',
          null,
          null,
          'STAFF_VIEW',
        );
      }
    } catch (e, stackTrace) {
      // ✅ Đóng loading dialog nếu có lỗi
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Xử lý lỗi không mong muốn (không nên xảy ra vì repository không throw)
      _logger.error(
        '❌ [Resend Invitation] Unexpected error',
        e,
        stackTrace,
        'STAFF_VIEW',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại sau.',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.error,
          ),
        );
      }
    }
  }

  Widget _buildHeader() {
    if (_user == null) return const SizedBox.shrink();

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _navigateBackToList, // ✅ Gọi hàm mới
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _user!.fullName,
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'ID: ${_user!.id.substring(0, 8)}...',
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

  // SỬA ĐỔI: Xóa method _buildStaffListUrlWithQueryParams (không còn dùng)
  // Lý do: Nút Back giờ sử dụng _previousQueryParams đã lưu từ URL ban đầu

  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    if (_user == null) return const SizedBox.shrink();

    return _buildInfoCard(
      title: 'Thông tin cá nhân',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: _AdminColors.primary,
              radius: 40,
              child: Text(
                _user!.fullName.isNotEmpty
                    ? _user!.fullName[0].toUpperCase()
                    : '?',
                style: GoogleFonts.montserrat(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _AdminColors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _user!.fullName,
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _user!.email,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      color: _AdminColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildStatusBadge(StatusMapper.toVietnamese(_user!.status)),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 24),
        _buildInfoRow(
          'Ngày tạo:',
          DateFormat(
            'dd/MM/yyyy HH:mm',
          ).format(DateTime.parse(_user!.createdAt)),
        ),
        _buildInfoRow(
          'Vai trò:',
          _user!.roles.map((r) => RoleMapper.toVietnamese(r)).join(', '),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: GoogleFonts.montserrat(color: _AdminColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminActionsCard() {
    // Lấy tất cả vai trò staff (không bao gồm Khách hàng và Shipper)
    final allStaffRoles = _getStaffRolesWithoutShipper();

    // Xác định danh sách trạng thái hiển thị trong dropdown
    List<String> availableStatuses = [];
    String? currentStatusVietnamese;

    if (_user != null) {
      currentStatusVietnamese = StatusMapper.toVietnamese(_user!.status);

      // Luôn thêm trạng thái hiện tại vào đầu danh sách
      availableStatuses.add(currentStatusVietnamese);

      if (currentStatusVietnamese == 'Chờ kích hoạt') {
        // Trường hợp 1: Chờ kích hoạt → có thể chuyển sang Hoạt động hoặc Không hoạt động
        availableStatuses.addAll(['Hoạt động', 'Không hoạt động']);
      } else if (currentStatusVietnamese == 'Hoạt động') {
        // Trường hợp 2: Hoạt động → chỉ có thể chuyển sang Không hoạt động
        availableStatuses.add('Không hoạt động');
      } else if (currentStatusVietnamese == 'Không hoạt động') {
        // Trường hợp 3: Không hoạt động → chỉ có thể chuyển sang Hoạt động
        availableStatuses.add('Hoạt động');
      }
    }

    return _buildInfoCard(
      title: 'Thao tác quản trị',
      children: [
        Text(
          'Trạng thái tài khoản',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _tempStatus ?? currentStatusVietnamese,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: _AdminColors.white,
          ),
          items: availableStatuses
              .map(
                (status) =>
                    DropdownMenuItem(value: status, child: Text(status)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _tempStatus = value);
              _checkForChanges();
            }
          },
        ),
        const Divider(height: 24),
        Text(
          'Vai trò',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _AdminColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _AdminColors.border),
          ),
          child: Column(
            children: allStaffRoles.map((role) {
              return CheckboxListTile(
                title: Text(role, style: GoogleFonts.montserrat(fontSize: 14)),
                value: _tempRoles.contains(role),
                onChanged: (value) => _handleRoleToggle(role, value),
                activeColor: _AdminColors.primary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),
        if (_tempStatus == 'Chờ kích hoạt') ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(
                Icons.send_outlined,
                color: _AdminColors.success,
              ),
              label: Text(
                'Gửi lại lời mời',
                style: GoogleFonts.montserrat(
                  color: _AdminColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () => _handleResendInvitation(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _AdminColors.success),
                backgroundColor: _AdminColors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_outline),
            label: Text(
              'Áp dụng thay đổi',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
            onPressed: _hasChanges ? _handleApplyChanges : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _AdminColors.primary,
              foregroundColor: _AdminColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        // 🔐 Nút Reset 2FA (chỉ hiện khi user đã bật 2FA)
        if (_user!.totpEnabled) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _handleReset2FA,
              icon: const Icon(Icons.lock_reset, size: 18),
              label: Text(
                'Reset xác thực 2 bước',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _AdminColors.warning,
                side: BorderSide(color: _AdminColors.warning),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// 🔐 Reset 2FA của user
  void _handleReset2FA() async {
    if (_user == null) return;

    // Hiển thị dialog xác nhận
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Xác nhận Reset 2FA',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Bạn có chắc chắn muốn reset xác thực 2 bước cho ${_user!.fullName}?\n\nUser sẽ phải đăng nhập lại và thiết lập 2FA mới.',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _AdminColors.warning,
            ),
            child: const Text('Reset 2FA'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    _logger.info('🔐 [Reset 2FA] START - Email: ${_user!.email}', 'STAFF_VIEW');

    // Hiển thị loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Đang reset 2FA...'),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    try {
      // Gọi cubit để reset 2FA
      final updatedUser = await context.read<StaffCubit>().reset2FA(
        email: _user!.email,
      );

      // Đóng loading dialog
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Cập nhật local user state
      setState(() {
        _user = updatedUser;
        _tempStatus = StatusMapper.toVietnamese(updatedUser.status);
        _tempRoles = updatedUser.roles
            .map((role) => RoleMapper.toVietnamese(role))
            .toList();
        _hasChanges = false;
      });

      // Hiển thị thông báo thành công
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã reset Google Authenticator thành công. ${_user!.fullName} phải đăng nhập lại và thiết lập 2FA mới.',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.success,
            duration: const Duration(seconds: 5),
          ),
        );
      }

      _logger.info(
        '✅ [Reset 2FA] Success - User: ${updatedUser.email}',
        'STAFF_VIEW',
      );
    } catch (e, stackTrace) {
      // Đóng loading dialog nếu có lỗi
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      _logger.error('❌ [Reset 2FA] Error', e, stackTrace, 'STAFF_VIEW');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lỗi khi reset 2FA: ${e.toString()}',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _handleApplyChanges() async {
    if (_user == null) return;

    // Kiểm tra xem có ít nhất 1 role không
    if (_tempRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Vui lòng chọn ít nhất 1 vai trò',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: _AdminColors.error,
        ),
      );
      return;
    }

    // So sánh với dữ liệu gốc để chỉ gửi trường thay đổi
    final originalStatus = StatusMapper.toVietnamese(_user!.status);
    final originalRoles = _user!.roles
        .map((role) => RoleMapper.toVietnamese(role))
        .toList();

    // Kiểm tra status có thay đổi không
    String? statusToUpdate;
    if (_tempStatus != originalStatus) {
      statusToUpdate = StatusMapper.toEnglish(_tempStatus!);
    }

    // Kiểm tra roles có thay đổi không
    List<String>? rolesToUpdate;
    final tempRolesSorted = List<String>.from(_tempRoles)..sort();
    final originalRolesSorted = List<String>.from(originalRoles)..sort();
    if (tempRolesSorted.toString() != originalRolesSorted.toString()) {
      rolesToUpdate = _tempRoles.map((r) => RoleMapper.toEnglish(r)).toList();
    }

    // Nếu không có gì thay đổi, không cần gọi API
    if (statusToUpdate == null && rolesToUpdate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Không có thay đổi nào để áp dụng',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: _AdminColors.info,
        ),
      );
      return;
    }

    try {
      // Gọi API update user với chỉ các trường thay đổi
      final updatedUser = await context.read<StaffCubit>().updateUser(
        email: _user!.email,
        status: statusToUpdate, // null nếu không thay đổi
        roles: rolesToUpdate, // null nếu không thay đổi
      );

      // Cập nhật _user với dữ liệu từ server response
      setState(() {
        _user = updatedUser;
        _tempStatus = StatusMapper.toVietnamese(updatedUser.status);
        _tempRoles = updatedUser.roles
            .map((role) => RoleMapper.toVietnamese(role))
            .toList();
        _hasChanges = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã cập nhật thông tin nhân viên thành công',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.success,
          ),
        );

        // ✅ Giữ lại trang hiện tại, không navigate về list
        _logger.info(
          '✅ [Apply Changes] Update successful - staying on current page',
          'STAFF_VIEW',
        );

        // Trigger refresh để list cập nhật khi quay lại
        _stateManager.triggerRefresh();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lỗi khi cập nhật: ${e.toString()}',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.error,
          ),
        );
      }
    }
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text = status;

    switch (status) {
      case 'Hoạt động':
        color = _AdminColors.success;
        break;
      case 'Không hoạt động':
        color = _AdminColors.warning;
        break;
      case 'Chờ kích hoạt':
        color = _AdminColors.info;
        break;
      default:
        color = _AdminColors.textSecondary;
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
      ),
    );
  }
}
