import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_state.dart';
import 'package:green_connect/features/13_account/Profile/widgets/profile_header_card.dart';
import 'package:green_connect/features/13_account/Profile/widgets/setting_section_card.dart';
import 'package:green_connect/features/13_account/Profile/widgets/edit_name_dialog.dart';
import 'package:green_connect/features/13_account/Profile/widgets/edit_phone_dialog.dart';
import 'package:green_connect/features/13_account/Profile/widgets/change_password_dialog.dart';
import 'package:green_connect/features/13_account/Profile/widgets/payment_method_dialog.dart';
import 'package:green_connect/features/13_account/Profile/widgets/bank_account_dialog.dart';
import 'package:green_connect/features/13_account/Profile/widgets/address_list_dialog.dart';
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/features/13_account/Profile/services/avatar_picker_service.dart';

class SettingMobile extends StatelessWidget {
  const SettingMobile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const _SettingMobileView();
  }
}

class _SettingMobileView extends StatefulWidget {
  const _SettingMobileView({Key? key}) : super(key: key);

  @override
  State<_SettingMobileView> createState() => _SettingMobileViewState();
}

class _SettingMobileViewState extends State<_SettingMobileView> {
  final AvatarPickerService _avatarPickerService = AvatarPickerService();
  final ScrollController _scrollController = ScrollController();

  /// ✅ Handle avatar edit - Upload to Cloudinary → Update user (Web pattern)
  Future<void> _handleEditAvatar() async {
    // Chọn ảnh từ thư viện
    final file = await _avatarPickerService.pickImageFromGallery();

    if (file != null && mounted) {
      // Show local preview immediately (optimistic UI)
      context.read<UserProfileCubit>().updateAvatarLocal(file);

      try {
        // Upload to Cloudinary and update user profile
        await context.read<UserProfileCubit>().uploadAvatar(file);

        // Success - UserProfileCubit đã emit state mới, UI tự động update
        if (mounted) {
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(
          //     content: Text('Cập nhật ảnh đại diện thành công'),
          //     backgroundColor: Colors.green,
          //     duration: Duration(seconds: 2),
          //   ),
          // );
        }
      } catch (e) {
        // Error - revert to old avatar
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
    }
  }

  Future<void> _handleEditName(String currentName) async {
    await showDialog(
      context: context,
      builder: (context) => EditNameDialog(
        currentName: currentName,
        onSave: (newName) async {
          await context.read<UserProfileCubit>().updateDisplayName(newName);
        },
      ),
    );
  }

  Future<void> _handleEditPhone(String? currentPhone) async {
    await showDialog(
      context: context,
      builder: (context) => EditPhoneDialog(
        currentPhone: currentPhone,
        onSave: (newPhone) async {
          await context.read<UserProfileCubit>().updatePhoneNumber(newPhone);
        },
      ),
    );
  }

  Future<void> _handleChangePassword() async {
    await showDialog(
      context: context,
      builder: (context) => ChangePasswordDialog(
        onSave: (currentPassword, newPassword) async {
          // ✅ Gọi API để thay đổi mật khẩu (giống web pattern)
          await context.read<UserProfileCubit>().updatePassword(
            currentPassword,
            newPassword,
          );
        },
      ),
    );
  }

  /// ✅ Show payment method dialog (tự load và update qua UserProfileCubit)
  Future<void> _handlePaymentMethod() async {
    await showDialog(
      context: context,
      builder: (context) => const PaymentMethodDialog(),
    );
  }

  /// ✅ Show bank account dialog (tự load và update qua UserProfileCubit)
  Future<void> _handleBankAccount() async {
    await showDialog(
      context: context,
      builder: (context) => const BankAccountDialog(),
    );
  }

  /// ✅ Load addresses từ API và show dialog (giống web pattern)
  Future<void> _handleAddressBook() async {
    // ✅ Show skeleton loading dialog ngay lập tức (modern UX)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header skeleton
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 24,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Address card skeletons
              ...List.generate(
                3,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name skeleton
                        Container(
                          height: 16,
                          width: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Phone skeleton
                        Container(
                          height: 14,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Address skeleton
                        Container(
                          height: 14,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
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

    try {
      // ✅ Load addresses từ UserProfileCubit (call API thật)
      final userProfileCubit = context.read<UserProfileCubit>();
      final addressesData = await userProfileCubit.loadUserAddresses();

      // Convert List<dynamic> → List<Address>
      final List<Address> addresses = addressesData.map((data) {
        return Address.fromAddressResponse(data);
      }).toList();

      if (!mounted) return;

      // ✅ Close skeleton loading dialog
      Navigator.of(context).pop();

      // ✅ Show address list dialog với callbacks gọi API thật (giống web)
      // Wrap với BlocProvider để AddAddressDialog có thể access UserProfileCubit
      await showDialog(
        context: context,
        builder: (dialogContext) => BlocProvider.value(
          value: userProfileCubit,
          child: AddressListDialog(
            addresses: addresses,
            onSetDefault: (address) async {
              // ✅ Gọi API set default address
              await userProfileCubit.setDefaultAddress(address.id);
            },
            onDelete: (addressId) async {
              // ✅ Gọi API delete address
              await userProfileCubit.deleteUserAddress(addressId);
            },
            onUpdate: (address) async {
              // ✅ Update được gọi từ AddAddressDialog
            },
            onAdd: (address) async {
              // ✅ Add được gọi từ AddAddressDialog
            },
          ),
        ),
      );
    } catch (e) {
      // ✅ Close skeleton loading dialog nếu có lỗi
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      // ✅ Show error message nếu load addresses thất bại
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải danh sách địa chỉ: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  //
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //const SizedBox(height: 16),

            // Header title
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
            //   child: const Text(
            //     'Thiết lập',
            //     style: TextStyle(
            //       fontSize: 24,
            //       fontWeight: FontWeight.bold,
            //       fontFamily: 'Montserrat',
            //       color: Colors.black87,
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 16),

            // Profile header card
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
                print(
                  '🎨 [SettingMobile] BlocBuilder rebuild - state: ${profileState.runtimeType}',
                );
                if (profileState is UserProfileLoaded) {
                  final user = profileState.user;
                  print(
                    '📝 [SettingMobile] User data: name=${user.fullName}, phone=${user.phoneNumber}, avatar=${user.avatarUrl}',
                  );
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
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
                        onEditEmail: null,
                      ),
                    ),
                  );
                }

                // Skeleton loading for Initial, Loading, and Error states
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(width: 32),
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
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Settings sections - stacked for mobile
            // ✅ CRITICAL: Dùng BlocSelector để chỉ rebuild khi provider thay đổi
            BlocSelector<UserProfileCubit, UserProfileState, bool>(
              selector: (state) {
                if (state is UserProfileLoaded) {
                  return state.user.provider?.toUpperCase() == 'GOOGLE';
                } else if (state is UserProfileUploading) {
                  return state.user.provider?.toUpperCase() == 'GOOGLE';
                }
                return false;
              },
              builder: (context, isGoogleAccount) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      // Sổ địa chỉ
                      SettingSectionCard(
                        icon: Icons.location_on_outlined,
                        title: 'Sổ địa chỉ',
                        actionText: 'Xem thêm',
                        onTap: _handleAddressBook,
                      ),
                      const SizedBox(height: 12),

                      // ✅ CHỈ hiển thị "Thay đổi mật khẩu" nếu KHÔNG phải Google account
                      if (!isGoogleAccount) ...[
                        SettingSectionCard(
                          icon: Icons.lock_outline,
                          title: 'Thay đổi mật khẩu',
                          actionText: 'Xem thêm',
                          onTap: _handleChangePassword,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Phương thức thanh toán
                      SettingSectionCard(
                        icon: Icons.payment_outlined,
                        title: 'Phương thức thanh toán',
                        actionText: 'Xem thêm',
                        onTap: () => _handlePaymentMethod(),
                      ),
                      // // Tài khoản ngân hàng
                      // SettingSectionCard(
                      //   icon: Icons.account_balance_outlined,
                      //   title: 'Tài khoản ngân hàng',
                      //   actionText: 'Xem thêm',
                      //   onTap: () => _handleBankAccount(),
                      // ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // kf kdf
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Thiết lập',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1951D2),
          fontFamily: 'Montserrat',
        ),
      ),
      centerTitle: true,
    );
  }
}
