// lib/features/13_account/Profile/form_setting.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/setting_section_card.dart';
import 'widgets/edit_name_dialog.dart';
import 'widgets/edit_phone_dialog.dart';
import 'widgets/change_password_dialog.dart';
import 'widgets/payment_method_dialog.dart';
import 'widgets/bank_account_dialog.dart';
import 'widgets/address_list_dialog.dart';
import 'models/address_model.dart';
import 'services/avatar_picker_service.dart';
import 'cubit/user_profile_cubit.dart';
import 'cubit/user_profile_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/11_footer/Footer.dart';

class FormSetting extends StatefulWidget {
  const FormSetting({Key? key}) : super(key: key);

  @override
  State<FormSetting> createState() => _FormSettingState();
}

class _FormSettingState extends State<FormSetting> {
  final AvatarPickerService _avatarPickerService = AvatarPickerService();
  final ScrollController _scrollController = ScrollController();
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);

    // ✅ Load user từ AuthCubit cache vào UserProfileCubit
    _loadUserFromAuth();
  }

  /// Load user từ AuthCubit (đã có cache sau khi login)
  Future<void> _loadUserFromAuth() async {
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        final user = authState.user;
        print('✅ [FormSetting] Loading user from AuthCubit: ${user.fullName}');
        context.read<UserProfileCubit>().loadUserProfile(user);
      } else {
        print('⚠️ [FormSetting] User not authenticated');
      }
    } catch (e) {
      print('❌ [FormSetting] Error loading user: $e');
    }
  }

  void _onScrollResetSignal() {
    // Reset scroll khi signal phát
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _scrollController.dispose();
    super.dispose();
  }

  // ... (Tất cả các hàm handle... của bạn giữ nguyên) ...
  /// ✅ Handle avatar edit - Upload to Cloudinary → Update user
  Future<void> _handleEditAvatar() async {
    print('📸 [FormSetting] _handleEditAvatar called');

    // ✅ BỎ DIALOG: Chọn ảnh từ thư viện trực tiếp
    final file = await _avatarPickerService.pickImageFromGallery();
    print('📸 [FormSetting] Selected file: ${file?.path ?? "null"}');

    if (file != null && mounted) {
      // ✅ NEW FLOW: Upload trực tiếp lên Cloudinary
      // UserProfileCubit sẽ:
      // 1. Show uploading state (with local file preview)
      // 2. Upload to Cloudinary → Get URL
      // 3. Update user via API
      // 4. Sync to AuthCubit
      // 5. Broadcast changes
      print('📸 [FormSetting] Starting upload to Cloudinary...');

      // Show local preview immediately via updateAvatarLocal
      context.read<UserProfileCubit>().updateAvatarLocal(file);

      try {
        await context.read<UserProfileCubit>().uploadAvatar(file);
        print('✅ [FormSetting] Avatar upload completed successfully');

        // Show success message
        if (mounted) {
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(
          //     content: Text('Cập nhật ảnh đại diện thành công!'),
          //     backgroundColor: Colors.green,
          //     duration: Duration(seconds: 2),
          //   ),
          // );
        }
      } catch (e) {
        print('❌ [FormSetting] Avatar upload failed: $e');

        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } else {
      print('⚠️ [FormSetting] File is null or widget unmounted');
    }
  }

  Future<void> _handleEditName(String currentName) async {
    print('✏️ [FormSetting] _handleEditName called with: $currentName');

    // Hiển thị dialog
    await showDialog(
      context: context,
      builder: (context) => EditNameDialog(
        currentName: currentName,
        onSave: (newName) async {
          print('✏️ [FormSetting] Saving new name: $newName');

          // Cập nhật tên trong cubit
          await context.read<UserProfileCubit>().updateDisplayName(newName);
          print('✏️ [FormSetting] Display name updated');
        },
      ),
    );
  }

  Future<void> _handleEditPhone(String? currentPhone) async {
    print('📱 [FormSetting] _handleEditPhone called with: $currentPhone');

    // Hiển thị dialog
    await showDialog(
      context: context,
      builder: (context) => EditPhoneDialog(
        currentPhone: currentPhone,
        onSave: (newPhone) async {
          print('📱 [FormSetting] Saving new phone: $newPhone');

          // Cập nhật số điện thoại trong cubit
          await context.read<UserProfileCubit>().updatePhoneNumber(newPhone);
          print('📱 [FormSetting] Phone number updated');
        },
      ),
    );
  }

  Future<void> _handleChangePassword() async {
    print('🔒 [FormSetting] _handleChangePassword called');

    // Hiển thị dialog
    await showDialog(
      context: context,
      builder: (context) => ChangePasswordDialog(
        onSave: (oldPassword, newPassword) async {
          print('🔒 [FormSetting] Changing password');

          // Gọi API để thay đổi mật khẩu
          await context.read<UserProfileCubit>().updatePassword(
            oldPassword,
            newPassword,
          );
          print('🔒 [FormSetting] Password changed successfully');
        },
      ),
    );
  }

  /// ✅ Show payment method dialog (tự load và update qua UserProfileCubit)
  Future<void> _handlePaymentMethod() async {
    print('💳 [FormSetting] Opening payment method dialog');

    // Hiển thị dialog - tự động load từ UserProfileCubit
    await showDialog(
      context: context,
      builder: (context) => const PaymentMethodDialog(),
    );

    print('💳 [FormSetting] Payment method dialog closed');
  }

  /// ✅ Show bank account dialog (tự load và update qua UserProfileCubit)
  Future<void> _handleBankAccount() async {
    print('🏦 [FormSetting] Opening bank account dialog');

    // Hiển thị dialog - tự động load từ UserProfileCubit
    await showDialog(
      context: context,
      builder: (context) => const BankAccountDialog(),
    );

    print('🏦 [FormSetting] Bank account dialog closed');
  }

  /// ✅ Show address book dialog - Pattern: FormSetting → UserProfileCubit → AuthCubit (cache) + API
  ///
  /// Flow giống avatar upload:
  /// 1. Load addresses từ UserProfileCubit (call API)
  /// 2. Show AddressListDialog với callbacks
  /// 3. Callbacks gọi UserProfileCubit methods (create/update/delete/setDefault)
  /// 4. UserProfileCubit tương tác với API và có thể update AuthCubit cache nếu cần
  Future<void> _handleAddressBook() async {
    print('📍 [FormSetting] _handleAddressBook called');

    try {
      // ✅ Load addresses từ UserProfileCubit (tương tác với API)
      final userProfileCubit = context.read<UserProfileCubit>();
      final addressesData = await userProfileCubit.loadUserAddresses();

      print('📍 [FormSetting] Loaded ${addressesData.length} addresses');

      // Convert List<dynamic> → List<Address>
      final List<Address> addresses = addressesData.map((data) {
        return Address.fromAddressResponse(data);
      }).toList();

      if (!mounted) return;

      // Hiển thị dialog với callbacks - wrap với BlocProvider để AddAddressDialog có thể access
      await showDialog(
        context: context,
        builder: (dialogContext) => BlocProvider.value(
          value: userProfileCubit,
          child: AddressListDialog(
            addresses: addresses,
            onSetDefault: (address) async {
              print('📍 [FormSetting] Set default: ${address.id}');
              await userProfileCubit.setDefaultAddress(address.id);
            },
            onDelete: (addressId) async {
              print('📍 [FormSetting] Delete: $addressId');
              await userProfileCubit.deleteUserAddress(addressId);
            },
            onUpdate: (address) async {
              print('📍 [FormSetting] Update: ${address.id}');
              // Update sẽ được gọi từ AddAddressDialog
            },
            onAdd: (address) async {
              print('📍 [FormSetting] Add new address');
              // Add sẽ được gọi từ AddAddressDialog
            },
          ),
        ),
      );
    } catch (e) {
      print('❌ [FormSetting] Error loading addresses: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải danh sách địa chỉ: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      // SỬA ĐỔI: Bọc bằng LayoutBuilder để thêm padding desktop
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 1160;

          // Đây là nội dung chính (trước đây là child của SingleChildScrollView)
          final mainContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SỬA ĐỔI: Thêm SizedBox 16px
              const SizedBox(height: 16),
              // Header với title
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 0),
                child: const Text(
                  'Thiết lập',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Profile header card - Lắng nghe UserProfileCubit
              BlocBuilder<UserProfileCubit, UserProfileState>(
                // ✅ CHỈ REBUILD KHI CÓ DỮ LIỆU MỚI và KHÔNG phải thay đổi avatar
                // Avatar được handle riêng bởi UnifiedUserAvatarWidget
                buildWhen: (previous, current) {
                  // Luôn rebuild nếu chuyển từ non-loaded sang loaded
                  if (previous is! UserProfileLoaded &&
                      current is UserProfileLoaded) {
                    return true;
                  }
                  // Không rebuild khi đang upload avatar (UserProfileUploading)
                  if (current is UserProfileUploading) {
                    return false;
                  }
                  // Chỉ rebuild khi các field khác avatar thay đổi
                  if (previous is UserProfileLoaded &&
                      current is UserProfileLoaded) {
                    return previous.user.fullName != current.user.fullName ||
                        previous.user.phoneNumber != current.user.phoneNumber ||
                        previous.user.email != current.user.email ||
                        previous.user.userCode != current.user.userCode;
                  }
                  return false;
                },
                builder: (context, profileState) {
                  if (profileState is UserProfileLoaded) {
                    final user = profileState.user;
                    return RepaintBoundary(
                      child: ProfileHeaderCard(
                        displayName: user.fullName,
                        userId: user.userCode
                            ?.toString(), // ✅ userCode thay vì UUID
                        phoneNumber: user.phoneNumber,
                        email: user.email,
                        isPhoneVerified:
                            user.phoneNumber != null &&
                            user.phoneNumber!.isNotEmpty,
                        isEmailVerified: true,
                        // ✅ REMOVED: avatarUrl, avatarFile (handled by UnifiedUserAvatarWidget via UserProfileCubit)
                        onEditAvatar: _handleEditAvatar,
                        onEditName: () => _handleEditName(user.fullName),
                        onVerifyPhone: () => _handleEditPhone(user.phoneNumber),
                        onEditEmail:
                            null, // ✅ BỎ CALLBACK - Email không được sửa
                      ),
                    );
                  }

                  // Skeleton loading khi chưa load
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Skeleton avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(width: 32),
                        // Skeleton text
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 20,
                                width: 150,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Container(
                                height: 16,
                                width: 100,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Container(
                                height: 16,
                                width: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Settings sections - 2 cards responsive
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth;
                    final canFitTwoCards = cardWidth > 650;

                    if (canFitTwoCards) {
                      // Desktop/Tablet: 2 cards trên cùng hàng, 2 cards dưới
                      return Column(
                        children: [
                          // Hàng 1: Sổ địa chỉ + Thay đổi mật khẩu (ẩn nếu Google)
                          BlocBuilder<UserProfileCubit, UserProfileState>(
                            buildWhen: (previous, current) =>
                                current is UserProfileLoaded,
                            builder: (context, profileState) {
                              // ✅ Ẩn "Thay đổi mật khẩu" nếu user đăng nhập bằng Google
                              final isGoogleUser =
                                  profileState is UserProfileLoaded &&
                                  profileState.user.provider.toUpperCase() ==
                                      'GOOGLE';

                              return Row(
                                children: [
                                  Expanded(
                                    child: RepaintBoundary(
                                      child: SettingSectionCard(
                                        icon: Icons.location_on_outlined,
                                        title: 'Sổ địa chỉ',
                                        actionText: 'Xem thêm',
                                        onTap: _handleAddressBook,
                                      ),
                                    ),
                                  ),
                                  // ✅ Chỉ hiện nếu KHÔNG phải Google user
                                  if (!isGoogleUser) ...[
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: RepaintBoundary(
                                        child: SettingSectionCard(
                                          icon: Icons.lock_outline,
                                          title: 'Thay đổi mật khẩu',
                                          actionText: 'Xem thêm',
                                          onTap: _handleChangePassword,
                                        ),
                                      ),
                                    ),
                                  ],
                                  // ✅ Nếu là Google user, mở rộng Sổ địa chỉ
                                  if (isGoogleUser)
                                    const Expanded(child: SizedBox.shrink()),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          // Hàng 2: Phương thức thanh toán + Tài khoản ngân hàng
                          Row(
                            children: [
                              Expanded(
                                child: RepaintBoundary(
                                  child: SettingSectionCard(
                                    icon: Icons.payment_outlined,
                                    title: 'Phương thức thanh toán',
                                    actionText: 'Xem thêm',
                                    onTap: () => _handlePaymentMethod(),
                                  ),
                                ),
                              ),
                              // const SizedBox(width: 16),
                              // Expanded(
                              //   child: RepaintBoundary(
                              //     child: SettingSectionCard(
                              //       icon: Icons.account_balance_outlined,
                              //       title: 'Tài khoản ngân hàng',
                              //       actionText: 'Xem thêm',
                              //       onTap: () => _handleBankAccount(),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ],
                      );
                    } else {
                      // Mobile: cards xếp dọc (ẩn Thay đổi mật khẩu nếu Google)
                      return BlocBuilder<UserProfileCubit, UserProfileState>(
                        buildWhen: (previous, current) =>
                            current is UserProfileLoaded,
                        builder: (context, profileState) {
                          // ✅ Ẩn "Thay đổi mật khẩu" nếu user đăng nhập bằng Google
                          final isGoogleUser =
                              profileState is UserProfileLoaded &&
                              profileState.user.provider.toUpperCase() ==
                                  'GOOGLE';

                          return Column(
                            children: [
                              RepaintBoundary(
                                child: SettingSectionCard(
                                  icon: Icons.location_on_outlined,
                                  title: 'Sổ địa chỉ',
                                  actionText: 'Xem thêm',
                                  onTap: _handleAddressBook,
                                ),
                              ),
                              // ✅ Chỉ hiện nếu KHÔNG phải Google user
                              if (!isGoogleUser) ...[
                                const SizedBox(height: 16),
                                RepaintBoundary(
                                  child: SettingSectionCard(
                                    icon: Icons.lock_outline,
                                    title: 'Thay đổi mật khẩu',
                                    actionText: 'Xem thêm',
                                    onTap: _handleChangePassword,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              RepaintBoundary(
                                child: SettingSectionCard(
                                  icon: Icons.payment_outlined,
                                  title: 'Phương thức thanh toán',
                                  actionText: 'Xem thêm',
                                  onTap: () => _handlePaymentMethod(),
                                ),
                              ),
                              // const SizedBox(height: 16),
                              // RepaintBoundary(
                              //   child: SettingSectionCard(
                              //     icon: Icons.account_balance_outlined,
                              //     title: 'Tài khoản ngân hàng',
                              //     actionText: 'Xem thêm',
                              //     onTap: () => _handleBankAccount(),
                              //   ),
                              // ),
                            ],
                          );
                        },
                      );
                    }
                  },
                ),
              ),

              const SizedBox(height: 32),
              const Footer(),
            ],
          );

          // SỬA ĐỔI: Áp dụng logic Row/SizedBox cho desktop
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: mainContent),
              if (isDesktop) const SizedBox(width: 60),
            ],
          );
        },
      ),
    );
  }
}
