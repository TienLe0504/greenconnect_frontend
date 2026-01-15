import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_firebase_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/register_google_manage_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/verify_otp_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/activate_account_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/logout_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_response.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/services/firebase_auth_service.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_firebase_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/login_firebase_request.dart'
    as new_firebase;
import 'package:green_connect/BLoCPattern/core/services/chat_websocket_service.dart';
import 'package:green_connect/BLoCPattern/core/services/fcm_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/user/user_repository.dart';
import 'package:green_connect/features/22_chat_with_ai/popup_chat_ai.dart';
import 'package:green_connect/BLoCPattern/blocs/bloc_providers.dart'
    show
        getGlobalNotificationCubit,
        getGlobalProfileCubit,
        getGlobalConversationListCubit,
        getGlobalChatCubit;

/// 🔐 Auth Cubit - Quản lý xác thực người dùng
///
/// Giai đoạn 1: Đăng nhập + lưu cache memory ✅
/// Giai đoạn 2: Lưu persistent storage (Web/Mobile) ✅
/// Giai đoạn 3: Auto-restore session khi app khởi động ✨
/// Giai đoạn 4: 2FA với Google Authenticator 🔐
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final AuthCacheService _authCache;
  final ChatWebSocketService _webSocketService = ChatWebSocketService();
  final FCMService _fcmService = FCMService();
  final UserRepository _userRepository = UserRepository();

  AuthCubit({
    required AuthRepository authRepository,
    AuthCacheService? authCache,
  }) : _authRepository = authRepository,
       _authCache = authCache ?? AuthCacheService(),
       super(const AuthInitial());

  /// ✨ Giai đoạn 3: Thử khôi phục session tự động
  ///
  /// Gọi method này khi app khởi động để:
  /// - Kiểm tra có session được lưu không
  /// - Kiểm tra token còn hạn không
  /// - Nếu token hết hạn → Tự động refresh token
  /// - Nếu không → restore user và token
  Future<void> tryAutoLogin() async {
    try {
      print('🔄 [tryAutoLogin] Checking for stored session...');

      // 1️⃣ Kiểm tra có session được lưu không
      final hasSession = await _authCache.hasStoredSession();

      if (!hasSession) {
        print('ℹ️ [tryAutoLogin] No stored session found');
        emit(const AuthUnauthenticated());
        AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
        return;
      }

      // 2️⃣ Lấy access token từ cache
      final accessToken = await _authCache.getStoredAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        print('❌ [tryAutoLogin] No access token found');
        await _authCache.clearLoginData();
        emit(const AuthUnauthenticated());
        AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
        return;
      }

      print('✅ [tryAutoLogin] Access token found');

      // 3️⃣ Kiểm tra access token còn hạn không
      final isExpired = JwtDecoder.isExpired(accessToken);

      if (!isExpired) {
        // ✅ Token còn hạn -> Restore session nhanh
        print('✅ [tryAutoLogin] Token còn hạn, restore session');

        final loginData = await _authCache.getLoginData();

        if (loginData == null) {
          print('⚠️ [tryAutoLogin] Stored session invalid');
          await _authCache.clearLoginData();
          emit(const AuthUnauthenticated());
          AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
          return;
        }

        var userData = loginData.data.user;

        // ✅ Sync addresses từ cache
        final addresses = loginData.data.addresses;

        if (addresses != null && addresses.isNotEmpty) {
          userData = userData.copyWith(addresses: addresses);
          print(
            '✅ [tryAutoLogin] Synced ${addresses.length} addresses from cache',
          );
        }

        // 💖 KHÔI PHỤC TỪ CACHE (Optimistic UI)
        final cachedFavorites = loginData.data.favorites;
        if (cachedFavorites != null && cachedFavorites.isNotEmpty) {
          userData = userData.copyWith(favorites: cachedFavorites);
          print(
            '✅ [tryAutoLogin] Restored favorites from CACHE (Optimistic UI): ${cachedFavorites.length} items',
          );
        }

        // 💖 KHÔNG gọi API getFavoriteIds() ở đây vì:
        // 1. Token còn hạn, cache đã đủ để hiển thị UI
        // 2. main_web.dart sẽ gọi loadFavorites() sau khi AuthAuthenticated
        // 3. Tránh race condition với TokenInterceptor
        print(
          '💖 [tryAutoLogin] Favorites sẽ được refresh bởi main_web.dart listener',
        );

        emit(AuthAuthenticated(user: userData, accessToken: accessToken));

        // ✅ Khởi tạo các dịch vụ sau login (WebSocket + Notification broadcast)
        _initializeAfterLogin();

        // 🔥 Quan trọng: Đánh dấu user đã xác thực VÀ lưu roles
        AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);
        print('🔐 [tryAutoLogin] Set isAuthenticated = true');
        print('🎭 [tryAutoLogin] User roles: ${userData.roles}');

        print('✅ [tryAutoLogin] Session restored successfully');
        print('   - User: ${userData.email}');
        print('   - Role: ${userData.primaryRole}');
        print('   📍 Addresses: ${userData.addresses?.length ?? 0}');
        print('   💖 Favorites: ${userData.favorites?.length ?? 0}');

        // 💰 Fetch loyalty info từ API để đảm bảo giá trị đúng
        fetchAndUpdateLoyaltyInfo();

        AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
        return;
      }

      // 4️⃣ Token hết hạn -> Thử refresh token
      print('⏰ [tryAutoLogin] Access token expired, trying to refresh...');

      final refreshToken = await _authCache.getStoredRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        print('❌ [tryAutoLogin] No refresh token found');
        await _authCache.clearLoginData();
        emit(const AuthUnauthenticated());
        AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
        return;
      }

      // 5️⃣ Gọi API refresh token
      try {
        print('🔄 [tryAutoLogin] Calling refresh token API...');

        final loginResponse = await _authRepository.refreshToken(refreshToken);

        // Kiểm tra response code
        if (loginResponse.code == 1000) {
          // ✅ Refresh thành công
          print('✅ [tryAutoLogin] Token refreshed successfully');

          var userData = loginResponse.data.user;
          final newAccessToken = loginResponse.data.accessToken;

          // ✅ Sync addresses từ refresh response
          final addresses = loginResponse.data.addresses;

          if (addresses != null && addresses.isNotEmpty) {
            userData = userData.copyWith(addresses: addresses);
            print(
              '✅ [tryAutoLogin] Synced ${addresses.length} addresses from refresh',
            );
          }

          // 💖 REMOVED: Favorites sẽ được load từ API ở main_web.dart
          // Không sync từ refresh response để tránh stale data

          // 💖 KHÔI PHỤC TỮ REFRESH RESPONSE (nếu có)
          final refreshFavorites = loginResponse.data.favorites;
          if (refreshFavorites != null && refreshFavorites.isNotEmpty) {
            userData = userData.copyWith(favorites: refreshFavorites);
            print(
              '✅ [tryAutoLogin] Restored favorites from REFRESH response: ${refreshFavorites.length} items',
            );
          }

          // 💖 KHÔNG gọi API getFavoriteIds() ở đây vì:
          // 1. Token mới vừa refresh, có thể chưa propagate
          // 2. main_web.dart sẽ gọi loadFavorites() sau khi AuthAuthenticated
          // 3. Tránh race condition với TokenInterceptor
          print(
            '💖 [tryAutoLogin] Favorites sẽ được refresh bởi main_web.dart listener',
          );

          // 🔐 Kiểm tra 2FA bắt buộc cho Staff/Admin TRƯỚC KHI emit authenticated
          final pass2FA = await _check2FARequired(userData);
          if (!pass2FA) {
            print('❌ [tryAutoLogin] 2FA check failed - logout forced');
            return; // Đã emit AuthLoginFailure trong _check2FARequired
          }

          emit(AuthAuthenticated(user: userData, accessToken: newAccessToken));

          // ✅ Khởi tạo các dịch vụ sau login (WebSocket + Notification broadcast)
          _initializeAfterLogin();

          // 🔥 Quan trọng: Đánh dấu user đã xác thực VÀ lưu roles
          AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);
          print('🔐 [tryAutoLogin] Set isAuthenticated = true (after refresh)');
          print('🎭 [tryAutoLogin] User roles: ${userData.roles}');

          print('✅ [tryAutoLogin] Session restored with new token');
          print('   - User: ${userData.email}');
          print('   - Role: ${userData.primaryRole}');
          print('   📍 Addresses: ${userData.addresses?.length ?? 0}');
          print('   💖 Favorites: ${userData.favorites?.length ?? 0}');

          // 💰 Fetch loyalty info từ API để đảm bảo giá trị đúng
          fetchAndUpdateLoyaltyInfo();
        } else {
          // ❌ Refresh thất bại (ví dụ: refresh token hết hạn)
          print(
            '❌ [tryAutoLogin] Refresh token failed - code: ${loginResponse.code}',
          );
          print('   Message: ${loginResponse.message}');
          await _authCache.clearLoginData();
          emit(const AuthUnauthenticated());
        }

        AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
      } catch (e) {
        // ❌ Lỗi khi gọi API refresh
        print('❌ [tryAutoLogin] Error refreshing token: $e');
        await _authCache.clearLoginData();
        emit(const AuthUnauthenticated());
        AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
      }
    } catch (e, stackTrace) {
      print('❌ [tryAutoLogin] Error during auto-login: $e');
      print('StackTrace: $stackTrace');
      await _authCache.clearLoginData();
      emit(const AuthUnauthenticated());
      AuthNotifier.instance.setAuthReady(); // ✅ Đánh dấu hoàn tất
    }
  }

  /// � Đăng nhập Admin với 2FA (Bước 1 - Email/Password)
  ///
  /// Flow:
  /// 1. Gọi API /admin/login với email + password
  /// 2. Nhận LoginInitialResponse
  /// 3. Kiểm tra is2FAActivated:
  ///    - false → emit AuthNeedQRCode (hiển thị QR)
  ///    - true → emit AuthNeedOTP (nhập OTP)
  Future<void> adminLogin(
    String email,
    String password,
    String deviceInfo,
  ) async {
    try {
      print('[AuthCubit] START adminLogin - email: $email');

      // 1️⃣ Phát emit loading
      emit(const AuthLoading(message: 'Đang đăng nhập...'));
      print('[AuthCubit] Emitted AuthLoading state');

      // 1.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();
      print(
        '[AuthCubit] FCM Token: ${fcmToken != null ? fcmToken.substring(0, 20) + '...' : 'null'}',
      );
      print('[AuthCubit] Device Type: $deviceType');

      // 2️⃣ Tạo request
      final loginRequest = LoginRequest(
        email: email,
        password: password,
        deviceInfo: deviceInfo,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );
      print('[AuthCubit] Created LoginRequest');

      // 3️⃣ Gọi API admin login
      print('[AuthCubit] Calling repository.adminLogin()...');
      final loginInitialResponse = await _authRepository.adminLogin(
        loginRequest,
      );
      print('[AuthCubit] Repository call completed successfully');

      print('[AuthCubit] Admin login step 1 success!');
      print('   User: ${loginInitialResponse.user.email}');
      print('   is2FAActivated: ${loginInitialResponse.is2FAActivated}');

      // 4️⃣ Kiểm tra 2FA status
      if (loginInitialResponse.is2FAActivated) {
        // ✅ Đã kích hoạt 2FA → yêu cầu nhập OTP
        emit(AuthNeedOTP(loginInitialResponse: loginInitialResponse));
        print('[AuthCubit] User da kich hoat 2FA - yeu cau nhap OTP');
      } else {
        // 📱 Chưa kích hoạt 2FA → hiển thị QR code
        emit(AuthNeedQRCode(loginInitialResponse: loginInitialResponse));
        print('[AuthCubit] User chua kich hoat 2FA - hien thi QR code');
      }
    } catch (e, stackTrace) {
      // ❌ Lỗi đăng nhập
      print('[AuthCubit] CATCH BLOCK - Error occurred!');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');
      print('Stack trace: $stackTrace');

      emit(
        AuthLoginFailure(
          message: e.toString().replaceAll('Exception: ', ''),
          errorCode: 5000,
        ),
      );
      print('[AuthCubit] Emitted AuthLoginFailure state');
    }
  }

  /// 🔐 Kích hoạt tài khoản Admin/Staff (Bước 1 - Password)
  ///
  /// Flow:
  /// 1. Gọi API /manage/activate-account với token + password
  /// 2. Nhận LoginInitialResponse
  /// 3. Kiểm tra is2FAActivated:
  ///    - false → emit AuthNeedQRCode (hiển thị QR)
  ///    - true → emit AuthNeedOTP (nhập OTP)
  Future<void> activateAccount(
    String token,
    String password,
    String confirmPassword,
  ) async {
    try {
      // 1️⃣ Phát emit loading
      emit(const AuthLoading(message: 'Đang kích hoạt tài khoản...'));

      // 1.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 2️⃣ Tạo request
      final activateRequest = ActivateAccountRequest(
        token: token,
        password: password,
        confirmPassword: confirmPassword,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      // 3️⃣ Gọi API activate account
      final loginInitialResponse = await _authRepository.activateAccount(
        activateRequest,
      );

      print('🔑 [AuthCubit] Activate account step 1 success!');
      print('   👤 User: ${loginInitialResponse.user.email}');
      print('   🔐 is2FAActivated: ${loginInitialResponse.is2FAActivated}');

      // 4️⃣ Kiểm tra 2FA status
      if (loginInitialResponse.is2FAActivated) {
        // ✅ Đã kích hoạt 2FA → yêu cầu nhập OTP
        emit(AuthNeedOTP(loginInitialResponse: loginInitialResponse));
        print('✅ User đã kích hoạt 2FA - yêu cầu nhập OTP');
      } else {
        // 📱 Chưa kích hoạt 2FA → hiển thị QR code
        emit(AuthNeedQRCode(loginInitialResponse: loginInitialResponse));
        print('📱 User chưa kích hoạt 2FA - hiển thị QR code');
      }
    } catch (e) {
      // ❌ Lỗi kích hoạt
      emit(
        AuthLoginFailure(
          message: e.toString().replaceAll('Exception: ', ''),
          errorCode: 5000,
        ),
      );
      print('❌ Activate account failed: $e');
    }
  }

  /// 🔐 Đăng nhập Admin bằng Google (Bước 1 - Google Sign In)
  ///
  /// Flow:
  /// 1. Trigger Google Sign In popup
  /// 2. Lấy providerId, email, fullName, photoURL từ Firebase
  /// 3. Gọi API /admin/google-login
  /// 4. Nhận LoginInitialResponse
  /// 5. Kiểm tra is2FAActivated:
  ///    - false → emit AuthNeedQRCode (hiển thị QR)
  ///    - true → emit AuthNeedOTP (nhập OTP)
  Future<void> adminGoogleLogin() async {
    try {
      print('[AuthCubit] START adminGoogleLogin');

      // 1️⃣ Phát emit loading
      emit(const AuthLoading(message: 'Đang đăng nhập bằng Google...'));

      // 2️⃣ Khởi tạo Firebase Auth Service
      final firebaseAuthService = FirebaseAuthService();

      // 3️⃣ Trigger Google Sign In
      print('[AuthCubit] Triggering Google Sign In...');
      final userCredential = await firebaseAuthService.signInWithGoogle();

      if (userCredential == null) {
        return;
      }

      final user = userCredential.user;
      if (user == null) {
        emit(
          const AuthLoginFailure(
            message: 'Không lấy được thông tin từ Google',
            errorCode: 4002,
          ),
        );
        return;
      }

      print('[AuthCubit] Google user authenticated');
      print('   Email: ${user.email}');
      print('   Name: ${user.displayName}');
      print('   UID: ${user.uid}');

      // 4️⃣ Lấy providerId (Google User ID)
      final providerId = firebaseAuthService.getProviderId() ?? user.uid;

      // 4.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 5️⃣ Tạo request
      final loginFirebaseRequest = LoginFirebaseRequest(
        email: user.email!,
        providerId: providerId,
        fullName: user.displayName,
        photoURL: user.photoURL,
        deviceInfo: 'Web Chrome - Windows',
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      print('[AuthCubit] Calling repository.adminGoogleLogin()...');

      // 6️⃣ Gọi API admin Google login
      final loginInitialResponse = await _authRepository.adminGoogleLogin(
        loginFirebaseRequest,
      );

      print('[AuthCubit] Repository call completed successfully');
      print('[AuthCubit] Admin Google login step 1 success!');
      print('   User: ${loginInitialResponse.user.email}');
      print('   is2FAActivated: ${loginInitialResponse.is2FAActivated}');

      // 7️⃣ Kiểm tra 2FA status
      if (loginInitialResponse.is2FAActivated) {
        // ✅ Đã kích hoạt 2FA → yêu cầu nhập OTP
        emit(AuthNeedOTP(loginInitialResponse: loginInitialResponse));
        print('User đã kích hoạt 2FA - yêu cầu nhập OTP');
      } else {
        // 📱 Chưa kích hoạt 2FA → hiển thị QR code
        emit(AuthNeedQRCode(loginInitialResponse: loginInitialResponse));
        print('User chưa kích hoạt 2FA - hiển thị QR code');
      }
    } catch (e, stackTrace) {
      // ❌ Lỗi đăng nhập Google
      print('[AuthCubit] CATCH BLOCK - Error occurred!');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');
      print('Stack trace: $stackTrace');

      emit(
        AuthLoginFailure(
          message: e.toString().replaceAll('Exception: ', ''),
          errorCode: 5000,
        ),
      );
      print('[AuthCubit] Emitted AuthLoginFailure state');
    }
  }

  /// 🔐 Kích hoạt tài khoản Admin bằng Google (Bước 1)
  ///
  /// Flow:
  /// 1. Trigger Google Sign In popup
  /// 2. Lấy providerId, fullName, photoURL từ Firebase
  /// 3. Gọi API /admin/manage/activate-google với token
  /// 4. Nhận LoginInitialResponse
  /// 5. Kiểm tra is2FAActivated:
  ///    - false → emit AuthNeedQRCode (hiển thị QR)
  ///    - true → emit AuthNeedOTP (nhập OTP)
  /// 6. Sau khi verify OTP thành công → điều hướng đến profile + dialog
  Future<void> activateAccountGoogle(String token) async {
    try {
      print('[AuthCubit] START activateAccountGoogle');

      // 1️⃣ Phát emit loading
      emit(
        const AuthLoading(message: 'Đang kích hoạt tài khoản bằng Google...'),
      );

      // 2️⃣ Khởi tạo Firebase Auth Service
      final firebaseAuthService = FirebaseAuthService();

      // 3️⃣ Trigger Google Sign In
      print('[AuthCubit] Triggering Google Sign In...');
      final userCredential = await firebaseAuthService.signInWithGoogle();

      if (userCredential == null) {
        return;
      }

      final user = userCredential.user;
      if (user == null) {
        emit(
          const AuthLoginFailure(
            message: 'Không lấy được thông tin từ Google',
            errorCode: 4002,
          ),
        );
        return;
      }

      print('[AuthCubit] Google user authenticated');
      print('   Email: ${user.email}');
      print('   Name: ${user.displayName}');
      print('   UID: ${user.uid}');

      // 4️⃣ Lấy providerId (Google User ID)
      final providerId = firebaseAuthService.getProviderId() ?? user.uid;

      // 4.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 5️⃣ Tạo request
      final request = RegisterGoogleManageRequest(
        token: token,
        providerId: providerId,
        fullName: user.displayName,
        photoURL: user.photoURL,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      print('[AuthCubit] Calling repository.activateAccountGoogle()...');

      // 6️⃣ Gọi API activate account Google
      final loginInitialResponse = await _authRepository.activateAccountGoogle(
        request,
      );

      print('[AuthCubit] Repository call completed successfully');
      print('[AuthCubit] Activate Google step 1 success!');
      print('   User: ${loginInitialResponse.user.email}');
      print('   is2FAActivated: ${loginInitialResponse.is2FAActivated}');

      // 7️⃣ Kiểm tra 2FA status
      if (loginInitialResponse.is2FAActivated) {
        // ✅ Đã kích hoạt 2FA → yêu cầu nhập OTP
        emit(AuthNeedOTP(loginInitialResponse: loginInitialResponse));
        print('User đã kích hoạt 2FA - yêu cầu nhập OTP');
      } else {
        // 📱 Chưa kích hoạt 2FA → hiển thị QR code
        emit(AuthNeedQRCode(loginInitialResponse: loginInitialResponse));
        print('User chưa kích hoạt 2FA - hiển thị QR code');
      }
    } catch (e, stackTrace) {
      // ❌ Lỗi kích hoạt Google
      print('[AuthCubit] CATCH BLOCK - Error occurred!');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');
      print('Stack trace: $stackTrace');

      emit(
        AuthLoginFailure(
          message: e.toString().replaceAll('Exception: ', ''),
          errorCode: 5000,
        ),
      );
      print('[AuthCubit] Emitted AuthLoginFailure state');
    }
  }

  /// 🔐 Xác thực OTP (Bước 2)
  ///
  /// Flow:
  /// 1. Gọi API /admin/verify-otp với userId + otpCode
  /// 2. Nhận LoginResponse (có access token + refresh token)
  /// 3. Lưu token vào cache
  /// 4. Emit AuthAuthenticated
  Future<void> verifyOtp(String userId, String otpCode) async {
    try {
      // 1️⃣ Phát emit loading
      emit(const AuthLoading(message: 'Đang xác thực OTP...'));

      // 1.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 2️⃣ Tạo request với FCM token
      final verifyOtpRequest = VerifyOtpRequest(
        userId: userId,
        otpCode: otpCode,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      // 3️⃣ Gọi API verify OTP
      final loginResponse = await _authRepository.verifyOtp(verifyOtpRequest);

      print('🔑 [AuthCubit] OTP verified - Login success!');
      print('   👤 User: ${loginResponse.data.user.email}');
      print('   🎭 Role: ${loginResponse.data.user.primaryRole}');
      print(
        '   🔐 Token: ${loginResponse.data.accessToken.substring(0, 30)}...',
      );

      // 4️⃣ Emit success states
      var userData = loginResponse.data.user;
      final accessToken = loginResponse.data.accessToken;

      // ✅ Sync addresses từ LoginResponse
      final addresses = loginResponse.data.addresses;
      if (addresses != null && addresses.isNotEmpty) {
        userData = userData.copyWith(addresses: addresses);
        print(
          '✅ [AuthCubit] Synced ${addresses.length} addresses from verifyOtp',
        );
      }

      emit(AuthLoginSuccess(loginResponse: loginResponse, user: userData));

      // 💾 Lưu session vào storage (QUAN TRỌNG!)
      await _authCache.saveLoginData(loginResponse);
      print('💾 [AuthCubit] Session saved to storage after OTP verify');

      // 🔔 Lưu FCM token và device type
      if (fcmToken != null) {
        await _authCache.saveFcmToken(fcmToken);
        print('✅ FCM token saved to cache');
      }
      await _authCache.saveDeviceType(deviceType);
      print('✅ Device type saved to cache');

      emit(AuthAuthenticated(user: userData, accessToken: accessToken));

      // ✅ Khởi tạo các dịch vụ sau login (WebSocket + Notification broadcast)
      _initializeAfterLogin();

      // Cập nhật AuthNotifier
      AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);

      print('✅ Đăng nhập thành công với 2FA');
    } catch (e) {
      // ❌ OTP không hợp lệ hoặc lỗi khác
      final errorMessage = e.toString().replaceAll('Exception: ', '');

      // Kiểm tra error code 4890 (INVALID_OTP)
      if (errorMessage.contains('4890') || errorMessage.contains('OTP')) {
        emit(
          const AuthOTPInvalid(message: 'Mã OTP không hợp lệ', errorCode: 4890),
        );
      } else {
        emit(AuthLoginFailure(message: errorMessage, errorCode: 5000));
      }

      print('❌ OTP verification failed: $e');
    }
  }

  /// 🔑 Đăng nhập (User thường - không có 2FA)
  ///
  /// Params:
  /// - email: Email người dùng
  /// - password: Mật khẩu
  /// - deviceInfo: Thông tin thiết bị (Web Chrome 119.0.0.0 - Windows 11)
  Future<void> login(String email, String password, String deviceInfo) async {
    try {
      // 1️⃣ Phát emit trạng thái loading
      emit(const AuthLoading(message: 'Đang đăng nhập...'));

      // 1.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 2️⃣ Tạo request
      final loginRequest = LoginRequest(
        email: email,
        password: password,
        deviceInfo: deviceInfo,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      // 3️⃣ Gọi API đăng nhập
      final loginResponse = await _authRepository.login(loginRequest);

      // 4️⃣ Kiểm tra kết quả dựa trên error code từ server
      if (loginResponse.isSuccess) {
        // ✅ Đăng nhập thành công (code = 1000)
        final userData = loginResponse.data.user;
        final accessToken = loginResponse.data.accessToken;

        print('🔑 [AuthCubit] Login success!');
        print('   👤 User: ${userData.email}');
        print('   🎭 Role: ${userData.primaryRole}');
        print('   🔐 Token: ${accessToken.substring(0, 30)}...');

        // 5️⃣ Phát emit trạng thái thành công
        emit(AuthLoginSuccess(loginResponse: loginResponse, user: userData));

        // 6️⃣ Lưu session vào storage (QUAN TRỌNG!)
        await _authCache.saveLoginData(loginResponse);
        print('💾 [AuthCubit] Session saved to storage');

        // 7️⃣ Phát emit trạng thái xác thực
        emit(AuthAuthenticated(user: userData, accessToken: accessToken));

        // ✅ Khởi tạo các dịch vụ sau login (WebSocket + Notification broadcast)
        _initializeAfterLogin();

        // 8️⃣ Cập nhật AuthNotifier
        AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);

        // 💰 Fetch loyalty info từ API để đảm bảo giá trị đúng
        fetchAndUpdateLoyaltyInfo();

        print('✅ Đăng nhập thành công - ID: ${userData.id}');
      } else {
        // ❌ Đăng nhập thất bại - xử lý lỗi dựa trên error code
        final errorMessage = _getErrorMessage(loginResponse.code);

        emit(
          AuthLoginFailure(
            message: errorMessage,
            errorCode: loginResponse.code,
          ),
        );

        print(
          '❌ Đăng nhập thất bại - Code: ${loginResponse.code}, Message: $errorMessage',
        );
      }
    } on Exception catch (error) {
      // 🔴 Exception không mong muốn
      emit(
        AuthLoginFailure(
          message: 'Lỗi bất ngọ: ${error.toString()}',
          errorCode: 5000,
        ),
      );

      print('🔴 Exception: $error');
    }
  }

  /// 🔑 Đăng nhập Customer (chỉ cho phép role CUSTOMER)
  ///
  /// Params:
  /// - email: Email customer
  /// - password: Mật khẩu
  /// - deviceInfo: Thông tin thiết bị
  Future<void> customerLogin(
    String email,
    String password,
    String deviceInfo,
  ) async {
    try {
      print('🔑 [AuthCubit] Customer login START');

      // ✅ BƯỚC 1: Emit Loading trước để UI ổn định
      emit(const AuthLoading(message: 'Đang đăng nhập...'));

      // ✅ BƯỚC 2: Gọi lấy FCM Token TUẦN TỰ (Sequential)
      // Không dùng biến future chạy ngầm nữa để tránh race condition trên Web
      print('🔔 [AuthCubit] Getting FCM token sequentially...');
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      print(
        '🔔 [AuthCubit] FCM Token: ${fcmToken != null ? fcmToken.substring(0, 30) + "..." : "NULL"}',
      );
      print('📱 [AuthCubit] Device Type: $deviceType');

      // 2️⃣ Tạo request
      final loginRequest = LoginRequest(
        email: email,
        password: password,
        deviceInfo: deviceInfo,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      print('📤 [AuthCubit] Sending login request with FCM token to server...');

      // 3️⃣ Gọi API đăng nhập customer (có kiểm tra role)
      final loginResponse = await _authRepository.customerLogin(loginRequest);
      print(
        '🔑 [AuthCubit] Repository returned response - code: ${loginResponse.code}',
      );

      // 4️⃣ Kiểm tra kết quả
      if (loginResponse.isSuccess) {
        // ✅ Đăng nhập thành công (code = 1000 và role = CUSTOMER)
        var userData = loginResponse.data.user;
        final accessToken = loginResponse.data.accessToken;

        // ✅ Sync addresses và favorites từ LoginResponse vào UserModel
        final addresses = loginResponse.data.addresses;
        final favorites = loginResponse.data.favorites;

        if (addresses != null && addresses.isNotEmpty) {
          userData = userData.copyWith(addresses: addresses);
          print(
            '✅ [AuthCubit] Synced ${addresses.length} addresses from login response',
          );
        }

        if (favorites != null && favorites.isNotEmpty) {
          userData = userData.copyWith(favorites: favorites);
          print(
            '💖 [AuthCubit] Synced ${favorites.length} favorites from login response',
          );
        }

        print('🔑 [AuthCubit] Customer login success!');
        print('   👤 User: ${userData.email}');
        print('   🎭 Role: ${userData.primaryRole}');
        print('   🔐 Token: ${accessToken.substring(0, 30)}...');
        print('   📍 Addresses: ${userData.addresses?.length ?? 0}');
        print('   💖 Favorites: ${userData.favorites?.length ?? 0}');

        // 5️⃣ Phát emit trạng thái thành công
        emit(AuthLoginSuccess(loginResponse: loginResponse, user: userData));

        // 6️⃣ Lưu session vào storage (QUAN TRỌNG!)
        await _authCache.saveLoginData(loginResponse);
        print('💾 [AuthCubit] Session saved to storage');

        // 7️⃣ Phát emit trạng thái xác thực
        emit(AuthAuthenticated(user: userData, accessToken: accessToken));

        // ✅ Gọi WebSocket + Notification (nhưng fetchAndUpdateLoyaltyInfo() đã có dưới rồi nên không duplicate)
        _connectWebSocketAfterLogin();

        // ✅ Gọi API lấy thông báo ngay lập tức để broadcast đến chuông
        print('🔔 [AuthCubit] Fetching notifications to broadcast to bell...');
        getGlobalNotificationCubit().loadRecentCustomerNotifications();

        // 8️⃣ Cập nhật AuthNotifier
        AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);

        // 💰 Fetch loyalty info từ API để đảm bảo giá trị đúng
        fetchAndUpdateLoyaltyInfo();

        print('✅ Customer đăng nhập thành công - ID: ${userData.id}');
      } else {
        // ❌ Đăng nhập thất bại
        final errorMessage = _getErrorMessage(loginResponse.code);

        emit(
          AuthLoginFailure(
            message: errorMessage,
            errorCode: loginResponse.code,
          ),
        );

        print(
          '❌ Customer login failed - Code: ${loginResponse.code}, Message: $errorMessage',
        );
      }
    } on Exception catch (error) {
      // 🔴 Exception (bao gồm lỗi role không đúng)
      emit(
        AuthLoginFailure(
          message:
              error.toString().contains('Thông tin đăng nhập không chính xác')
              ? 'Thông tin đăng nhập không chính xác'
              : 'Lỗi bất ngờ: ${error.toString()}',
          errorCode: 4403,
        ),
      );

      print('🔴 Customer login exception: $error');
    }
  }

  /// 🔑 Đăng nhập Customer bằng Google (chỉ cho phép role CUSTOMER)
  ///
  /// Flow:
  /// 1. Trigger Google Sign In popup
  /// 2. Lấy providerId, email, fullName, photoURL từ Firebase
  /// 3. Gọi API /users/login với Google credentials
  /// 4. Kiểm tra role = CUSTOMER
  /// 5. Nếu đúng: lưu cache và emit AuthAuthenticated
  Future<void> customerGoogleLogin() async {
    try {
      print('🔑 [AuthCubit] Customer Google login START');
      // 1️⃣ Phát emit trạng thái loading
      emit(const AuthLoading(message: 'Đang đăng nhập bằng Google...'));

      // 2️⃣ Trigger Google Sign In
      final firebaseAuthService = FirebaseAuthService();
      final userCredential = await firebaseAuthService.signInWithGoogle();

      if (userCredential == null || userCredential.user == null) {
        emit(
          const AuthLoginFailure(
            message: 'Đăng nhập Google thất bại',
            errorCode: 4000,
          ),
        );
        return;
      }

      final firebaseUser = userCredential.user!;
      print(
        '🔑 [AuthCubit] Google sign in success - Email: ${firebaseUser.email}',
      );

      // 3️⃣ Lấy thông tin từ Firebase
      final providerId = firebaseUser.providerData.first.providerId;
      final email = firebaseUser.email ?? '';
      final fullName = firebaseUser.displayName ?? '';
      final photoURL = firebaseUser.photoURL ?? '';

      // 4️⃣ Tạo request
      final loginFirebaseRequest = LoginFirebaseRequest(
        providerId: providerId,
        email: email,
        fullName: fullName,
        photoURL: photoURL,
        deviceInfo: 'Web - Google Sign In',
      );

      // 5️⃣ Gọi API customer Google login (có kiểm tra role)
      final loginResponse = await _authRepository.customerGoogleLogin(
        loginFirebaseRequest,
      );
      print(
        '🔑 [AuthCubit] Repository returned response - code: ${loginResponse.code}',
      );

      // 6️⃣ Kiểm tra kết quả
      if (loginResponse.isSuccess) {
        // ✅ Đăng nhập thành công (code = 1000 và role = CUSTOMER)
        var userData = loginResponse.data.user;
        final accessToken = loginResponse.data.accessToken;

        // ✅ Sync addresses và favorites từ LoginResponse
        final addresses = loginResponse.data.addresses;
        final favorites = loginResponse.data.favorites;

        if (addresses != null && addresses.isNotEmpty) {
          userData = userData.copyWith(addresses: addresses);
          print(
            '✅ [AuthCubit] Synced ${addresses.length} addresses from Google login',
          );
        }

        if (favorites != null && favorites.isNotEmpty) {
          userData = userData.copyWith(favorites: favorites);
          print(
            '💖 [AuthCubit] Synced ${favorites.length} favorites from Google login',
          );
        }

        print('🔑 [AuthCubit] Customer Google login success!');
        print('   👤 User: ${userData.email}');
        print('   🎭 Role: ${userData.primaryRole}');
        print('   🔐 Token: ${accessToken.substring(0, 30)}...');
        print('   📍 Addresses: ${userData.addresses?.length ?? 0}');
        print('   💖 Favorites: ${userData.favorites?.length ?? 0}');

        // 7️⃣ Phát emit trạng thái thành công
        emit(AuthLoginSuccess(loginResponse: loginResponse, user: userData));

        // 8️⃣ Lưu session vào storage (QUAN TRỌNG!)
        await _authCache.saveLoginData(loginResponse);
        print('💾 [AuthCubit] Session saved to storage after Google login');

        final pass2FA = await _check2FARequired(userData);
        if (!pass2FA) {
          print('❌ [loginWithGoogle] 2FA check failed - logout forced');
          return;
        }

        emit(AuthAuthenticated(user: userData, accessToken: accessToken));

        _connectWebSocketAfterLogin();
        // 🔟 Cập nhật AuthNotifier
        AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);

        // 💰 Fetch loyalty info từ API để đảm bảo giá trị đúng
        fetchAndUpdateLoyaltyInfo();

        print('✅ Customer Google login thành công - ID: ${userData.id}');
      } else {
        // ❌ Đăng nhập thất bại
        final errorMessage = _getErrorMessage(loginResponse.code);

        emit(
          AuthLoginFailure(
            message: errorMessage,
            errorCode: loginResponse.code,
          ),
        );

        print('❌ Customer Google login failed - Code: ${loginResponse.code}');
      }
    } on Exception catch (error) {
      // 🔴 Exception (bao gồm lỗi role không đúng)
      emit(
        AuthLoginFailure(
          message:
              error.toString().contains('Thông tin đăng nhập không chính xác')
              ? 'Thông tin đăng nhập không chính xác'
              : 'Lỗi bất ngờ: ${error.toString()}',
          errorCode: 4403,
        ),
      );

      print('🔴 Customer Google login exception: $error');
    }
  }

  // ============================================
  // ✅ NEW: Customer Registration Methods
  // ============================================

  /// 📝 Đăng ký Customer bằng email và mật khẩu
  ///
  /// Flow:
  /// 1. Validate form data
  /// 2. Gọi API /users/register
  /// 3. Nhận RegisterResponse
  /// 4. Nếu thành công: emit AuthRegisterSuccess (không lưu token)
  /// 5. Customer phải đăng nhập sau khi đăng ký thành công
  Future<void> customerRegister(
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      print('📝 [AuthCubit] Customer register START');
      print('   Email: $email');

      // 1️⃣ Phát emit loading
      emit(const AuthRegisterLoading(message: 'Đang đăng ký...'));

      // 1.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 2️⃣ Tạo request
      final registerRequest = RegisterRequest(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      // 3️⃣ Gọi API đăng ký
      final registerResponse = await _authRepository.customerRegister(
        registerRequest,
      );

      print('📝 [AuthCubit] Register response received');
      print('   Status: ${registerResponse.status}');
      print('   StatusCode: ${registerResponse.statusCode}');
      print('   Message: ${registerResponse.message}');

      // 4️⃣ Kiểm tra kết quả
      if (registerResponse.status == 'SUCCESS') {
        // ✅ Đăng ký thành công
        print('✅ Customer registration success');

        emit(
          AuthRegisterSuccess(
            message: registerResponse.message,
            email: email, // Để tự động điền vào form login
          ),
        );

        print('✅ Đăng ký thành công - Email: $email');
        print('   → Customer cần đăng nhập để lấy token');
      } else {
        // ❌ Đăng ký thất bại
        final errorMessage = registerResponse.message.isNotEmpty
            ? registerResponse.message
            : _getErrorMessage(registerResponse.statusCode);

        emit(
          AuthRegisterFailure(
            message: errorMessage,
            errorCode: registerResponse.statusCode,
          ),
        );

        print('❌ Registration failed: $errorMessage');
      }
    } catch (e, stackTrace) {
      // 🔴 Exception
      print('🔴 Customer register exception: $e');
      print('StackTrace: $stackTrace');

      final errorMessage = e.toString().replaceAll('Exception: ', '');

      emit(AuthRegisterFailure(message: errorMessage, errorCode: 5000));
    }
  }

  /// 📝 Đăng ký Customer bằng Google
  ///
  /// Flow:
  /// 1. Trigger Google Sign In popup
  /// 2. Lấy email, fullName, photoURL, providerId từ Firebase
  /// 3. Gọi API /users/google-register
  /// 4. Nhận RegisterResponse
  /// 5. Nếu user mới: emit AuthGoogleRegisterSuccess
  /// 6. Nếu user đã tồn tại: tự động đăng nhập luôn
  Future<void> customerRegisterWithGoogle() async {
    try {
      print('📝 [AuthCubit] Customer Google register START');

      // 1️⃣ Phát emit loading
      emit(const AuthGoogleAuthLoading(message: 'Đang đăng ký bằng Google...'));

      // 2️⃣ Trigger Google Sign In
      final firebaseAuthService = FirebaseAuthService();
      final userCredential = await firebaseAuthService.signInWithGoogle();

      if (userCredential == null || userCredential.user == null) {
        emit(
          const AuthGoogleAuthFailure(
            message: 'Đăng nhập Google thất bại',
            errorCode: 4000,
          ),
        );
        return;
      }

      final firebaseUser = userCredential.user!;
      print(
        '📝 [AuthCubit] Google sign in success - Email: ${firebaseUser.email}',
      );

      // 3️⃣ Lấy thông tin từ Firebase
      final providerId = firebaseUser.uid;
      final email = firebaseUser.email ?? '';
      final fullName = firebaseUser.displayName ?? 'User'; // Fallback nếu null
      final photoURL = firebaseUser.photoURL; // Có thể null

      // 3.5️⃣ Lấy FCM token và device type
      final fcmToken = await _fcmService.getToken();
      final deviceType = _fcmService.getDeviceType();

      // 4️⃣ Tạo request
      final registerFirebaseRequest = RegisterFirebaseRequest(
        email: email,
        providerId: providerId,
        fullName: fullName,
        photoURL: photoURL,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      // 5️⃣ Gọi API Google register
      final registerResponse = await _authRepository.customerGoogleRegister(
        registerFirebaseRequest,
      );

      print('📝 [AuthCubit] Google register response received');
      print('   Status: ${registerResponse.status}');
      print('   Message: ${registerResponse.message}');

      // 6️⃣ Kiểm tra kết quả
      if (registerResponse.status == 'SUCCESS') {
        // ✅ Đăng ký Google thành công
        print('✅ Customer Google register success');

        // Kiểm tra message để biết user mới hay đã tồn tại
        if (registerResponse.message.contains('đã tồn tại') ||
            registerResponse.message.contains('exists')) {
          // User đã tồn tại → Tự động đăng nhập
          print('   → User đã tồn tại, tự động đăng nhập...');
          await _performGoogleLogin(email, providerId);
        } else {
          // User mới → Thông báo đăng ký thành công
          emit(
            AuthGoogleRegisterSuccess(
              message: registerResponse.message,
              email: email,
            ),
          );
          print('   → User mới đã đăng ký thành công');
        }
      } else {
        // ❌ Đăng ký thất bại
        final errorMessage = registerResponse.message.isNotEmpty
            ? registerResponse.message
            : _getErrorMessage(registerResponse.statusCode);

        emit(
          AuthGoogleAuthFailure(
            message: errorMessage,
            errorCode: registerResponse.statusCode,
          ),
        );

        print('❌ Google register failed: $errorMessage');
      }
    } catch (e, stackTrace) {
      // 🔴 Exception
      print('🔴 Customer Google register exception: $e');
      print('StackTrace: $stackTrace');

      final errorMessage = e.toString().replaceAll('Exception: ', '');

      emit(AuthGoogleAuthFailure(message: errorMessage, errorCode: 5000));
    }
  }

  /// 🔐 Đăng nhập Customer bằng Google (sử dụng endpoint mới)
  ///
  /// Flow:
  /// 1. Trigger Google Sign In popup
  /// 2. Lấy email, providerId từ Firebase
  /// 3. Gọi API /users/google-login (không gửi fullName/photoURL nếu đã đăng nhập trước)
  /// 4. Nhận LoginResponse với tokens
  /// 5. Lưu cache và emit AuthAuthenticated
  Future<void> customerLoginWithGoogle() async {
    try {
      print('🔐 [AuthCubit] Customer Google login (new) START');

      // 1️⃣ Phát emit loading
      emit(
        const AuthGoogleAuthLoading(message: 'Đang đăng nhập bằng Google...'),
      );

      // 2️⃣ Trigger Google Sign In
      final firebaseAuthService = FirebaseAuthService();
      final userCredential = await firebaseAuthService.signInWithGoogle();

      if (userCredential == null || userCredential.user == null) {
        emit(
          const AuthGoogleAuthFailure(
            message: 'Đăng nhập Google thất bại',
            errorCode: 4000,
          ),
        );
        return;
      }

      final firebaseUser = userCredential.user!;
      print(
        '🔐 [AuthCubit] Google sign in success - Email: ${firebaseUser.email}',
      );

      // 3️⃣ Lấy thông tin từ Firebase
      final providerId = firebaseUser.uid;
      final email = firebaseUser.email ?? '';

      // 4️⃣ Gọi helper method để đăng nhập
      await _performGoogleLogin(email, providerId);
    } catch (e, stackTrace) {
      // 🔴 Exception
      print('🔴 Customer Google login exception: $e');
      print('StackTrace: $stackTrace');

      final errorMessage = e.toString().replaceAll('Exception: ', '');

      emit(AuthGoogleAuthFailure(message: errorMessage, errorCode: 5000));
    }
  }

  /// 🔐 Helper: Thực hiện đăng nhập Google
  ///
  /// Được gọi từ:
  /// - customerLoginWithGoogle() - Đăng nhập user đã tồn tại
  /// - customerRegisterWithGoogle() - Đăng nhập sau khi phát hiện user đã tồn tại
  Future<void> _performGoogleLogin(String email, String providerId) async {
    try {
      // Tạo request (không gửi fullName/photoURL theo yêu cầu user)
      final loginFirebaseRequest = new_firebase.LoginFirebaseRequest(
        email: email,
        providerId: providerId,
        deviceInfo: 'Web - Google Sign In',
        // fullName và photoURL không được gửi (optional)
      );

      // Gọi API Google login
      final loginResponse = await _authRepository.customerGoogleLoginNew(
        loginFirebaseRequest,
      );

      print('🔐 [_performGoogleLogin] Response received');
      print('   Code: ${loginResponse.code}');

      // Kiểm tra kết quả
      if (loginResponse.isSuccess) {
        // ✅ Đăng nhập thành công
        var userData = loginResponse.data.user;
        final accessToken = loginResponse.data.accessToken;

        // ✅ Sync addresses và favorites từ LoginResponse vào UserModel
        // (GIỐNG customerLogin thường - addresses nằm trong loginResponse.data, không phải user)
        final addresses = loginResponse.data.addresses;
        final favorites = loginResponse.data.favorites;

        if (addresses != null && addresses.isNotEmpty) {
          userData = userData.copyWith(addresses: addresses);
          print(
            '✅ [Google Login] Synced ${addresses.length} addresses from login response',
          );
        }

        if (favorites != null && favorites.isNotEmpty) {
          userData = userData.copyWith(favorites: favorites);
          print(
            '💖 [Google Login] Synced ${favorites.length} favorites from login response',
          );
        }

        print('✅ Google login success!');
        print('   User: ${userData.email}');
        print('   Role: ${userData.primaryRole}');
        print('   📍 Addresses: ${userData.addresses?.length ?? 0}');
        print('   💖 Favorites: ${userData.favorites?.length ?? 0}');

        // Emit success states
        emit(AuthLoginSuccess(loginResponse: loginResponse, user: userData));

        // 💾 Lưu session vào storage (QUAN TRỌNG!)
        await _authCache.saveLoginData(loginResponse);
        print('💾 [AuthCubit] Session saved to storage after Google login');

        emit(AuthAuthenticated(user: userData, accessToken: accessToken));

        // 🔌 Kết nối WebSocket ngay sau khi đăng nhập thành công
        _connectWebSocketAfterLogin();
        // Cập nhật AuthNotifier
        AuthNotifier.instance.setAuthenticated(true, roles: userData.roles);

        // 💰 Fetch loyalty info từ API để đảm bảo giá trị đúng
        fetchAndUpdateLoyaltyInfo();

        print('✅ Customer Google login thành công - ID: ${userData.id}');
      } else {
        // ❌ Đăng nhập thất bại
        final errorMessage = _getErrorMessage(loginResponse.code);

        emit(
          AuthGoogleAuthFailure(
            message: errorMessage,
            errorCode: loginResponse.code,
          ),
        );

        print('❌ Google login failed - Code: ${loginResponse.code}');
      }
    } catch (e) {
      print('❌ _performGoogleLogin exception: $e');
      throw e; // Re-throw để caller xử lý
    }
  }

  /// 🔄 Chuyển đổi error code thành thông báo lỗi tiếng Việt
  ///
  /// Error codes từ backend (com.greenconnect.greenconnect_api.exceptions.ErrorCode):
  ///
  /// ✅ Success:
  /// - 1000: SUCCESS
  ///
  /// ❌ Client errors (4000-4999):
  /// - 4000: BAD_REQUEST
  /// - 4001: UNAUTHORIZED
  /// - 4003: FORBIDDEN
  /// - 4004: NOT_FOUND
  ///
  /// 🔍 Validation errors (4100-4199):
  /// - 4100: VALIDATION_ERROR
  /// - 4101: USERNAME_INVALID
  /// - 4102: EMAIL_INVALID
  ///
  /// 👤 Business logic errors (4200-4299):
  /// - 4201: USER_ALREADY_EXISTS
  /// - 4202: USER_NOT_FOUND
  /// - 4203: INVALID_CREDENTIALS (Invalid username or password)
  /// - 4207: EMAIL_ALREADY_EXISTS
  /// - 4208: EXPIRED_TOKEN
  /// - 4209: INVALID_STATUS
  ///
  /// 🔐 Token & Auth errors (4420-4439):
  /// - 4420: UNAUTHENTICATED
  /// - 4421: INVALID_TOKEN
  /// - 4422: TOKEN_EXPIRED
  /// - 4423: ACCESS_TOKEN_EXPIRED
  /// - 4424: REFRESH_TOKEN_EXPIRED
  /// - 4426: USER_BANNED (legacy)
  /// - 4427: USER_INACTIVE (legacy)
  /// - 4428: ACCOUNT_DISABLED
  /// - 4429: ACCOUNT_BANNED
  /// - 4430: ACCOUNT_NOT_ACTIVATED
  /// - 4431: ACCOUNT_ALREADY_ACTIVATED
  ///
  /// 🔴 Server errors (5000+):
  /// - 5000: INTERNAL_SERVER_ERROR
  /// - 5001: DATABASE_ERROR
  String _getErrorMessage(int code) {
    switch (code) {
      // Success
      case 1000:
        return 'Đăng nhập thành công';

      // Client errors
      case 4000:
        return 'Yêu cầu không hợp lệ';
      case 4001:
      case 4420:
        return 'Chưa xác thực - vui lòng đăng nhập lại';
      case 4003:
        return 'Truy cập bị từ chối';
      case 4004:
        return 'Tài nguyên không tồn tại';

      // Validation errors
      case 4100:
        return 'Dữ liệu không hợp lệ';
      case 4101:
        return 'Tên người dùng phải có ít nhất 3 ký tự';
      case 4102:
        return 'Định dạng email không hợp lệ';

      // User related errors
      case 4201:
        return 'Tài khoản đã tồn tại';
      case 4202:
        return 'Không tìm thấy người dùng';
      case 4203:
        return 'Email hoặc mật khẩu không chính xác';
      case 4207:
        return 'Email đã được sử dụng';
      case 4208:
        return 'Token kích hoạt đã hết hạn';
      case 4209:
        return 'Trạng thái người dùng không hợp lệ';

      // Token errors
      case 4421:
        return 'Token không hợp lệ';
      case 4422:
        return 'Token đã hết hạn';
      case 4423:
        return 'Access token đã hết hạn - vui lòng refresh';
      case 4424:
        return 'Refresh token đã hết hạn - vui lòng login lại';

      // Account status errors (legacy codes)
      case 4426:
        return 'Tài khoản bị cấm - không thể đăng nhập';
      case 4427:
        return 'Tài khoản chưa được kích hoạt';

      // Account status errors (new codes - matching backend ErrorCode)
      case 4428:
        return 'Tài khoản đã bị vô hiệu hóa - vui lòng liên hệ admin';
      case 4429:
        return 'Tài khoản đã bị cấm - không thể đăng nhập';
      case 4430:
        return 'Tài khoản chưa được kích hoạt';
      case 4431:
        return 'Tài khoản đã được kích hoạt trước đó';

      // Server errors
      case 5000:
        return 'Lỗi máy chủ - vui lòng thử lại sau';
      case 5001:
        return 'Lỗi cơ sở dữ liệu - vui lòng thử lại sau';

      // Default
      default:
        return 'Lỗi không xác định - Code: $code';
    }
  }

  /// 🔍 Kiểm tra trạng thái đăng nhập hiện tại
  ///
  /// Quy trình:
  /// 1. Kiểm tra xem người dùng đã đăng nhập chưa (từ cache)
  /// 2. Nếu có: emit AuthAuthenticated với dữ liệu cached
  /// 3. Nếu không: emit AuthUnauthenticated
  Future<void> checkAuth() async {
    try {
      emit(const AuthCheckingStatus());

      // 1️⃣ Kiểm tra xem đã đăng nhập chưa
      final isLoggedIn = await _authRepository.isLoggedIn();

      if (isLoggedIn) {
        // 2️⃣ Lấy dữ liệu từ cache
        final cachedLoginData = await _authRepository.getCachedLoginData();
        if (cachedLoginData != null) {
          emit(
            AuthAuthenticated(
              user: cachedLoginData.data.user,
              accessToken: cachedLoginData.data.accessToken,
            ),
          );
        } else {
          emit(const AuthUnauthenticated());
        }
      } else {
        // 3️⃣ Chưa đăng nhập
        emit(const AuthUnauthenticated());
      }
    } catch (error) {
      emit(
        AuthLoginFailure(message: 'Lỗi kiểm tra xác thực: ${error.toString()}'),
      );
    }
  }

  /// 👤 Lấy thông tin người dùng hiện tại từ cache
  ///
  /// Returns: UserModel? (null nếu chưa đăng nhập)
  Future<UserModel?> getUser() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.user;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  /// 🗑️ Xóa CHỈ cache user-specific (giữ lại products/banners/categories cho home page)
  ///
  /// Xóa:
  /// - orders (orders_*) - Đơn hàng
  /// - cart (cart_*) - Giỏ hàng
  /// - favorites (favorites_*) - Sản phẩm yêu thích
  /// - notifications (notification_*) - Thông báo
  ///
  /// Giữ lại (public data):
  /// - products, categories, suppliers, promotions, banners, vouchers, regions, users, addresses, conversations
  Future<void> _clearUserSpecificCache() async {
    try {
      final cacheManager = CacheManager();

      // Xóa các cache user-specific theo pattern
      await cacheManager.deleteByPattern('orders_');
      await cacheManager.deleteByPattern('cart_');
      await cacheManager.deleteByPattern('favorites_');
      await cacheManager.deleteByPattern('notification_');
      await cacheManager.deleteByPattern('notifications_');

      print(
        '✅ [logout] User-specific cache cleared (orders, cart, favorites, notifications)',
      );
    } catch (e) {
      print('⚠️ [logout] Failed to clear user-specific cache: $e');
    }
  }

  /// 🔓 Đăng xuất người dùng
  ///
  /// Quy trình:
  /// 1. Xóa cache đăng nhập
  /// 2. Phát emit AuthLogoutSuccess
  /// 🚪 Đăng xuất người dùng
  ///
  /// 1. Lấy refresh token từ cache
  /// 2. Gửi logout request tới server
  /// 3. Clear cache local
  /// 4. Đăng xuất Firebase nếu có
  /// 5. Reset AuthNotifier
  /// 6. Emit AuthUnauthenticated
  Future<void> logout() async {
    try {
      print('🚪 [logout] Bắt đầu đăng xuất...');
      emit(const AuthLoading(message: 'Đang đăng xuất...'));

      // 1️⃣ Lấy refresh token và FCM token từ cache TRƯỚC KHI LÀM BẤT CỨ ĐIỀU GÌ
      final refreshToken = await _authCache.getStoredRefreshToken();

      // ✅ CRITICAL: Lấy FCM token từ NHIỀU nguồn để đảm bảo có
      String? fcmToken = await _authCache.getStoredFcmToken();
      print(
        '🔔 [logout] FCM token from AuthCache: ${fcmToken != null ? "${fcmToken.substring(0, 20)}..." : "NULL"}',
      );

      // Nếu không có trong AuthCache, thử lấy từ FCMService
      if (fcmToken == null || fcmToken.isEmpty) {
        print('⚠️ [logout] FCM token not in AuthCache, trying FCMService...');
        fcmToken = await _fcmService.getToken();
        print(
          '🔔 [logout] FCM token from FCMService: ${fcmToken != null ? "${fcmToken.substring(0, 20)}..." : "NULL"}',
        );
      }

      if (refreshToken == null || refreshToken.isEmpty) {
        print('⚠️ [logout] No refresh token found, clear cache anyway');
        await _authRepository.clearLoginData();
        await _fcmService.clearToken(); // Xóa FCM token local
        AuthNotifier.instance.reset();
        emit(const AuthLogoutSuccess());
        emit(const AuthUnauthenticated());
        return;
      }

      // 2️⃣ Tạo logout request với FCM token
      final logoutRequest = LogoutRequest(
        refreshToken: refreshToken,
        fcmToken: fcmToken, // ✅ Gửi FCM token lên server để xóa
        deviceInfo: null,
      );

      print('📤 [logout] Logout request:');
      print('   - refreshToken: ${refreshToken.substring(0, 20)}...');
      print(
        '   - fcmToken: ${fcmToken != null ? "${fcmToken.substring(0, 20)}..." : "NULL"}',
      );

      // 3️⃣ Gọi API logout TRƯỚC KHI clear bất kỳ cache nào
      print('[logout] Calling logout API...');
      final response = await _authRepository.logout(logoutRequest);

      print('[logout] Server response: ${response.code} - ${response.message}');

      // 💬 ⭐ CLEANUP: Disconnect WebSocket khi logout
      print('[logout] Disconnecting WebSocket...');
      try {
        _webSocketService.disconnect();
        print('✅ [logout] WebSocket disconnected successfully');
      } catch (wsError) {
        print('⚠️ [logout] Failed to disconnect WebSocket: $wsError');
      }

      // � ⭐ CLEANUP: Clear ConversationListCubit state và subscriptions
      print('[logout] Clearing ConversationListCubit...');
      try {
        await getGlobalConversationListCubit().clearForLogout();
        print('✅ [logout] ConversationListCubit cleared successfully');
      } catch (convError) {
        print('⚠️ [logout] Failed to clear ConversationListCubit: $convError');
      }

      // �🔔 ⭐ CLEANUP: Xóa FCM token khi logout (QUAN TRỌNG!)
      // 💬 ⭐ CLEANUP: Clear ChatCubit state (Customer chat)
      print('[logout] Clearing ChatCubit...');
      try {
        getGlobalChatCubit().clearForLogout();
        print('✅ [logout] ChatCubit cleared successfully');
      } catch (chatError) {
        print('⚠️ [logout] Failed to clear ChatCubit: $chatError');
      }

      // 🔔 ⭐ CLEANUP: Xóa FCM token khi logout (QUAN TRỌNG!)
      print('[logout] Clearing FCM token...');
      try {
        await _fcmService.clearToken();
        print('✅ [logout] FCM token cleared successfully');
      } catch (fcmError) {
        print('⚠️ [logout] Failed to clear FCM token: $fcmError');
      }

      // 🤖 ⭐ CLEANUP: Xóa AI Chat cache khi logout
      print('[logout] Clearing AI Chat cache...');
      try {
        getGlobalAiChatCubit().clearCache();
        print('✅ [logout] AI Chat cache cleared successfully');
      } catch (aiChatError) {
        print('⚠️ [logout] Failed to clear AI Chat cache: $aiChatError');
      }

      // 🔔 ⭐ CLEANUP: Xóa Notification cache khi logout
      print('[logout] Clearing Notification cache...');
      try {
        await getGlobalNotificationCubit().clearCache();
        print('✅ [logout] Notification cache cleared successfully');
      } catch (notificationError) {
        print(
          '⚠️ [logout] Failed to clear Notification cache: $notificationError',
        );
      }

      // 👤 ⭐ CLEANUP: Reset Profile cubit khi logout
      print('[logout] Resetting Profile cubit...');
      try {
        getGlobalProfileCubit().reset();
        print('✅ [logout] Profile cubit reset successfully');
      } catch (profileError) {
        print('⚠️ [logout] Failed to reset Profile cubit: $profileError');
      }

      // 🗑️ ⭐ CLEANUP: Xóa HẾT cache (login data, tokens, FCM)
      print('[logout] Clearing all cache data...');
      try {
        await _authRepository.clearLoginData();

        // ✅ Xóa CHỈ user-specific cache (giữ products/banners/categories cho home page)
        await _clearUserSpecificCache();

        print('✅ [logout] All cache cleared successfully');
      } catch (cacheError) {
        print('⚠️ [logout] Failed to clear cache: $cacheError');
      }

      // 4️⃣ Đăng xuất Firebase nếu đang đăng nhập
      final firebaseService = FirebaseAuthService();
      final currentUser = firebaseService.getCurrentUser();
      if (currentUser != null) {
        print('[logout] Signing out from Firebase...');
        await firebaseService.signOut();
        print('✅ [logout] Firebase signed out');
      }

      // 5️⃣ Reset AuthNotifier TRƯỚC KHI emit
      print('[logout] Resetting AuthNotifier...');
      AuthNotifier.instance.reset();

      // 6️⃣ Emit success và unauthenticated state
      emit(const AuthLogoutSuccess());
      emit(const AuthUnauthenticated());

      print('✅ [logout] Đăng xuất thành công - ALL CACHE CLEARED');
    } catch (error) {
      print('❌ [logout] Lỗi: $error');

      // ⚠️ DÙ CÓ LỖI VẪN PHẢI CLEAR HẾT CACHE
      print('[logout] Force clearing all data despite error...');

      try {
        // Xóa FCM token
        await _fcmService.clearToken();
        print('✅ [logout] FCM token cleared');
      } catch (fcmError) {
        print('⚠️ [logout] FCM clear failed: $fcmError');
      }

      try {
        // Xóa AI Chat cache
        getGlobalAiChatCubit().clearCache();
        print('✅ [logout] AI Chat cache cleared');
      } catch (aiChatError) {
        print('⚠️ [logout] AI Chat clear failed: $aiChatError');
      }

      try {
        // Xóa Notification cache
        await getGlobalNotificationCubit().clearCache();
        print('✅ [logout] Notification cache cleared');
      } catch (notificationError) {
        print('⚠️ [logout] Notification clear failed: $notificationError');
      }

      try {
        // Reset Profile cubit
        getGlobalProfileCubit().reset();
        print('✅ [logout] Profile cubit reset');
      } catch (profileError) {
        print('⚠️ [logout] Profile reset failed: $profileError');
      }

      try {
        // Xóa login data
        await _authRepository.clearLoginData();
        print('✅ [logout] Login data cleared');

        // ✅ Xóa CHỈ user-specific cache (giữ products/banners/categories)
        await _clearUserSpecificCache();
      } catch (clearError) {
        print('⚠️ [logout] Cache clear failed: $clearError');
      }

      try {
        // Disconnect WebSocket
        _webSocketService.disconnect();
        print('✅ [logout] WebSocket disconnected');
      } catch (wsError) {
        print('⚠️ [logout] WebSocket disconnect failed: $wsError');
      }

      try {
        // Clear ConversationListCubit
        await getGlobalConversationListCubit().clearForLogout();
        print('✅ [logout] ConversationListCubit cleared');
      } catch (convError) {
        print('⚠️ [logout] ConversationListCubit clear failed: $convError');
      }

      try {
        // Clear ChatCubit
        getGlobalChatCubit().clearForLogout();
        print('✅ [logout] ChatCubit cleared');
      } catch (chatError) {
        print('⚠️ [logout] ChatCubit clear failed: $chatError');
      }

      try {
        // Đăng xuất Firebase
        final firebaseService = FirebaseAuthService();
        await firebaseService.signOut();
        print('✅ [logout] Firebase signed out');
      } catch (fbError) {
        print('⚠️ [logout] Firebase signout failed: $fbError');
      }

      // Reset AuthNotifier
      AuthNotifier.instance.reset();

      // Emit states (bắt buộc để UI biết đã logout)
      emit(const AuthLogoutSuccess());
      emit(const AuthUnauthenticated());

      print('✅ [logout] Force logout completed despite errors');
    }
  }

  /// 📌 Lấy access token từ cache
  ///
  /// Returns: String? (null nếu chưa đăng nhập)
  Future<String?> getAccessToken() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.accessToken;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  /// 📌 Lấy refresh token từ cache
  ///
  /// Returns: String? (null nếu chưa đăng nhập)
  Future<String?> getRefreshToken() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.refreshToken;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  /// 👥 Kiểm tra xem người dùng có phải admin không
  ///
  /// Returns: bool
  Future<bool> isAdmin() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        final user = cachedLoginData.data.user;
        return user.isAdmin;
      }
      return false;
    } catch (error) {
      return false;
    }
  }

  /// 👥 Kiểm tra xem người dùng có phải staff không
  ///
  /// Returns: bool
  Future<bool> isStaff() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        final user = cachedLoginData.data.user;
        return user.isStaff;
      }
      return false;
    } catch (error) {
      return false;
    }
  }

  /// 🎭 Lấy role chính của người dùng
  ///
  /// Returns: String? (null nếu chưa đăng nhập)
  Future<String?> getPrimaryRole() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.user.primaryRole;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  /// 🎭 Lấy tất cả role của người dùng
  ///
  /// Returns: List<String> (rỗng nếu chưa đăng nhập)
  Future<List<String>> getRoles() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.user.roles;
      }
      return [];
    } catch (error) {
      return [];
    }
  }

  /// 📧 Lấy email người dùng từ cache
  ///
  /// Returns: String? (null nếu chưa đăng nhập)
  Future<String?> getUserEmail() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.user.email;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  /// 🖼️ Lấy avatar URL của người dùng từ cache
  ///
  /// Returns: String? (null nếu chưa đăng nhập hoặc không có avatar)
  Future<String?> getAvatarUrl() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.user.avatarUrl;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  /// 📌 Lấy ID người dùng từ cache
  ///
  /// Returns: String? (null nếu chưa đăng nhập)
  Future<String?> getUserId() async {
    try {
      final cachedLoginData = await _authRepository.getCachedLoginData();
      if (cachedLoginData != null) {
        return cachedLoginData.data.userId;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  // ============================================
  // 🔐 Forgot Password Flow
  // ============================================

  /// 📧 Gửi OTP đến email người dùng (Bước 1)
  ///
  /// Flow:
  /// 1. Validate email
  /// 2. Gọi API /forgot-password/send-otp
  /// 3. Nhận response với status SUCCESS/ERROR
  /// 4. Emit AuthForgotPasswordOtpSent nếu thành công
  /// 5. Rate limiting: 3 phút giữa các lần gửi
  Future<void> sendOtpForForgotPassword(String email) async {
    try {
      print('📧 [AuthCubit] Gửi OTP cho forgot password: $email');

      // 1️⃣ Phát emit loading
      emit(const AuthForgotPasswordLoading(message: 'Đang gửi mã xác thực...'));

      // 2️⃣ Gọi API gửi OTP
      final response = await _authRepository.sendOtpForForgotPassword(email);

      print('📧 [AuthCubit] Send OTP response received');
      print('   Status: ${response['status']}');
      print('   Message: ${response['message']}');

      // 3️⃣ Kiểm tra kết quả
      if (response['status'] == 'SUCCESS') {
        // ✅ Gửi OTP thành công
        print('✅ Send OTP success');

        emit(
          AuthForgotPasswordOtpSent(
            email: email,
            message: response['message'] ?? 'Mã xác thực đã được gửi đến email',
          ),
        );

        print('✅ OTP đã gửi tới email: $email');
      } else {
        // ❌ Gửi OTP thất bại
        final errorMessage = response['message'] ?? 'Gửi mã xác thực thất bại';

        emit(AuthForgotPasswordFailure(message: errorMessage, errorCode: 4000));

        print('❌ Send OTP failed: $errorMessage');
      }
    } catch (e, stackTrace) {
      // 🔴 Exception
      print('🔴 Send OTP exception: $e');
      print('StackTrace: $stackTrace');

      final errorMessage = e.toString().replaceAll('Exception: ', '');

      emit(AuthForgotPasswordFailure(message: errorMessage, errorCode: 5000));
    }
  }

  /// ✅ Xác thực OTP (Bước 2)
  ///
  /// Flow:
  /// 1. Validate email và OTP
  /// 2. Gọi API /forgot-password/verify-otp
  /// 3. Nhận response với success = true/false
  /// 4. Emit AuthForgotPasswordOtpVerified nếu thành công
  /// 5. Cho phép user chuyển sang bước đổi mật khẩu
  Future<void> verifyOtpForForgotPassword(String email, String otp) async {
    try {
      print('✅ [AuthCubit] Xác thực OTP cho forgot password');
      print('   Email: $email');
      print('   OTP: $otp');

      // 1️⃣ Phát emit loading
      emit(const AuthForgotPasswordLoading(message: 'Đang xác thực mã OTP...'));

      // 2️⃣ Gọi API verify OTP
      final response = await _authRepository.verifyOtpForForgotPassword(
        email,
        otp,
      );

      print('✅ [AuthCubit] Verify OTP response received');
      print('   Success: ${response['success']}');
      print('   Message: ${response['message']}');

      // 3️⃣ Kiểm tra kết quả
      if (response['success'] == true) {
        // ✅ OTP hợp lệ
        print('✅ OTP verified successfully');

        emit(
          AuthForgotPasswordOtpVerified(
            email: email,
            message:
                response['message'] ??
                'Mã OTP hợp lệ. Bạn có thể đặt lại mật khẩu.',
          ),
        );

        print('✅ OTP hợp lệ cho email: $email');
      } else {
        // ❌ OTP không hợp lệ
        final errorMessage =
            response['message'] ?? 'Mã OTP không chính xác hoặc đã hết hạn';

        emit(AuthForgotPasswordFailure(message: errorMessage, errorCode: 4001));

        print('❌ Verify OTP failed: $errorMessage');
      }
    } catch (e, stackTrace) {
      // 🔴 Exception
      print('🔴 Verify OTP exception: $e');
      print('StackTrace: $stackTrace');

      final errorMessage = e.toString().replaceAll('Exception: ', '');

      emit(AuthForgotPasswordFailure(message: errorMessage, errorCode: 5000));
    }
  }

  /// 🔐 Đặt lại mật khẩu (Bước 3)
  ///
  /// Flow:
  /// 1. Validate OTP và newPassword
  /// 2. Gọi API /forgot-password/reset-password
  /// 3. Nhận response với status SUCCESS/ERROR
  /// 4. Emit AuthForgotPasswordSuccess nếu thành công
  Future<void> resetPasswordWithOtp(
    String email,
    String otp,
    String newPassword,
  ) async {
    try {
      print('🔐 [AuthCubit] Reset password với OTP');
      print('   Email: $email');
      print('   OTP: $otp');

      // 1️⃣ Phát emit loading
      emit(
        const AuthForgotPasswordLoading(message: 'Đang cập nhật mật khẩu...'),
      );

      // 2️⃣ Gọi API reset password
      final response = await _authRepository.resetPasswordWithOtp(
        email,
        otp,
        newPassword,
      );

      print('🔐 [AuthCubit] Reset password response received');
      print('   Status: ${response['status']}');
      print('   Message: ${response['message']}');

      // 3️⃣ Kiểm tra kết quả
      if (response['status'] == 'SUCCESS') {
        // ✅ Reset password thành công
        print('✅ Reset password success');

        emit(
          AuthForgotPasswordSuccess(
            message: response['message'] ?? 'Đặt lại mật khẩu thành công',
          ),
        );

        print('✅ Reset password thành công cho email: $email');
      } else {
        // ❌ Reset password thất bại
        final errorMessage = response['message'] ?? 'Đặt lại mật khẩu thất bại';

        emit(AuthForgotPasswordFailure(message: errorMessage, errorCode: 4000));

        print('❌ Reset password failed: $errorMessage');
      }
    } catch (e, stackTrace) {
      // 🔴 Exception
      print('🔴 Reset password exception: $e');
      print('StackTrace: $stackTrace');

      final errorMessage = e.toString().replaceAll('Exception: ', '');

      emit(AuthForgotPasswordFailure(message: errorMessage, errorCode: 5000));
    }
  }

  // ============================================
  // 👤 Profile Update Cache Sync
  // ============================================

  /// 🔄 Cập nhật user profile trong AuthCubit cache
  ///
  /// Được gọi từ UserProfileCubit sau khi update profile thành công
  /// để đồng bộ dữ liệu mới vào AuthCubit cache
  ///
  /// Flow:
  /// 1. Kiểm tra state hiện tại là AuthAuthenticated
  /// 2. Emit state mới với user data đã update
  /// 3. ✅ LƯU VÀO CACHE VÀ SECURE STORAGE (dùng saveLoginData như khi đăng nhập)
  void updateUserProfile(UserModel updatedUser) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      final currentUser = currentState.user;

      print('🔄 [AuthCubit] Updating user profile cache');
      print('   User ID: ${updatedUser.id}');
      print('   Name: ${updatedUser.fullName}');
      print('   Email: ${updatedUser.email}');
      print('   Avatar: ${updatedUser.avatarUrl}');
      print('   Payment Method: ${updatedUser.preferredPaymentMethod}');
      print(
        '   Addresses from API: ${updatedUser.addresses?.length ?? 'NULL'}',
      );
      print(
        '   Addresses in cache: ${currentUser.addresses?.length ?? 'NULL'}',
      );

      // ✅ QUAN TRỌNG: Giữ lại addresses và favorites từ cache nếu API không trả về
      // API update profile thường chỉ trả về các field đã update, không có addresses
      final mergedUser = updatedUser.copyWith(
        addresses: updatedUser.addresses ?? currentUser.addresses,
        favorites: updatedUser.favorites ?? currentUser.favorites,
      );

      print('   Merged addresses: ${mergedUser.addresses?.length ?? 'NULL'}');

      // ✅ BƯỚC 1: Lấy LoginResponse cũ từ storage và update user
      try {
        final oldLoginData = await _authCache.getLoginData();

        if (oldLoginData != null) {
          // ✅ Giữ lại addresses từ storage nếu mergedUser không có
          final addressesToSave =
              mergedUser.addresses ?? oldLoginData.data.addresses;
          final favoritesToSave =
              mergedUser.favorites ?? oldLoginData.data.favorites;

          print('   Addresses to save: ${addressesToSave?.length ?? 'NULL'}');

          // Tạo LoginData mới với user đã update (giữ nguyên tokens và metadata)
          final updatedLoginData = LoginData(
            userId: mergedUser.id,
            accessToken: oldLoginData.data.accessToken,
            accessTokenExpiresIn: oldLoginData.data.accessTokenExpiresIn,
            refreshToken: oldLoginData.data.refreshToken,
            refreshTokenExpiresIn: oldLoginData.data.refreshTokenExpiresIn,
            tokenType: oldLoginData.data.tokenType,
            issuedAt: oldLoginData.data.issuedAt,
            user: mergedUser.copyWith(
              addresses: addressesToSave,
              favorites: favoritesToSave,
            ),
            addresses: addressesToSave,
            favorites: favoritesToSave,
          );

          // Tạo LoginResponse mới
          final updatedLoginResponse = LoginResponse(
            code: oldLoginData.code,
            message: oldLoginData.message,
            data: updatedLoginData,
          );

          // ✅ Lưu vào cache + secure storage (GIỐNG KHI ĐĂNG NHẬP)
          await _authCache.saveLoginData(updatedLoginResponse);
          print(
            '💾 [AuthCubit] Saved to cache and secure storage via saveLoginData',
          );

          // ✅ BƯỚC 2: Emit new state with merged user (có addresses)
          emit(
            AuthAuthenticated(
              user: mergedUser.copyWith(
                addresses: addressesToSave,
                favorites: favoritesToSave,
              ),
              accessToken: currentState.accessToken,
            ),
          );
        } else {
          print(
            '⚠️ [AuthCubit] No old login data found, skip saving to storage',
          );

          // Vẫn emit state mới với merged user
          emit(
            AuthAuthenticated(
              user: mergedUser,
              accessToken: currentState.accessToken,
            ),
          );
        }
      } catch (e) {
        print('⚠️ [AuthCubit] Failed to save to storage: $e');

        // Vẫn emit state mới với merged user
        emit(
          AuthAuthenticated(
            user: mergedUser,
            accessToken: currentState.accessToken,
          ),
        );
      }

      print('✅ [AuthCubit] User profile cache updated and persisted');
    } else {
      print('⚠️ [AuthCubit] Cannot update profile - user not authenticated');
    }
  }

  /// ✅ Cập nhật addresses cache
  ///
  /// Được gọi từ UserProfileCubit sau khi load/create/update/delete addresses
  /// để đồng bộ danh sách addresses vào AuthCubit cache
  ///
  /// Flow:
  /// 1. Kiểm tra state hiện tại là AuthAuthenticated
  /// 2. Update user.addresses với copyWith
  /// 3. Emit state mới → Cache tự động sync
  Future<void> updateAddresses(List<dynamic> addresses) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      final currentUser = currentState.user;

      print('✅ [AuthCubit] Updating addresses cache');
      print('   User: ${currentUser.email}');
      print('   Addresses count: ${addresses.length}');

      // ✅ BƯỚC 1: Emit new state with updated addresses
      final updatedUser = currentUser.copyWith(addresses: addresses);
      emit(
        AuthAuthenticated(
          user: updatedUser,
          accessToken: currentState.accessToken,
        ),
      );

      print('✅ [AuthCubit] Addresses cache updated in state');

      // ✅ BƯỚC 2: Lưu vào SecureStorage (giống updateUserProfile pattern)
      try {
        final oldLoginData = await _authCache.getLoginData();

        if (oldLoginData != null) {
          // Tạo LoginData mới với user đã update addresses (giữ nguyên tokens)
          final newLoginData = LoginData(
            userId: oldLoginData.data.userId,
            accessToken: oldLoginData.data.accessToken,
            accessTokenExpiresIn: oldLoginData.data.accessTokenExpiresIn,
            refreshToken: oldLoginData.data.refreshToken,
            refreshTokenExpiresIn: oldLoginData.data.refreshTokenExpiresIn,
            tokenType: oldLoginData.data.tokenType,
            issuedAt: oldLoginData.data.issuedAt,
            user: updatedUser, // ✅ User đã có addresses mới
            addresses:
                addresses, // ✅ FIXED: Dùng addresses từ parameter, không phải updatedUser.addresses
            favorites: oldLoginData.data.favorites,
          );

          final updatedLoginResponse = LoginResponse(
            code: oldLoginData.code,
            message: oldLoginData.message,
            data: newLoginData,
          );

          // Lưu vào SecureStorage
          await _authCache.saveLoginData(updatedLoginResponse);
          print('✅ [AuthCubit] Addresses saved to SecureStorage');

          // ✅ VERIFY: Đọc lại từ SecureStorage để confirm
          final verifyData = await _authCache.getLoginData();
          if (verifyData != null) {
            final verifyAddresses = verifyData.data.addresses;
            print(
              '   🔍 Verify: SecureStorage has ${verifyAddresses?.length ?? 0} addresses',
            );
            if (verifyAddresses?.length == addresses.length) {
              print('   ✅ VERIFIED: SecureStorage sync SUCCESS!');
            } else {
              print(
                '   ❌ MISMATCH: Expected ${addresses.length}, got ${verifyAddresses?.length ?? 0}',
              );
            }
          }
        } else {
          print('⚠️ [AuthCubit] No login data found in storage');
        }
      } catch (e) {
        print('❌ [AuthCubit] Error saving addresses to storage: $e');
        // Không throw - state đã được update, chỉ SecureStorage fail
      }
    } else {
      print('⚠️ [AuthCubit] Cannot update addresses - user not authenticated');
    }
  }

  /// 📍 Load danh sách địa chỉ từ cache
  /// ✅ Addresses đã có sẵn từ login response
  /// Được gọi từ UserProfileCubit để lấy addresses
  List<dynamic> getAddresses() {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      return currentUser.addresses ?? [];
    }
    return [];
  }

  // ============================================
  // 💖 Favorite Management Methods
  // ============================================

  /// 💖 Thêm sản phẩm vào danh sách yêu thích
  ///
  /// Flow:
  /// 1. Lấy userId từ current user
  /// 2. Gọi API thêm favorite
  /// 3. Update favorites cache trong AuthCubit
  /// 4. Emit state mới
  Future<void> addFavorite(String productId) async {
    try {
      print('💖 [addFavorite] Thêm sản phẩm $productId vào yêu thích');

      // Lấy userId từ state
      final userId = await getUserId();
      if (userId == null) {
        print('❌ [addFavorite] User chưa đăng nhập');
        throw Exception('User chưa đăng nhập');
      }

      // Gọi API thêm favorite
      await _authRepository.addFavorite(userId, productId);

      // ✅ Update favorites cache SILENTLY - không emit state để tránh trigger reload
      // FavoritesCubit đã handle optimistic UI update rồi
      if (state is AuthAuthenticated) {
        final currentState = state as AuthAuthenticated;
        final currentFavorites = currentState.user.favorites ?? [];

        // Thêm favorite mới vào list
        final updatedFavorites = [
          ...currentFavorites,
          {'productId': productId},
        ];

        final updatedUser = currentState.user.copyWith(
          favorites: updatedFavorites,
        );

        // ⚠️ KHÔNG emit state ở đây để tránh trigger các BlocBuilder khác rebuild
        // Chỉ lưu vào persistent storage để F5 không mất
        print('✅ [addFavorite] API thành công, cập nhật cache âm thầm');

        // 🔥 CRITICAL: Lưu vào persistent storage để F5 không mất
        try {
          final loginData = await _authCache.getLoginData();
          if (loginData != null) {
            final updatedLoginData = LoginResponse(
              code: loginData.code,
              message: loginData.message,
              data: LoginData(
                userId: loginData.data.userId,
                accessToken: currentState.accessToken,
                accessTokenExpiresIn: loginData.data.accessTokenExpiresIn,
                refreshToken: loginData.data.refreshToken,
                refreshTokenExpiresIn: loginData.data.refreshTokenExpiresIn,
                tokenType: loginData.data.tokenType,
                issuedAt: loginData.data.issuedAt,
                user: updatedUser,
                addresses: loginData.data.addresses,
                favorites: updatedFavorites, // 💖 Update favorites
              ),
            );
            await _authCache.saveLoginData(updatedLoginData);
            print('💾 [addFavorite] Đã lưu favorites vào SecureStorage');
          }
        } catch (e) {
          print('⚠️ [addFavorite] Lỗi khi lưu cache: $e');
        }
      }
    } catch (e, stackTrace) {
      print('❌ [addFavorite] Lỗi: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// 💖 Xóa sản phẩm khỏi danh sách yêu thích
  ///
  /// Flow:
  /// 1. Lấy userId từ current user
  /// 2. Gọi API xóa favorite
  /// 3. Update favorites cache trong AuthCubit
  /// 4. Emit state mới
  Future<void> removeFavorite(String productId) async {
    try {
      print('💖 [removeFavorite] Xóa sản phẩm $productId khỏi yêu thích');

      // Lấy userId từ state
      final userId = await getUserId();
      if (userId == null) {
        print('❌ [removeFavorite] User chưa đăng nhập');
        throw Exception('User chưa đăng nhập');
      }

      // Gọi API xóa favorite
      await _authRepository.removeFavorite(userId, productId);

      // ✅ Update favorites cache SILENTLY - không emit state để tránh trigger reload
      // FavoritesCubit đã handle optimistic UI update rồi
      if (state is AuthAuthenticated) {
        final currentState = state as AuthAuthenticated;
        final currentFavorites = currentState.user.favorites ?? [];

        // Xóa favorite khỏi list
        final updatedFavorites = currentFavorites
            .where((fav) => fav['productId'] != productId)
            .toList();

        final updatedUser = currentState.user.copyWith(
          favorites: updatedFavorites,
        );

        // ⚠️ KHÔNG emit state ở đây để tránh trigger các BlocBuilder khác rebuild
        // Chỉ lưu vào persistent storage để F5 không mất
        print('✅ [removeFavorite] API thành công, cập nhật cache âm thầm');

        // 🔥 CRITICAL: Lưu vào persistent storage để F5 không mất
        try {
          final loginData = await _authCache.getLoginData();
          if (loginData != null) {
            final updatedLoginData = LoginResponse(
              code: loginData.code,
              message: loginData.message,
              data: LoginData(
                userId: loginData.data.userId,
                accessToken: currentState.accessToken,
                accessTokenExpiresIn: loginData.data.accessTokenExpiresIn,
                refreshToken: loginData.data.refreshToken,
                refreshTokenExpiresIn: loginData.data.refreshTokenExpiresIn,
                tokenType: loginData.data.tokenType,
                issuedAt: loginData.data.issuedAt,
                user: updatedUser,
                addresses: loginData.data.addresses,
                favorites: updatedFavorites, // 💖 Update favorites
              ),
            );
            await _authCache.saveLoginData(updatedLoginData);
            print('💾 [removeFavorite] Đã lưu favorites vào SecureStorage');
          }
        } catch (e) {
          print('⚠️ [removeFavorite] Lỗi khi lưu cache: $e');
        }
      }
    } catch (e, stackTrace) {
      print('❌ [removeFavorite] Lỗi: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// 💖 Kiểm tra sản phẩm có trong danh sách yêu thích không
  ///
  /// Returns: true nếu sản phẩm đã được yêu thích, false nếu chưa
  bool isFavorite(String productId) {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      final favorites = currentUser.favorites ?? [];

      return favorites.any((fav) => fav['productId'] == productId);
    }
    return false;
  }

  /// 💖 Lấy danh sách productId yêu thích
  ///
  /// Returns: List<String> chứa các productId
  List<String> getFavoriteProductIds() {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      final favorites = currentUser.favorites ?? [];

      return favorites
          .map((fav) => fav['productId'] as String?)
          .where((id) => id != null)
          .cast<String>()
          .toList();
    }
    return [];
  }

  /// 💖 Lấy số lượng sản phẩm yêu thích
  ///
  /// Returns: int số lượng favorites
  int getFavoriteCount() {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      return currentUser.favorites?.length ?? 0;
    }
    return 0;
  }

  /// 💖 Lấy danh sách sản phẩm yêu thích từ API (SWR Pattern)
  ///
  /// **Delegates to AuthRepository.getFavoriteProducts**
  /// - Repository handles SWR: cache-first, background revalidate
  /// - Returns PageResponse structure
  ///
  /// [userId] ID của user (UUID)
  /// [page] Số trang (default: 0)
  /// [size] Số items mỗi trang (default: 10)
  ///
  /// Returns: {data: PageResponse, code: 1000, message: '...'}
  Future<Map<String, dynamic>> getFavoriteProducts({
    required String userId,
    int page = 0,
    int size = 10,
  }) async {
    print(
      '💖 [AuthCubit.getFavoriteProducts] userId=$userId, page=$page, size=$size',
    );

    try {
      final response = await _authRepository.getFavoriteProducts(
        userId: userId,
        page: page,
        size: size,
      );

      print('✅ [AuthCubit.getFavoriteProducts] Success');
      return response as Map<String, dynamic>;
    } catch (e, stackTrace) {
      print('❌ [AuthCubit.getFavoriteProducts] Error: $e');
      print('   Stack: $stackTrace');
      rethrow;
    }
  }

  /// 💖 Lấy danh sách IDs yêu thích (nhẹ hơn - không phân trang)
  ///
  /// **⚡ OPTIMIZED: Chỉ lấy IDs, không lấy toàn bộ thông tin sản phẩm**
  ///
  /// [userId] ID của user (UUID)
  ///
  /// Returns: {code: 1000, data: [{id: "...", productId: "..."}]}
  Future<Map<String, dynamic>> getFavoriteIds(String userId) async {
    print('💖 [AuthCubit.getFavoriteIds] userId=$userId');

    try {
      final response = await _authRepository.getFavoriteIds(userId);

      print('✅ [AuthCubit.getFavoriteIds] Success');
      return response as Map<String, dynamic>;
    } catch (e, stackTrace) {
      print('❌ [AuthCubit.getFavoriteIds] Error: $e');
      print('   Stack: $stackTrace');
      rethrow;
    }
  }

  /// ✅ Cập nhật favorites cache
  ///
  /// Được gọi khi cần sync lại favorites từ server
  void updateFavorites(List<dynamic> favorites) {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      final currentUser = currentState.user;

      print('✅ [AuthCubit] Updating favorites cache');
      print('   User: ${currentUser.email}');
      print('   Favorites count: ${favorites.length}');

      final updatedUser = currentUser.copyWith(favorites: favorites);
      emit(
        AuthAuthenticated(
          user: updatedUser,
          accessToken: currentState.accessToken,
        ),
      );

      print('✅ [AuthCubit] Favorites cache updated');
    } else {
      print('⚠️ [AuthCubit] Cannot update favorites - user not authenticated');
    }
  }

  /// 💰 Fetch và cập nhật loyalty info từ API
  ///
  /// Gọi endpoint GET /users/{userId}/loyalty-info để lấy dữ liệu mới nhất
  /// và cập nhật vào AuthCubit state + SecureStorage
  /// ✅ CHỈ cập nhật 2 trường: loyaltyPoints và totalPaymentAmount
  /// ✅ CHỈ cập nhật nếu API trả về giá trị hợp lệ (không null và response success)
  Future<void> fetchAndUpdateLoyaltyInfo() async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      final userId = currentState.user.id;
      final currentLoyaltyPoints = currentState.user.loyaltyPoints;
      final currentTotalPayment = currentState.user.totalPaymentAmount;

      print('💰 [AuthCubit] Fetching loyalty info from API for user: $userId');
      print('   Current Loyalty Points: $currentLoyaltyPoints');
      print('   Current Total Payment: $currentTotalPayment');

      try {
        final response = await _userRepository.getUserLoyaltyInfo(userId);

        if (response.success && response.data != null) {
          // ✅ Lấy giá trị từ API, nếu null thì giữ giá trị cũ
          final apiLoyaltyPoints = response.data!['loyaltyPoints'];
          final apiTotalPaymentAmount = response.data!['totalPaymentAmount'];

          print('✅ [AuthCubit] Loyalty API raw response:');
          print(
            '   API Loyalty Points: $apiLoyaltyPoints (type: ${apiLoyaltyPoints.runtimeType})',
          );
          print(
            '   API Total Payment: $apiTotalPaymentAmount (type: ${apiTotalPaymentAmount.runtimeType})',
          );

          // ✅ Chỉ cập nhật nếu API trả về giá trị không null
          final newLoyaltyPoints = (apiLoyaltyPoints != null)
              ? (apiLoyaltyPoints as num).toDouble()
              : currentLoyaltyPoints;
          final newTotalPaymentAmount = (apiTotalPaymentAmount != null)
              ? (apiTotalPaymentAmount as num).toDouble()
              : currentTotalPayment;

          print('   Final Loyalty Points: $newLoyaltyPoints');
          print('   Final Total Payment: $newTotalPaymentAmount');

          // Cập nhật state và cache (chỉ 2 trường này)
          await updateUserLoyaltyInfo(
            loyaltyPoints: newLoyaltyPoints,
            totalPaymentAmount: newTotalPaymentAmount ?? 0.0,
          );
        } else {
          print(
            '❌ [AuthCubit] Failed to fetch loyalty info: ${response.message}',
          );
          print('   ⚠️ Keeping current values - not updating');
        }
      } catch (e) {
        print('❌ [AuthCubit] Error fetching loyalty info: $e');
        print('   ⚠️ Keeping current values - not updating');
      }
    } else {
      print(
        '⚠️ [AuthCubit] Cannot fetch loyalty info - user not authenticated',
      );
    }
  }

  /// 💰 Cập nhật loyalty points và total payment amount
  ///
  /// Được gọi sau khi đặt hàng thành công để cập nhật số tiền tích lũy và tổng tiền mua
  /// ✅ Lưu vào cả memory (AuthCubit state) và SecureStorage (AuthCacheService)
  /// ✅ CHỈ cập nhật 2 trường: loyaltyPoints và totalPaymentAmount - không làm ảnh hưởng các trường khác
  Future<void> updateUserLoyaltyInfo({
    required double loyaltyPoints,
    required double totalPaymentAmount,
  }) async {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      final currentUser = currentState.user;

      print('💰 [AuthCubit] Updating loyalty info (only 2 fields)');
      print('   User: ${currentUser.email}');
      print('   OLD Loyalty Points: ${currentUser.loyaltyPoints}');
      print('   OLD Total Payment: ${currentUser.totalPaymentAmount}');
      print('   NEW Loyalty Points: $loyaltyPoints');
      print('   NEW Total Payment: $totalPaymentAmount');

      // ✅ copyWith chỉ cập nhật 2 trường, giữ nguyên tất cả trường khác
      final updatedUser = currentUser.copyWith(
        loyaltyPoints: loyaltyPoints,
        totalPaymentAmount: totalPaymentAmount,
      );

      emit(
        AuthAuthenticated(
          user: updatedUser,
          accessToken: currentState.accessToken,
        ),
      );

      print('✅ [AuthCubit] Loyalty info updated in memory');

      // ✅ Lưu vào SecureStorage (chỉ 2 trường, không ảnh hưởng các trường khác)
      try {
        await _authCache.updateLoyaltyInfo(
          loyaltyPoints: loyaltyPoints,
          totalPaymentAmount: totalPaymentAmount,
        );
        print('✅ [AuthCubit] Loyalty info saved to SecureStorage');
      } catch (e) {
        print(
          '⚠️ [AuthCubit] Failed to save loyalty info to SecureStorage: $e',
        );
      }
    } else {
      print(
        '⚠️ [AuthCubit] Cannot update loyalty info - user not authenticated',
      );
    }
  }

  /// 🔐 Đổi mật khẩu user
  ///
  /// Validate mật khẩu cũ trước khi update mật khẩu mới
  /// Chỉ áp dụng cho user đăng nhập LOCAL (không áp dụng cho Google/Firebase)
  ///
  /// [oldPassword] Mật khẩu hiện tại (required để validate)
  /// [newPassword] Mật khẩu mới (phải >= 8 ký tự)
  ///
  /// Throws [Exception] nếu:
  /// - User chưa đăng nhập
  /// - User đăng nhập bằng Google (không thể đổi mật khẩu)
  /// - Mật khẩu cũ không đúng
  /// - Mật khẩu mới không hợp lệ
  Future<void> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (state is! AuthAuthenticated) {
      print('❌ [AuthCubit.updatePassword] User not authenticated');
      throw Exception('Vui lòng đăng nhập lại');
    }

    final currentState = state as AuthAuthenticated;
    final currentUser = currentState.user;

    // ✅ Kiểm tra nếu user đăng nhập bằng Google thì không cho đổi mật khẩu
    if (currentUser.provider.toUpperCase() == 'GOOGLE') {
      print(
        '❌ [AuthCubit.updatePassword] Cannot change password for Google users',
      );
      throw Exception('Tài khoản đăng nhập bằng Google không thể đổi mật khẩu');
    }

    try {
      print(
        '🔐 [AuthCubit.updatePassword] Updating password for user: ${currentUser.id}',
      );
      print('   - Provider: ${currentUser.provider}');

      // Import UpdateUserRequest
      final request = {'oldPassword': oldPassword, 'password': newPassword};

      // Gọi API update profile (backend sẽ validate oldPassword)
      final responseData = await _authRepository.updateUserProfile(
        currentUser.id,
        request,
      );

      print('✅ [AuthCubit.updatePassword] Password updated successfully');

      // Parse UserModel từ response
      final updatedUser = UserModel.fromJson(
        responseData as Map<String, dynamic>,
      );

      // Sync cache
      emit(
        AuthAuthenticated(
          user: updatedUser,
          accessToken: currentState.accessToken,
        ),
      );

      print('✅ [AuthCubit.updatePassword] Cache synced');
    } catch (e, stackTrace) {
      print('❌ [AuthCubit.updatePassword] Error: $e');
      print('   StackTrace: $stackTrace');

      // Parse error message để hiển thị đẹp hơn
      String errorMsg = e.toString().toLowerCase();

      // Check cho các message lỗi liên quan đến mật khẩu sai
      if (errorMsg.contains('invalid username or password') ||
          errorMsg.contains('invalid password') ||
          errorMsg.contains('oldpassword') ||
          errorMsg.contains('mật khẩu cũ') ||
          errorMsg.contains('current password') ||
          errorMsg.contains('không đúng')) {
        throw Exception('Mật khẩu hiện tại không đúng');
      } else if (errorMsg.contains('password') && errorMsg.contains('8')) {
        throw Exception('Mật khẩu mới phải có ít nhất 8 ký tự');
      }

      rethrow;
    }
  }

  /// 🔌 Kết nối WebSocket ngay sau khi đăng nhập thành công
  void _connectWebSocketAfterLogin() {
    try {
      print('🔌 [AuthCubit] Connecting WebSocket after login...');
      _webSocketService.connect();
      print('✅ [AuthCubit] WebSocket connection initiated');
    } catch (e, stackTrace) {
      print('❌ [AuthCubit] Failed to connect WebSocket: $e');
      print('   StackTrace: $stackTrace');
      // Không throw lỗi vì WebSocket không quan trọng bằng auth
    }
  }

  /// ✅ HÀM MỚI: Khởi tạo các dịch vụ sau khi đăng nhập thành công
  /// Gọi hàm này ngay sau khi emit(AuthAuthenticated)
  void _initializeAfterLogin() {
    try {
      print('🚀 [AuthCubit] Initializing post-login services...');

      // 1. Kết nối WebSocket (cho Chat)
      _connectWebSocketAfterLogin();

      // 2. Fetch Loyalty Info
      fetchAndUpdateLoyaltyInfo();

      // 3. ✅ QUAN TRỌNG: Gọi API lấy thông báo ngay lập tức để broadcast đến chuông
      print('🔔 [AuthCubit] Fetching notifications to broadcast to bell...');
      getGlobalNotificationCubit().loadRecentCustomerNotifications();

      print('✅ [AuthCubit] Post-login initialization complete');
    } catch (e, stackTrace) {
      print('❌ [AuthCubit] Failed to initialize post-login services: $e');
      print('   StackTrace: $stackTrace');
    }
  }

  /// 🔐 Kiểm tra 2FA bắt buộc cho Staff/Admin
  ///
  /// Logic:
  /// - CUSTOMER không bắt buộc 2FA
  /// - ADMIN/STAFF/MANAGER... phải có 2FA (totpEnabled = true)
  /// - Nếu không có 2FA → force logout và yêu cầu setup
  ///
  /// Returns: true nếu pass validation, false nếu force logout
  Future<bool> _check2FARequired(dynamic userData) async {
    try {
      final primaryRole = userData.primaryRole?.toString().toUpperCase() ?? '';
      final totpEnabled = userData.totpEnabled ?? false;

      print('🔐 [2FA Check] Role: $primaryRole, TOTP: $totpEnabled');

      // ✅ CUSTOMER không bắt buộc 2FA
      if (primaryRole == 'CUSTOMER') {
        print('✅ [2FA Check] Customer - skip 2FA requirement');
        return true;
      }

      // 🔒 Staff/Admin phải có 2FA
      if (!totpEnabled) {
        print('❌ [2FA Check] Staff/Admin WITHOUT 2FA - force logout');

        // Clear session
        await _authCache.clearLoginData();

        // Emit login failure với message yêu cầu setup 2FA
        emit(
          const AuthLoginFailure(
            message:
                'Tài khoản quản trị phải bật xác thực 2 bước (Google Authenticator). '
                'Vui lòng liên hệ admin để setup 2FA.',
            errorCode: 4003, // Custom error code cho 2FA required
          ),
        );

        // Set auth ready để không block UI
        AuthNotifier.instance.setAuthReady();
        AuthNotifier.instance.setAuthenticated(false);

        return false;
      }

      print('✅ [2FA Check] Staff/Admin with 2FA - approved');
      return true;
    } catch (e) {
      print('⚠️ [2FA Check] Error: $e - allowing login');
      return true; // Không block nếu có lỗi
    }
  }
}
