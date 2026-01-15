import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart'; // ✅ Import AuthState
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart'; // ✅ Import Cloudinary
import 'package:image_picker/image_picker.dart';
import 'user_profile_state.dart';

/// Cubit quản lý user profile (avatar, display name, email, phone)
///
/// 🎯 Architecture Pattern: Facade/Adapter
/// - Dùng AuthCubit làm single source of truth cho user data
/// - Broadcast changes qua UserProfileState để UI listen
/// - Tránh xung đột: UI chỉ cần listen UserProfileCubit, không cần đổi code
class UserProfileCubit extends Cubit<UserProfileState> {
  final AuthRepository _authRepository;
  final AuthCubit? _authCubit; // ✅ Single source of truth

  UserProfileCubit({
    required AuthRepository authRepository,
    AuthCubit? authCubit,
  }) : _authRepository = authRepository,
       _authCubit = authCubit,
       super(const UserProfileInitial());

  /// ✅ Load user profile TỪ AuthCubit (single source of truth)
  void loadUserProfile(UserModel user) {
    print(
      '🟢 [UserProfileCubit] loadUserProfile called for user: ${user.fullName}',
    );

    // Broadcast qua UserProfileState để UI listen
    emit(UserProfileLoaded(user: user, localAvatarFile: null));
    print('🟢 [UserProfileCubit] State emitted: UserProfileLoaded');
  }

  /// ✅ Lấy user data TỪ AuthCubit (thay vì từ local state)
  UserModel? getCurrentUser() {
    if (_authCubit?.state is AuthAuthenticated) {
      return (_authCubit!.state as AuthAuthenticated).user;
    }

    // Fallback: nếu không có AuthCubit, dùng local state
    if (state is UserProfileLoaded) {
      return (state as UserProfileLoaded).user;
    }

    return null;
  }

  /// Update avatar locally (chưa upload server)
  void updateAvatarLocal(XFile avatarFile) {
    print(
      '🔵 [UserProfileCubit] updateAvatarLocal called with: ${avatarFile.path}',
    );
    print('🔵 [UserProfileCubit] Current state: ${state.runtimeType}');

    if (state is UserProfileLoaded) {
      final currentState = state as UserProfileLoaded;
      final newState = currentState.copyWith(localAvatarFile: avatarFile);
      print(
        '🔵 [UserProfileCubit] Emitting new state with localAvatarFile: ${newState.localAvatarFile?.path}',
      );
      emit(newState);
    } else {
      print(
        '⚠️ [UserProfileCubit] State is NOT UserProfileLoaded, cannot update avatar',
      );
    }
  }

  /// ✅ Upload avatar lên Cloudinary → Update user → Sync AuthCubit → Broadcast
  ///
  /// Flow:
  /// 1. Upload XFile → Cloudinary → Get URL
  /// 2. Update user.avatarUrl qua API
  /// 3. Sync updated user vào AuthCubit (single source of truth)
  /// 4. Broadcast changes qua UserProfileState
  Future<void> uploadAvatar(XFile avatarFile) async {
    // ✅ Lấy user từ AuthCubit (single source of truth)
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] uploadAvatar: No user found');
      return;
    }

    final userId = currentUser.id;

    print('☁️ [UserProfileCubit] Starting avatar upload for user: $userId');
    emit(UserProfileUploading(currentUser, avatarFile));

    try {
      // ✅ BƯỚC 1: Upload lên Cloudinary → Get URL
      print('☁️ [UserProfileCubit] Step 1: Uploading to Cloudinary...');
      final cloudinary = CloudinaryService();

      // Read bytes from XFile
      final bytes = await avatarFile.readAsBytes();

      // Upload to Cloudinary (folder: avatars)
      final avatarUrl = await cloudinary.uploadImageFromBytes(
        bytes,
        filename:
            'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        folder: 'avatars',
      );

      print('✅ [UserProfileCubit] Cloudinary URL: $avatarUrl');

      // ✅ BƯỚC 2: Update user với avatar URL mới qua API
      print('🔄 [UserProfileCubit] Step 2: Updating user profile via API...');
      print('📡 [UserProfileCubit] userId: $userId, avatarUrl: $avatarUrl');

      final request = UpdateUserRequest.updateAvatar(avatarUrl);

      final responseData = await _authRepository.updateUserProfile(
        userId,
        request,
      );

      print('📡 [UserProfileCubit] API Response: $responseData');

      // ✅ responseData ĐÃ là Map<String, dynamic> của user rồi (không có key 'user')
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );
      print('✅ [UserProfileCubit] User profile updated successfully');

      // ✅ BƯỚC 3: Sync vào AuthCubit (single source of truth)
      print('🔄 [UserProfileCubit] Step 3: Syncing to AuthCubit...');
      _authCubit?.updateUserProfile(updatedUser);

      // ✅ BƯỚC 4: Broadcast changes qua UserProfileState
      print('📢 [UserProfileCubit] Step 4: Broadcasting changes...');
      emit(UserProfileUploadSuccess(updatedUser, avatarFile));

      // Quay về loaded state
      emit(UserProfileLoaded(user: updatedUser, localAvatarFile: null));

      print('✅ [UserProfileCubit] Avatar upload flow completed!');
    } catch (e) {
      print('❌ [UserProfileCubit] Avatar upload failed: $e');

      emit(UserProfileUploadFailure(currentUser, avatarFile, e.toString()));

      // Quay về loaded state với file local (để user thấy ảnh vẫn còn)
      emit(UserProfileLoaded(user: currentUser, localAvatarFile: avatarFile));
    }
  }

  /// ✅ Update display name - Dùng AuthCubit làm source of truth
  Future<void> updateDisplayName(String newName) async {
    // ✅ Lấy user từ AuthCubit (single source of truth)
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('⚠️ [UserProfileCubit] Cannot update - no user found');
      return;
    }

    final userId = currentUser.id;

    try {
      print(
        '🔄 [UserProfileCubit] Updating display name to: $newName for user: $userId',
      );

      // 1️⃣ Gọi API update profile
      final request = UpdateUserRequest.updateFullName(newName);
      final responseData = await _authRepository.updateUserProfile(
        userId,
        request,
      );

      // 2️⃣ Parse UserModel từ response
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );

      print('✅ [UserProfileCubit] Display name updated successfully');

      // 3️⃣ Lưu vào AuthCubit (single source of truth)
      _authCubit?.updateUserProfile(updatedUser);

      // 4️⃣ Broadcast change qua UserProfileState (để UI listen)
      emit(UserProfileLoaded(user: updatedUser, localAvatarFile: null));
    } catch (e) {
      print('❌ [UserProfileCubit] Error updating name: $e');
      rethrow; // Throw để dialog hiển thị error
    }
  }

  /// Update email
  Future<void> updateEmail(String newEmail) async {
    if (state is! UserProfileLoaded) return;

    final currentState = state as UserProfileLoaded;

    try {
      // TODO: Call API to update email
      await Future.delayed(const Duration(milliseconds: 500));

      final updatedUser = currentState.user.copyWith(email: newEmail);

      emit(currentState.copyWith(user: updatedUser));
    } catch (e) {
      // Handle error
      print('Error updating email: $e');
    }
  }

  /// ✅ Update phone number - Dùng AuthCubit làm source of truth
  Future<void> updatePhoneNumber(String newPhone) async {
    // ✅ Lấy user từ AuthCubit
    final currentUser = getCurrentUser();
    if (currentUser == null) return;

    final userId = currentUser.id;

    try {
      print(
        '🔄 [UserProfileCubit] Updating phone number to: $newPhone for user: $userId',
      );

      // 1️⃣ Gọi API update profile
      final request = UpdateUserRequest.updatePhoneNumber(newPhone);
      final responseData = await _authRepository.updateUserProfile(
        userId,
        request,
      );

      // 2️⃣ Parse UserModel từ response
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );

      print('✅ [UserProfileCubit] Phone number updated successfully');

      // 3️⃣ Lưu vào AuthCubit (single source of truth)
      _authCubit?.updateUserProfile(updatedUser);

      // 4️⃣ Broadcast change qua UserProfileState
      emit(UserProfileLoaded(user: updatedUser, localAvatarFile: null));
    } catch (e) {
      print('❌ [UserProfileCubit] Error updating phone: $e');
      rethrow;
    }
  }

  /// ✅ Update password - Dùng AuthCubit làm source of truth
  Future<void> updatePassword(String oldPassword, String newPassword) async {
    // ✅ Lấy user từ AuthCubit
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] updatePassword: No user found');
      throw Exception('Vui lòng đăng nhập lại');
    }

    // ✅ Kiểm tra nếu user đăng nhập bằng Google thì không cho đổi mật khẩu
    if (currentUser.provider.toUpperCase() == 'GOOGLE') {
      print(
        '❌ [UserProfileCubit] updatePassword: Google user cannot change password',
      );
      throw Exception('Tài khoản đăng nhập bằng Google không thể đổi mật khẩu');
    }

    final userId = currentUser.id;

    try {
      print('🔄 [UserProfileCubit] Updating password for user: $userId');
      print('   - Provider: ${currentUser.provider}');

      // 1️⃣ Gọi API update profile (với oldPassword validation)
      final request = UpdateUserRequest.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      print('📡 [UserProfileCubit] Sending password change request...');
      final responseData = await _authRepository.updateUserProfile(
        userId,
        request,
      );

      // 2️⃣ Parse UserModel từ response
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );

      print('✅ [UserProfileCubit] Password updated successfully');

      // 3️⃣ Lưu vào AuthCubit (single source of truth)
      _authCubit?.updateUserProfile(updatedUser);

      // 4️⃣ Broadcast change qua UserProfileState
      emit(UserProfileLoaded(user: updatedUser, localAvatarFile: null));
    } catch (e) {
      print('❌ [UserProfileCubit] Error updating password: $e');

      // Parse error message để hiển thị đẹp hơn
      String errorMsg = e.toString();
      if (errorMsg.contains('oldPassword') ||
          errorMsg.contains('mật khẩu cũ') ||
          errorMsg.contains('current password')) {
        throw Exception('Mật khẩu hiện tại không đúng');
      } else if (errorMsg.contains('password') && errorMsg.contains('8')) {
        throw Exception('Mật khẩu mới phải có ít nhất 8 ký tự');
      }

      rethrow;
    }
  }

  /// ✅ Update payment method - Dùng AuthCubit làm source of truth
  Future<void> updatePaymentMethod(String paymentMethod) async {
    // ✅ Lấy user từ AuthCubit
    final currentUser = getCurrentUser();
    if (currentUser == null) return;

    final userId = currentUser.id;

    try {
      print(
        '🔄 [UserProfileCubit] Updating payment method to: $paymentMethod for user: $userId',
      );

      // 1️⃣ Gọi API update profile
      final request = UpdateUserRequest.updatePaymentMethod(paymentMethod);
      final responseData = await _authRepository.updateUserProfile(
        userId,
        request,
      );

      // 2️⃣ Parse UserModel từ response
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );

      print('✅ [UserProfileCubit] Payment method updated successfully');

      // 3️⃣ Lưu vào AuthCubit (single source of truth)
      _authCubit?.updateUserProfile(updatedUser);

      // 4️⃣ Broadcast change qua UserProfileState
      emit(UserProfileLoaded(user: updatedUser, localAvatarFile: null));
    } catch (e) {
      print('❌ [UserProfileCubit] Error updating payment method: $e');
      rethrow;
    }
  }

  /// ✅ Update bank account info - Dùng AuthCubit làm source of truth
  Future<void> updateBankAccount({
    String? nameAccountBank,
    String? nameBank,
    int? accountNumberBank,
    String? nameBankCode,
  }) async {
    // ✅ Lấy user từ AuthCubit
    final currentUser = getCurrentUser();
    if (currentUser == null) return;

    final userId = currentUser.id;

    try {
      print(
        '🔄 [UserProfileCubit] Updating bank account info for user: $userId',
      );
      print('   - Account Holder: $nameAccountBank');
      print('   - Bank Name: $nameBank');
      print('   - Account Number: $accountNumberBank');
      print('   - Bank Code: $nameBankCode');

      // 1️⃣ Gọi API update profile với thông tin ngân hàng
      final request = UpdateUserRequest.updateBankInfo(
        nameAccountBank: nameAccountBank,
        nameBank: nameBank,
        accountNumberBank: accountNumberBank?.toString(),
        nameBankCode: nameBankCode,
      );

      final responseData = await _authRepository.updateUserProfile(
        userId,
        request,
      );

      print('📥 [UserProfileCubit] Response from backend:');
      print('   Raw data: $responseData');

      // 2️⃣ Parse UserModel từ response
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );

      print('✅ [UserProfileCubit] Bank account info updated successfully');
      print('   - Account Holder: ${updatedUser.nameAccountBank}');
      print('   - Bank Name: ${updatedUser.nameBank}');
      print('   - Account Number: ${updatedUser.accountNumberBank}');
      print('   - Bank Code: ${updatedUser.nameBankCode}');

      // 3️⃣ Lưu vào AuthCubit (single source of truth)
      _authCubit?.updateUserProfile(updatedUser);

      // 4️⃣ Broadcast change qua UserProfileState
      emit(UserProfileLoaded(user: updatedUser, localAvatarFile: null));
    } catch (e) {
      print('❌ [UserProfileCubit] Error updating bank account: $e');
      rethrow;
    }
  }

  /// Clear local avatar
  void clearLocalAvatar() {
    if (state is UserProfileLoaded) {
      final currentState = state as UserProfileLoaded;
      emit(currentState.copyWith(localAvatarFile: null));
    }
  }

  // ============================================
  // 📍 Address Management Methods
  // ============================================

  /// 📍 Load danh sách địa chỉ của user từ cache
  /// ✅ Login response đã chứa addresses → Không cần gọi API riêng
  Future<List<dynamic>> loadUserAddresses() async {
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] loadUserAddresses: No user found');
      return [];
    }

    // ✅ Addresses đã có sẵn trong cache từ login
    final addresses = currentUser.addresses ?? [];
    print(
      '✅ [UserProfileCubit] Loaded ${addresses.length} addresses from cache (login response)',
    );

    return addresses;
  }

  /// 📍 Thêm địa chỉ mới
  /// ✅ Wait cho API response → Sync cache sau khi thành công
  Future<dynamic> createUserAddress(dynamic addressRequest) async {
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] createUserAddress: No user found');
      throw Exception('User not authenticated');
    }

    // ✅ Check _authCubit không null
    if (_authCubit == null) {
      print('❌ [UserProfileCubit] createUserAddress: _authCubit is NULL!');
      throw Exception(
        'AuthCubit not provided - addresses will not be synced to cache',
      );
    }

    try {
      print('📍 [UserProfileCubit] Creating new address (wait for API)...');

      // ✅ Wait for API response
      final addressData = await _authRepository.createAddress(addressRequest);

      print('✅ [UserProfileCubit] Address created successfully');
      print('   📍 New address ID: ${addressData['id'] ?? 'unknown'}');

      // ✅ Sync cache: Add new address to list
      // Lấy lại currentUser từ _authCubit để đảm bảo có data mới nhất
      final latestUser = (_authCubit.state as AuthAuthenticated).user;
      final currentAddresses = latestUser.addresses ?? [];
      final updatedAddresses = [...currentAddresses, addressData];

      print('   📍 Current addresses count: ${currentAddresses.length}');
      print('   📍 Updated addresses count: ${updatedAddresses.length}');

      await _authCubit.updateAddresses(updatedAddresses);

      print('✅ [UserProfileCubit] Cache synced with new address');

      return addressData;
    } catch (e) {
      print('❌ [UserProfileCubit] Error creating address: $e');
      rethrow;
    }
  }

  /// 📍 Cập nhật địa chỉ
  /// ✅ Wait cho API response → Sync cache sau khi thành công
  Future<dynamic> updateUserAddress(
    String addressId,
    dynamic addressRequest,
  ) async {
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] updateUserAddress: No user found');
      throw Exception('User not authenticated');
    }

    // ✅ Check _authCubit không null
    if (_authCubit == null) {
      print('❌ [UserProfileCubit] updateUserAddress: _authCubit is NULL!');
      throw Exception(
        'AuthCubit not provided - addresses will not be synced to cache',
      );
    }

    try {
      print(
        '📍 [UserProfileCubit] Updating address: $addressId (wait for API)...',
      );

      // ✅ Wait for API response
      final addressData = await _authRepository.updateAddress(
        addressId,
        addressRequest,
      );

      print('✅ [UserProfileCubit] Address updated successfully');

      // ✅ Sync cache: Replace updated address in list
      // Lấy lại từ _authCubit để đảm bảo có data mới nhất
      final latestUser = (_authCubit.state as AuthAuthenticated).user;
      final currentAddresses = latestUser.addresses ?? [];
      final updatedAddresses = currentAddresses.map((addr) {
        // Check if this is the updated address (backend có thể dùng 'id' hoặc '_id')
        if (addr is Map) {
          final addrId = addr['id'] ?? addr['_id'];
          if (addrId == addressId) {
            return addressData;
          }
        }
        return addr;
      }).toList();

      print('   📍 Addresses count after update: ${updatedAddresses.length}');
      await _authCubit.updateAddresses(updatedAddresses);

      print('✅ [UserProfileCubit] Cache synced with updated address');

      return addressData;
    } catch (e) {
      print('❌ [UserProfileCubit] Error updating address: $e');
      rethrow;
    }
  }

  /// 📍 Xóa địa chỉ
  /// ✅ Optimistic delete: Xóa ngay UI → Call API → Revert nếu fail
  Future<void> deleteUserAddress(String addressId) async {
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] deleteUserAddress: No user found');
      throw Exception('User not authenticated');
    }

    // ✅ Check _authCubit không null
    if (_authCubit == null) {
      print('❌ [UserProfileCubit] deleteUserAddress: _authCubit is NULL!');
      throw Exception(
        'AuthCubit not provided - addresses will not be synced to cache',
      );
    }

    // ✅ Lấy addresses mới nhất từ _authCubit
    final latestUser = (_authCubit.state as AuthAuthenticated).user;
    final currentAddresses = latestUser.addresses ?? [];
    final backupAddresses = List<dynamic>.from(currentAddresses);

    // ✅ Optimistic delete: Xóa ngay khỏi cache (UI update instantly)
    final updatedAddresses = currentAddresses.where((addr) {
      if (addr is Map) {
        // Backend có thể dùng 'id' hoặc '_id'
        final addrId = addr['id'] ?? addr['_id'];
        return addrId != addressId;
      }
      return true;
    }).toList();

    print('   📍 Before delete: ${currentAddresses.length} addresses');
    print('   📍 After delete: ${updatedAddresses.length} addresses');

    await _authCubit.updateAddresses(updatedAddresses);
    print(
      '✅ [UserProfileCubit] Optimistic delete: Removed from cache (UI updated)',
    );

    try {
      print('📍 [UserProfileCubit] Calling API to delete address: $addressId');

      // ✅ Call API delete
      await _authRepository.deleteAddress(addressId);

      print('✅ [UserProfileCubit] Address deleted successfully on server');
      // Cache đã được update sẵn → Không cần làm gì thêm
    } catch (e) {
      print('❌ [UserProfileCubit] Error deleting address: $e');

      // ✅ Revert: Khôi phục cache backup nếu API fail
      await _authCubit.updateAddresses(backupAddresses);
      print('⚠️ [UserProfileCubit] Reverted cache - address restored');

      rethrow;
    }
  }

  /// 📍 Set địa chỉ làm mặc định
  /// ✅ Pattern giống updateUserAddress: Tạo đầy đủ addressRequest + set isDefault = true
  Future<dynamic> setDefaultAddress(String addressId) async {
    final currentUser = getCurrentUser();
    if (currentUser == null) {
      print('❌ [UserProfileCubit] setDefaultAddress: No user found');
      throw Exception('User not authenticated');
    }

    // ✅ Check _authCubit không null
    if (_authCubit == null) {
      print('❌ [UserProfileCubit] setDefaultAddress: _authCubit is NULL!');
      throw Exception(
        'AuthCubit not provided - addresses will not be synced to cache',
      );
    }

    try {
      print(
        '📍 [UserProfileCubit] Setting default address: $addressId (wait for API)...',
      );

      // ✅ Lấy addresses mới nhất từ _authCubit
      final latestUser = (_authCubit.state as AuthAuthenticated).user;
      final currentAddresses = latestUser.addresses ?? [];
      Map<String, dynamic>? targetAddress;

      for (var addr in currentAddresses) {
        if (addr is Map) {
          final addrId = addr['id'] ?? addr['_id'];
          if (addrId == addressId) {
            // Cast sang Map<String, dynamic>
            targetAddress = Map<String, dynamic>.from(addr);
            break;
          }
        }
      }

      if (targetAddress == null) {
        throw Exception('Address not found: $addressId');
      }

      // ✅ Tạo addressRequest ĐẦY ĐỦ theo AddressRequest DTO của backend
      final addressRequest = <String, dynamic>{
        // Required fields
        'recipientName': targetAddress['recipientName'] as String,
        'recipientPhone': targetAddress['recipientPhone'] as String,
        'streetAddress': targetAddress['streetAddress'] as String,
        'addressType': targetAddress['addressType'] as String,
        'note': (targetAddress['note'] as String?) ?? '',
        'isDefault': true, // ✅ Set làm default
        // Optional: 63-province fields
        if (targetAddress['provinceCode63'] != null)
          'provinceCode63': targetAddress['provinceCode63'],
        if (targetAddress['provinceName63'] != null)
          'provinceName63': targetAddress['provinceName63'],
        if (targetAddress['districtCode63'] != null)
          'districtCode63': targetAddress['districtCode63'],
        if (targetAddress['districtName63'] != null)
          'districtName63': targetAddress['districtName63'],
        if (targetAddress['wardCode63'] != null)
          'wardCode63': targetAddress['wardCode63'],
        if (targetAddress['wardName63'] != null)
          'wardName63': targetAddress['wardName63'],

        // Optional: 34-province fields
        if (targetAddress['provinceCode34'] != null)
          'provinceCode34': targetAddress['provinceCode34'],
        if (targetAddress['provinceName34'] != null)
          'provinceName34': targetAddress['provinceName34'],
        if (targetAddress['wardCode34'] != null)
          'wardCode34': targetAddress['wardCode34'],
        if (targetAddress['wardName34'] != null)
          'wardName34': targetAddress['wardName34'],
      };

      print(
        '📡 [UserProfileCubit] Sending full AddressRequest: $addressRequest',
      );

      // ✅ Gọi API với đầy đủ address data (GIỐNG updateUserAddress)
      final addressData = await _authRepository.updateAddress(
        addressId,
        addressRequest,
      );

      print('✅ [UserProfileCubit] Default address set successfully');

      // ✅ Sync cache: Tìm address cũ có isDefault=true và set thành false
      final updatedAddresses = currentAddresses.map((addr) {
        if (addr is Map) {
          final addrId = addr['id'] ?? addr['_id'];
          if (addrId == addressId) {
            // Thay thế address mới bằng response từ server (có isDefault: true)
            return addressData;
          } else if (addr['isDefault'] == true) {
            // Tìm thấy address cũ đang là default → set thành false
            final oldDefault = Map<String, dynamic>.from(addr);
            oldDefault['isDefault'] = false;
            return oldDefault;
          }
        }
        return addr;
      }).toList();

      await _authCubit.updateAddresses(updatedAddresses);
      print(
        '✅ [UserProfileCubit] Cache synced: cleared old default + set new default',
      );

      return addressData;
    } catch (e) {
      print('❌ [UserProfileCubit] Error setting default address: $e');
      rethrow;
    }
  }
}
