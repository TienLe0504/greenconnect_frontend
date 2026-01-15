import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/user/model/userTestModel.dart';
import 'package:green_connect/BLoCPattern/blocs/staff/staff_cubit.dart';
import 'package:green_connect/BLoCPattern/core/mappers/role_mapper.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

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
}

class AdminAddUserScreen extends StatefulWidget {
  const AdminAddUserScreen({super.key});

  @override
  State<AdminAddUserScreen> createState() => _AdminAddUserScreenState();
}

class _AdminAddUserScreenState extends State<AdminAddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final LoggerService _logger = LoggerService();
  List<UserRoleType> _selectedRoles = [];

  bool _isFormValid = false;
  bool _isSending = false; // Track sending state

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateForm);
  }

  @override
  void dispose() {
    _emailController.removeListener(_validateForm);
    _emailController.dispose();
    super.dispose();
  }

  void _validateForm() {
    // Thêm kiểm tra `mounted` để tránh lỗi setState sau khi dispose
    if (!mounted) return;

    final bool isEmailValid =
        _emailController.text.isNotEmpty &&
        (_formKey.currentState?.validate() ?? false);
    final bool areRolesSelected = _selectedRoles.isNotEmpty;
    if (_isFormValid != (isEmailValid && areRolesSelected)) {
      setState(() {
        _isFormValid = isEmailValid && areRolesSelected;
      });
    }
  }

  Future<void> _showRoleSelectionDialog() async {
    List<UserRoleType> tempSelectedRoles = List.from(_selectedRoles);
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // Lọc bỏ vai trò CUSTOMER và SHIPPER (theo yêu cầu)
            final staffRoles = UserRoleType.values
                .where((r) => r != UserRoleType.CUSTOMER)
                .toList();

            // ✅ Logic kiểm tra: ADMIN bao hàm tất cả role khác
            final hasAdmin = tempSelectedRoles.contains(UserRoleType.ADMIN);

            // Đếm số role khác (không bao gồm ADMIN)
            final otherRolesCount = tempSelectedRoles
                .where((r) => r != UserRoleType.ADMIN)
                .length;

            // Tổng số role khác có thể chọn (không bao gồm CUSTOMER và ADMIN)
            final totalOtherRoles = staffRoles.length - 1; // -1 vì loại ADMIN

            // Kiểm tra xem đã chọn tất cả role khác chưa
            final hasAllOtherRoles = otherRolesCount == totalOtherRoles;

            return AlertDialog(
              backgroundColor: _AdminColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chọn vai trò',
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // ℹ️ Chú thích cho người dùng
                  Text(
                    'Lưu ý: Admin bao hàm tất cả quyền khác',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: _AdminColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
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
                    children: staffRoles.map((role) {
                      final isSelected = tempSelectedRoles.contains(role);
                      final isAdmin = role == UserRoleType.ADMIN;

                      // ✅ Disable logic:
                      // - Nếu đã chọn ADMIN → disable tất cả role khác
                      // - Nếu đã chọn tất cả role khác → disable ADMIN
                      final isDisabled =
                          (hasAdmin && !isAdmin) ||
                          (hasAllOtherRoles && isAdmin);

                      return CheckboxListTile(
                        title: Text(
                          RoleMapper.toVietnamese(enumToString(role)),
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: isDisabled
                                ? _AdminColors.textSecondary.withOpacity(0.5)
                                : _AdminColors.textPrimary,
                          ),
                        ),
                        value: isSelected,
                        // ✅ Disable checkbox nếu cần
                        enabled: !isDisabled,
                        onChanged: isDisabled
                            ? null
                            : (value) {
                                setDialogState(() {
                                  if (value == true) {
                                    // ✅ Nếu chọn ADMIN → clear tất cả role khác
                                    if (isAdmin) {
                                      tempSelectedRoles.clear();
                                      tempSelectedRoles.add(role);
                                    }
                                    // ✅ Nếu chọn role khác → check xem có ADMIN không, nếu có thì xóa ADMIN
                                    else {
                                      tempSelectedRoles.remove(
                                        UserRoleType.ADMIN,
                                      );
                                      tempSelectedRoles.add(role);
                                    }
                                  } else {
                                    // Bỏ chọn role
                                    tempSelectedRoles.remove(role);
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
                    style: GoogleFonts.montserrat(
                      color: _AdminColors.textPrimary,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedRoles = tempSelectedRoles;
                    });
                    _validateForm();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _AdminColors.primary,
                    foregroundColor: _AdminColors.white,
                  ),
                  child: const Text('Áp dụng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _sendInvitation() async {
    if (!_formKey.currentState!.validate() ||
        _selectedRoles.isEmpty ||
        _isSending) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    final email = _emailController.text.trim();

    // ✅ Convert UserRoleType enum to English strings
    // enumToString(UserRoleType.ADMIN) → "ADMIN" (đã là tiếng Anh)
    final englishRoles = _selectedRoles
        .map((role) => enumToString(role)) // Lấy tên enum (đã là English)
        .toList();

    _logger.info(
      '📨 [Invite User] Sending invitation to $email with roles: $englishRoles',
      'ADD_USER',
    );

    // Gọi StaffCubit để invite user (không bao giờ throw exception)
    final invitationResponse = await context.read<StaffCubit>().inviteUser(
      email: email,
      roles: englishRoles,
    );

    // ✅ Kiểm tra tokenSent để xác định thành công hay thất bại
    if (invitationResponse.tokenSent) {
      // ✅ THÀNH CÔNG
      _logger.info(
        '✅ [Invite User] Success - Token sent to $email',
        'ADD_USER',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã gửi lời mời thành công đến $email',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.success,
            duration: const Duration(seconds: 3),
          ),
        );

        // Clear form sau khi gửi thành công
        setState(() {
          _emailController.clear();
          _selectedRoles = [];
          _isFormValid = false;
          _isSending = false;
        });

        _formKey.currentState?.reset();
      }
    } else {
      // ❌ THẤT BẠI (tokenSent = false)
      _logger.error(
        '❌ [Invite User] Failed - ${invitationResponse.message}',
        null,
        null,
        'ADD_USER',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              invitationResponse.message.isNotEmpty
                  ? invitationResponse.message
                  : 'Không thể gửi lời mời. Vui lòng thử lại sau.',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.error,
            duration: const Duration(seconds: 5),
          ),
        );

        // ⚠️ KHÔNG clear form khi lỗi (user có thể sửa và gửi lại)
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Mời nhân viên mới',
      currentRoute: '/manage/staff', // Cập nhật route cho đúng
      child: Container(
        // Vẫn giữ nền trắng cho toàn bộ khu vực nội dung
        // color: _AdminColors.white,
        child: SingleChildScrollView(
          // padding: const EdgeInsets.all(24.0),
          // CẤU TRÚC MỚI: Dùng Column làm widget gốc để kiểm soát toàn bộ trang
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Căn trái cho header
            children: [
              // PHẦN 1: HEADER - Nằm ở đầu trang và căn trái
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      // ✅ Sử dụng Extra Flag Pattern để giữ state của AdminStaffScreen
                      context.go('/manage/staff', extra: {'fromChild': true});
                    },
                    tooltip: 'Quay lại',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mời nhân viên mới',
                    style: GoogleFonts.montserrat(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _AdminColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                // Thêm padding trái để thẳng hàng với tiêu đề
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  'Nhập email và chọn vai trò. Hệ thống sẽ gửi một email kích hoạt đến nhân viên.',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ),
              const Divider(height: 32),
              const SizedBox(height: 100),
              // PHẦN 2: FORM ĐƯỢC CĂN GIỮA
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Form(
                    key: _formKey,
                    onChanged: _validateForm, // Validate khi form thay đổi
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Email nhân viên',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            hintText: 'vidu@example.com',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Vui lòng nhập email';
                            final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                            if (!emailRegex.hasMatch(value))
                              return 'Định dạng email không hợp lệ';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Vai trò',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _showRoleSelectionDialog,
                          borderRadius: BorderRadius.circular(8),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    _selectedRoles.isEmpty
                                        ? 'Chọn vai trò'
                                        : _selectedRoles
                                              .map(
                                                (role) =>
                                                    RoleMapper.toVietnamese(
                                                      enumToString(role),
                                                    ),
                                              )
                                              .join(', '),
                                    style: GoogleFonts.montserrat(
                                      color: _selectedRoles.isEmpty
                                          ? _AdminColors.textSecondary
                                          : _AdminColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down),
                              ],
                            ),
                          ),
                        ),
                        // Hiển thị lỗi nếu chưa chọn vai trò
                        // Chỉ hiển thị khi người dùng đã tương tác (email đã có text)
                        if (_selectedRoles.isEmpty &&
                            _emailController.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 8.0,
                              left: 12.0,
                            ),
                            child: Text(
                              'Bạn phải chọn ít nhất một vai trò',
                              style: GoogleFonts.montserrat(
                                color: _AdminColors.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: _isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_outlined, size: 18),
                            label: Text(
                              _isSending ? 'Đang gửi...' : 'Gửi lời mời',
                            ),
                            onPressed: _isFormValid && !_isSending
                                ? _sendInvitation
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _AdminColors.primary,
                              foregroundColor: _AdminColors.white,
                              disabledBackgroundColor: _AdminColors.border,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 200),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
