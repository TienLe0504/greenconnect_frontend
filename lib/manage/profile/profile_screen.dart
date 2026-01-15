import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/profile/change_password_admin.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart';
import 'package:green_connect/BLoCPattern/core/mappers/role_mapper.dart';

/// Trang Profile của Admin
/// Hiển thị và cho phép chỉnh sửa thông tin cá nhân, đổi mật khẩu
class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({Key? key}) : super(key: key);

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  // Controllers cho thông tin cá nhân
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  bool _isSaving = false;

  // Upload avatar state
  List<int>? _selectedImageBytes;
  String? _selectedImageName;
  bool _isUploadingAvatar = false;

  // Image picker instance
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _phoneController = TextEditingController();

    // Load profile từ AuthCubit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  /// Load profile data từ AuthCubit email
  Future<void> _loadProfile() async {
    final email = await context.read<AuthCubit>().getUserEmail();
    if (email != null && mounted) {
      context.read<ProfileCubit>().getProfileByEmail(email);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Chọn avatar (Cross-platform: Web & Mobile)
  Future<void> _handleUploadAvatar() async {
    try {
      // Sử dụng ImagePicker để chọn ảnh (hỗ trợ cả web và mobile)
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) return;

      // Đọc bytes từ file
      final bytes = await image.readAsBytes();
      final fileName = image.name;

      // Validate file size (max 5MB)
      if (bytes.length > 5 * 1024 * 1024) {
        _showErrorSnackBar('Ảnh quá lớn. Vui lòng chọn ảnh nhỏ hơn 5MB.');
        return;
      }

      // Lưu bytes để upload sau khi nhấn Lưu
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = fileName;
      });
    } catch (e) {
      print('Error picking image: $e');
      _showErrorSnackBar('Lỗi khi chọn ảnh: ${e.toString()}');
    }
  }

  /// Save profile changes
  Future<void> _handleSavePersonalInfo() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final fullName = _fullNameController.text.trim();
    final phoneNumber = _phoneController.text.trim();

    setState(() => _isSaving = true);

    try {
      // Lấy userId từ AuthCubit
      final userId = await context.read<AuthCubit>().getUserId();
      if (userId == null) {
        throw Exception('Không tìm thấy userId');
      }

      String? cloudinaryAvatarUrl;

      // Upload avatar lên Cloudinary nếu có chọn ảnh mới
      if (_selectedImageBytes != null && _selectedImageName != null) {
        setState(() => _isUploadingAvatar = true);
        print('☁️ Uploading avatar to Cloudinary...');

        try {
          cloudinaryAvatarUrl = await CloudinaryService().uploadImageFromBytes(
            _selectedImageBytes!,
            filename: _selectedImageName!,
            folder: 'avatars',
          );
          print('✅ Avatar uploaded: $cloudinaryAvatarUrl');
        } catch (uploadError) {
          setState(() {
            _isSaving = false;
            _isUploadingAvatar = false;
          });
          _showErrorSnackBar('Lỗi upload ảnh: ${uploadError.toString()}');
          return;
        } finally {
          setState(() => _isUploadingAvatar = false);
        }
      }

      // Gọi ProfileCubit để update
      await context.read<ProfileCubit>().updateProfile(
        userId: userId,
        fullName: fullName,
        phoneNumber: phoneNumber.isEmpty ? null : phoneNumber,
        avatarUrl: cloudinaryAvatarUrl,
      );

      // Đợi state ProfileLoaded
      await Future.delayed(const Duration(milliseconds: 500));

      // Kiểm tra state sau khi update
      final profileState = context.read<ProfileCubit>().state;

      if (profileState is ProfileError) {
        // Nếu có lỗi, hiển thị lỗi
        throw Exception(profileState.message);
      }

      if (profileState is ProfileLoaded) {
        final updatedProfile = profileState.profile;

        // Convert UserResponse → UserModel
        final userModel = UserModel(
          id: updatedProfile.id,
          email: updatedProfile.email,
          fullName: updatedProfile.fullName ?? '',
          phoneNumber: updatedProfile.phoneNumber,
          avatarUrl: updatedProfile.avatarUrl,
          provider: updatedProfile.provider,
          roles: updatedProfile.roles,
          primaryRole: updatedProfile.primaryRole,
          status: updatedProfile.status,
          userCode: updatedProfile.userCode,
          loyaltyPoints: updatedProfile.loyaltyPoints ?? 0.0,
          totalPaymentAmount: updatedProfile.totalPaymentAmount,
          addresses: [],
          favorites: [],
          createdAt:
              updatedProfile.createdAt ?? DateTime.now().toIso8601String(),
          updatedAt:
              updatedProfile.updatedAt ?? DateTime.now().toIso8601String(),
        );

        // Sync cache AuthCubit
        context.read<AuthCubit>().updateUserProfile(userModel);

        setState(() {
          _isSaving = false;
          _isEditing = false;
          _selectedImageBytes = null;
          _selectedImageName = null;
        });

        _showSuccessSnackBar('Thông tin đã được cập nhật thành công');
      } else {
        throw Exception('Lỗi không xác định');
      }
    } catch (e) {
      setState(() => _isSaving = false);
      _showErrorSnackBar('Lỗi: ${e.toString()}');
    }
  }

  void _handleCancelEdit() {
    setState(() {
      _isEditing = false;
      _selectedImageBytes = null;
      _selectedImageName = null;
    });

    // Reload lại dữ liệu ban đầu
    _loadProfile();
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AdminColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AdminColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => ChangePasswordAdminDialog(
        onSave: (currentPassword, newPassword) async {
          try {
            print('🔐 [Profile] Đổi mật khẩu...');
            print(
              '   - Current Password: ${currentPassword.substring(0, 2)}***',
            );
            print('   - New Password: ${newPassword.substring(0, 2)}***');

            // ✅ Gọi AuthCubit.updatePassword - method mới đã thêm
            // Method này sẽ:
            // 1. Validate oldPassword qua backend
            // 2. Update password nếu oldPassword đúng
            // 3. Throw exception nếu oldPassword sai
            await context.read<AuthCubit>().updatePassword(
              oldPassword: currentPassword,
              newPassword: newPassword,
            );

            print('✅ [Profile] Đổi mật khẩu thành công');
          } catch (e) {
            print('❌ [Profile] Lỗi đổi mật khẩu: $e');

            // Re-throw để dialog hiển thị error
            rethrow;
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Hồ Sơ Của Tôi',
      currentRoute: '/manage/profile',
      child: BlocListener<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded) {
            // Cập nhật controllers khi load xong
            if (!_isEditing) {
              _fullNameController.text = state.profile.fullName ?? '';
              _phoneController.text = state.profile.phoneNumber ?? '';
            }
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Điều chỉnh padding dựa trên kích thước màn hình
            final horizontalPadding = constraints.maxWidth > 768 ? 24.0 : 16.0;
            final verticalPadding = constraints.maxWidth > 768 ? 24.0 : 16.0;
            final cardSpacing = constraints.maxWidth > 768 ? 24.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: _buildResponsiveLayout(constraints.maxWidth, cardSpacing),
            );
          },
        ),
      ),
    );
  }

  Widget _buildResponsiveLayout(double width, double spacing) {
    // Kiểm tra kích thước màn hình
    final isLargeScreen = width > 1200;
    final isMediumScreen = width > 768 && width <= 1200;

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        // Kiểm tra provider - chỉ hiển thị security card nếu là 'local' (đăng nhập bằng mật khẩu)
        String? provider;
        if (state is ProfileLoaded) {
          provider = state.profile.provider;
        } else if (state is ProfileRevalidating) {
          provider = state.cachedProfile.provider;
        } else if (state is ProfileError && state.hasCachedData) {
          provider = state.cachedProfile!.provider;
        }

        final showSecurityCard = provider == 'LOCAL';

        if (isLargeScreen || isMediumScreen) {
          // Layout cho màn hình lớn và trung bình: 2 cột (hoặc 1 cột nếu không có security card)
          if (showSecurityCard) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _buildPersonalInfoCard()),
                SizedBox(width: spacing),
                Expanded(flex: 4, child: _buildSecurityCard()),
              ],
            );
          } else {
            // Chỉ hiển thị personal info card khi login bằng Google
            return _buildPersonalInfoCard();
          }
        } else {
          // Layout cho màn hình nhỏ (< 768px): 1 cột dọc
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPersonalInfoCard(),
              if (showSecurityCard) ...[
                SizedBox(height: spacing),
                _buildSecurityCard(),
              ],
            ],
          );
        }
      },
    );
  }

  // ==================== PERSONAL INFORMATION CARD ====================
  Widget _buildPersonalInfoCard() {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        // Extract profile data
        String? avatarUrl;
        String email = '';
        List<String> roles = [];

        if (state is ProfileLoaded) {
          avatarUrl = state.profile.avatarUrl;
          email = state.profile.email;
          // ✅ Convert roles từ tiếng Anh sang tiếng Việt
          roles = state.profile.roles
              .map((role) => RoleMapper.toVietnamese(role))
              .toList();
        } else if (state is ProfileRevalidating) {
          avatarUrl = state.cachedProfile.avatarUrl;
          email = state.cachedProfile.email;
          // ✅ Convert roles từ tiếng Anh sang tiếng Việt
          roles = state.cachedProfile.roles
              .map((role) => RoleMapper.toVietnamese(role))
              .toList();
        } else if (state is ProfileError && state.hasCachedData) {
          avatarUrl = state.cachedProfile!.avatarUrl;
          email = state.cachedProfile!.email;
          // ✅ Convert roles từ tiếng Anh sang tiếng Việt
          roles = state.cachedProfile!.roles
              .map((role) => RoleMapper.toVietnamese(role))
              .toList();
        }

        // Hiển thị preview ảnh đã chọn hoặc avatar hiện tại
        final avatarInitial = email.isNotEmpty ? email[0].toUpperCase() : 'A';

        return Container(
          decoration: BoxDecoration(
            color: AdminColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
            boxShadow: AdminColors.cardShadow,
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Thông tin cá nhân',
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  if (!_isEditing && state is ProfileLoaded)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => setState(() => _isEditing = true),
                      color: AdminColors.primary,
                      tooltip: 'Chỉnh sửa',
                    ),
                ],
              ),

              const SizedBox(height: 24),

              // Loading indicator
              if (state is ProfileLoading)
                const Center(child: CircularProgressIndicator()),

              // Profile content
              if (state is! ProfileLoading) ...[
                // Avatar
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AdminColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: AdminColors.cardShadow,
                        ),
                        child: _selectedImageBytes != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: Image.memory(
                                  Uint8List.fromList(_selectedImageBytes!),
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : (avatarUrl != null && avatarUrl.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(50),
                                      child: Image.network(
                                        avatarUrl,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Center(
                                                child: Text(
                                                  avatarInitial,
                                                  style: GoogleFonts.montserrat(
                                                    fontSize: 40,
                                                    fontWeight: FontWeight.bold,
                                                    color: AdminColors.white,
                                                  ),
                                                ),
                                              );
                                            },
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        avatarInitial,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 40,
                                          fontWeight: FontWeight.bold,
                                          color: AdminColors.white,
                                        ),
                                      ),
                                    )),
                      ),
                      if (_isEditing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AdminColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AdminColors.white,
                                width: 2,
                              ),
                            ),
                            child: _isUploadingAvatar
                                ? const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AdminColors.white,
                                    ),
                                  )
                                : IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.camera_alt,
                                      size: 16,
                                    ),
                                    color: AdminColors.white,
                                    onPressed: _handleUploadAvatar,
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Form với validation
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Full Name
                      _buildInfoField(
                        label: 'Họ và Tên',
                        controller: _fullNameController,
                        enabled: _isEditing,
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập họ tên';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Email (Read only)
                      _buildInfoField(
                        label: 'Email',
                        value: email,
                        enabled: false,
                        icon: Icons.email_outlined,
                        helperText: 'Email không thể thay đổi',
                      ),

                      const SizedBox(height: 16),

                      // Phone
                      _buildInfoField(
                        label: 'Số điện thoại',
                        controller: _phoneController,
                        enabled: _isEditing,
                        icon: Icons.phone_outlined,
                        helperText: 'Bắt buộc - 10-11 số, bắt đầu bằng 0',
                        validator: (value) {
                          // Bắt buộc không được để trống
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập số điện thoại';
                          }
                          // Kiểm tra format
                          final phoneRegex = RegExp(r'^0\d{9,10}$');
                          if (!phoneRegex.hasMatch(value.trim())) {
                            return 'Số điện thoại không hợp lệ (10-11 số, bắt đầu bằng 0)';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Roles (Read only)
                _buildRolesField(roles),

                const SizedBox(height: 24),

                // Action Buttons
                if (_isEditing)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSaving ? null : _handleCancelEdit,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: AdminColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Hủy',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _handleSavePersonalInfo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AdminColors.white,
                                  ),
                                )
                              : Text(
                                  'Lưu thay đổi',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AdminColors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoField({
    required String label,
    TextEditingController? controller,
    String? value,
    required bool enabled,
    required IconData icon,
    String? helperText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? value : null,
          enabled: enabled,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AdminColors.textSecondary),
            filled: true,
            fillColor: enabled ? AdminColors.white : AdminColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.primary, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            helperText: helperText,
            helperStyle: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textHint,
            ),
          ),
          style: GoogleFonts.montserrat(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildRolesField(List<String> roles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vai trò',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: roles.map((role) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AdminColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.primary.withOpacity(0.3)),
              ),
              child: Text(
                role,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.primary,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
        Text(
          'Chỉ Admin mới có thể thay đổi vai trò',
          style: GoogleFonts.montserrat(
            fontSize: 11,
            color: AdminColors.textHint,
          ),
        ),
      ],
    );
  }

  // ==================== SECURITY CARD ====================
  Widget _buildSecurityCard() {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: AdminColors.cardShadow,
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Bảo mật',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AdminColors.textPrimary,
            ),
          ),

          const SizedBox(height: 24),

          // Change Password Section
          _buildSecurityItem(
            icon: Icons.lock_outline,
            iconColor: AdminColors.warning,
            iconBgColor: AdminColors.warning.withOpacity(0.1),
            title: 'Đổi mật khẩu',
            description: 'Cập nhật mật khẩu của bạn để bảo vệ tài khoản',
            buttonText: 'Đổi mật khẩu',
            onTap: _showChangePasswordDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String description,
    required String buttonText,
    required VoidCallback onTap,
    bool isDisabled = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Nếu card nhỏ hơn 400px, stack button xuống dưới
        final isCompact = constraints.maxWidth < 400;

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            color: AdminColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Button full width
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: isDisabled ? null : onTap,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    side: BorderSide(
                      color: isDisabled
                          ? AdminColors.disabled
                          : AdminColors.primary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    buttonText,
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDisabled
                          ? AdminColors.disabled
                          : AdminColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        // Layout bình thường cho màn hình rộng
        return Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Button
            OutlinedButton(
              onPressed: isDisabled ? null : onTap,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                side: BorderSide(
                  color: isDisabled
                      ? AdminColors.disabled
                      : AdminColors.primary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDisabled
                      ? AdminColors.disabled
                      : AdminColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
