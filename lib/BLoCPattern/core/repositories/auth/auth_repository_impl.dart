import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:green_connect/BLoCPattern/common/error_handler.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/models/cache_key.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_initial_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/verify_otp_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/activate_account_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_firebase_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/register_google_manage_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/logout_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/logout_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_request.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_firebase_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/login_firebase_request.dart'
    as new_firebase;
import 'auth_repository.dart';

/// 🔐 Auth Repository Implementation
/// Xử lý logic xác thực người dùng
class AuthRepositoryImpl extends BaseRepository implements AuthRepository {
  final AuthCacheService _cacheService;
  final CacheManager _cacheManager;
  final LoggerService _logger = LoggerService();
  late final ErrorHandler _errorHandler;

  AuthRepositoryImpl({
    ApiClient? apiClient,
    AuthCacheService? cacheService,
    CacheManager? cacheManager,
  }) : _cacheService = cacheService ?? AuthCacheService(),
       _cacheManager = cacheManager ?? CacheManager(),
       super(apiClient: apiClient) {
    _errorHandler = ErrorHandler(logger: _logger, tag: 'AUTH');
  }

  /// 🌐 Dịch thông báo lỗi từ tiếng Anh sang tiếng Việt
  String _translateErrorMessage(String message) {
    final lowerMessage = message.toLowerCase();

    // Account status errors - ưu tiên kiểm tra trước
    if (lowerMessage.contains('account disabled') ||
        lowerMessage.contains('tài khoản đã bị vô hiệu hóa')) {
      return 'Tài khoản đã bị vô hiệu hóa - vui lòng liên hệ admin';
    } else if (lowerMessage.contains('account banned') ||
        lowerMessage.contains('tài khoản đã bị cấm') ||
        lowerMessage.contains('user banned') ||
        lowerMessage.contains('tài khoản bị ban')) {
      return 'Tài khoản đã bị cấm - không thể đăng nhập';
    } else if (lowerMessage.contains('account not activated') ||
        lowerMessage.contains('tài khoản chưa được kích hoạt') ||
        lowerMessage.contains('user inactive')) {
      return 'Tài khoản chưa được kích hoạt';
    } else if (lowerMessage.contains('account already activated') ||
        lowerMessage.contains('tài khoản đã được kích hoạt')) {
      return 'Tài khoản đã được kích hoạt trước đó';
    }
    // User not found
    else if (lowerMessage.contains('user not found')) {
      return 'Không tìm thấy người dùng';
    }
    // Invalid credentials
    else if (lowerMessage.contains('invalid user or password') ||
        lowerMessage.contains('invalid username or password') ||
        lowerMessage.contains('invalid credentials') ||
        lowerMessage.contains('invalid password')) {
      return 'Email hoặc mật khẩu không chính xác';
    }

    // Trả về message gốc nếu không match
    return message;
  }

  /// 🔐 Đăng nhập Admin với 2FA (Bước 1)
  ///
  /// 1. Gửi email/password tới /admin/login
  /// 2. Server trả về LoginInitialResponse
  /// 3. Kiểm tra is2FAActivated:
  ///    - true: yêu cầu nhập OTP
  ///    - false: hiển thị QR code
  @override
  Future<LoginInitialResponse> adminLogin(LoginRequest loginRequest) async {
    _logger.info('🔐 [Admin Login] Bắt đầu đăng nhập admin', 'AUTH');
    print('[Repository] adminLogin START');
    print('Email: ${loginRequest.email}');
    print('Endpoint: ${ApiEndpoints.adminLogin}');

    try {
      // Gọi API admin login
      print('[Repository] Sending POST request...');
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.adminLogin,
        data: loginRequest.toJson(),
      );
      print(
        '[Repository] Response received - statusCode: ${response.statusCode}',
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);
      print('[Repository] Extracted rawMap: ${rawMap != null ? "OK" : "NULL"}');

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        print('[Repository] rawMap is NULL - throwing exception');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';
      print('[Repository] Response code: $code, message: $message');

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        print('[Repository] Server error - throwing exception');
        throw Exception(_translateErrorMessage(message));
      }

      // Parse LoginInitialResponse
      final data = rawMap['data'] as Map<String, dynamic>;
      print('[Repository] Parsing LoginInitialResponse from data...');
      final loginInitialResponse = LoginInitialResponse.fromJson(data);
      print('[Repository] LoginInitialResponse parsed successfully');

      _logger.info(
        '✅ Admin login step 1 success - is2FAActivated: ${loginInitialResponse.is2FAActivated}',
        'AUTH',
      );

      return loginInitialResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in adminLogin!');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔐 Kích hoạt tài khoản Admin/Staff (Bước 1)
  ///
  /// 1. Gửi token + password tới /manage/activate-account
  /// 2. Server trả về LoginInitialResponse
  /// 3. Kiểm tra is2FAActivated:
  ///    - false: hiển thị QR code (lần đầu kích hoạt)
  ///    - true: yêu cầu nhập OTP (đã kích hoạt trước đó)
  @override
  Future<LoginInitialResponse> activateAccount(
    ActivateAccountRequest activateAccountRequest,
  ) async {
    _logger.info('🔐 [Activate Account] Bắt đầu kích hoạt tài khoản', 'AUTH');

    // Gọi API activate account
    final response = await apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.adminActivateAccount,
      data: activateAccountRequest.toJson(),
    );

    // Chuẩn hoá response
    final rawMap = _errorHandler.extractResponseMap(response);

    if (rawMap == null) {
      _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
      throw Exception('Không nhận được dữ liệu từ server');
    }

    _logger.debug('📡 Raw response: $rawMap', 'AUTH');

    // Lấy code/message
    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    // Kiểm tra lỗi
    if (code != 1000 || !rawMap.containsKey('data')) {
      _logger.error(
        'Server returned error - code: $code, message: $message',
        null,
        null,
        'AUTH',
      );
      throw Exception(_translateErrorMessage(message));
    }

    // Parse LoginInitialResponse
    final data = rawMap['data'] as Map<String, dynamic>;
    final loginInitialResponse = LoginInitialResponse.fromJson(data);

    _logger.info(
      '✅ Activate account step 1 success - is2FAActivated: ${loginInitialResponse.is2FAActivated}',
      'AUTH',
    );

    return loginInitialResponse;
  }

  /// 🔐 Xác thực OTP (Bước 2)
  ///
  /// 1. Gửi userId + otpCode tới /admin/verify-otp
  /// 2. Server trả về LoginResponse (có access token + refresh token)
  /// 3. Lưu token vào cache
  @override
  Future<LoginResponse> verifyOtp(VerifyOtpRequest verifyOtpRequest) async {
    _logger.info('🔐 [Verify OTP] Đang xác thực OTP', 'AUTH');

    // Gọi API verify OTP
    final response = await apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.adminVerifyOtp,
      data: verifyOtpRequest.toJson(),
    );

    // Chuẩn hoá response
    final rawMap = _errorHandler.extractResponseMap(response);

    if (rawMap == null) {
      _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
      throw Exception('Không nhận được dữ liệu từ server');
    }

    _logger.debug('📡 Raw response: $rawMap', 'AUTH');

    // Lấy code/message
    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    // Kiểm tra lỗi
    if (code != 1000 || !rawMap.containsKey('data')) {
      _logger.error(
        'OTP verification failed - code: $code, message: $message',
        null,
        null,
        'AUTH',
      );
      throw Exception(_translateErrorMessage(message));
    }

    // Parse LoginResponse
    final loginResponse = LoginResponse.fromJson(rawMap);

    _logger.success('✅ OTP verified - Login success', 'AUTH');
    _logger.info('   UserID: ${loginResponse.data.userId}', 'AUTH');
    _logger.info('   Email: ${loginResponse.data.user.email}', 'AUTH');
    _logger.info('   Role: ${loginResponse.data.user.primaryRole}', 'AUTH');

    // Lưu token vào cache
    try {
      print('🔄 [AuthRepositoryImpl] About to call saveLoginData...');
      await _cacheService.saveLoginData(loginResponse);
      print('✅ [AuthRepositoryImpl] saveLoginData completed');
    } catch (e, stackTrace) {
      print('❌ [AuthRepositoryImpl] FATAL: saveLoginData failed!');
      print('   Error: $e');
      print('   Stack: $stackTrace');
      rethrow;
    }

    return loginResponse;
  }

  /// Đăng nhập với email và mật khẩu (User thường - không 2FA)
  ///
  /// 1. Gửi request tới server
  /// 2. Parse response và kiểm tra code
  /// 3. Nếu code = 1000: lưu cache và trả về success
  /// 4. Nếu code khác: log lỗi và trả về response (UI sẽ xử lý)
  @override
  Future<LoginResponse> login(LoginRequest loginRequest) async {
    // try {
    _logger.info('🔐 Bắt đầu đăng nhập', 'AUTH');

    // Gọi API - Lấy raw response
    final response = await apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: loginRequest.toJson(),
    );

    // Chuẩn hoá response thành Map<String, dynamic]
    // - ưu tiên `response.data`
    // - nếu không có, kiểm tra `response.raw`
    // - nếu vẫn không có, tạo map từ message/statusCode nếu có
    final rawMap = _errorHandler.extractResponseMap(response);

    if (rawMap == null) {
      _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
      return _errorHandler.createErrorResponse(
        code: response.statusCode ?? 5000,
        message: response.message ?? 'Không nhận được dữ liệu từ server',
      );
    }

    _logger.debug('📡 Raw response: $rawMap', 'AUTH');
    _logger.debug('📡 Has code field: ${rawMap.containsKey('code')}', 'AUTH');
    _logger.debug('📡 Code value: ${rawMap['code']}', 'AUTH');

    // Lấy code/message (fallback sang statusCode/response.message nếu cần)
    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    // Nếu server trả về lỗi (ví dụ 4202) hoặc không có data tương ứng, tạo error response ngay
    if (code != 1000 || !rawMap.containsKey('data')) {
      // Log chi tiết lỗi server
      _logger.error(
        'Server returned error - code: $code, message: $message',
        null,
        null,
        'AUTH',
      );
      return _errorHandler.createErrorResponse(code: code, message: message);
    }

    // Thành công: parse LoginResponse từ rawMap
    final loginResponse = LoginResponse.fromJson(rawMap);

    _logger.info(
      '📥 Parsed - Code: ${loginResponse.code}, Message: ${loginResponse.message}',
      'AUTH',
    );

    // Kiểm tra code từ server
    if (loginResponse.code == 1000) {
      // ✅ SUCCESS - Đăng nhập thành công
      _logger.success('Code 1000 - Đăng nhập thành công', 'AUTH');
      _logger.info('   UserID: ${loginResponse.data.userId}', 'AUTH');
      _logger.info('   Email: ${loginResponse.data.user.email}', 'AUTH');
      _logger.info('   Role: ${loginResponse.data.user.primaryRole}', 'AUTH');
      _logger.info(
        '   Token: ${loginResponse.data.accessToken.substring(0, 20)}...',
        'AUTH',
      );

      try {
        print('🔄 [AuthRepositoryImpl] About to call saveLoginData...');
        await _cacheService.saveLoginData(loginResponse);
        print('✅ [AuthRepositoryImpl] saveLoginData completed');
      } catch (e, stackTrace) {
        print('❌ [AuthRepositoryImpl] FATAL: saveLoginData failed!');
        print('   Error: $e');
        print('   Stack: $stackTrace');
        // Re-throw to let caller know
        rethrow;
      }
    } else if (loginResponse.code == 4202) {
      // ⚠️ CLIENT ERROR (4xxx)
      _errorHandler.handleClientError(
        loginResponse.code,
        loginResponse.message,
      );
    } else if (loginResponse.code >= 5000) {
      // ❌ SERVER ERROR (5xxx)
      _errorHandler.handleServerError(
        loginResponse.code,
        loginResponse.message,
      );
    } else {
      // 🔍 UNKNOWN CODE
      _logger.warning(
        'Unknown code: ${loginResponse.code} - ${loginResponse.message}',
        'AUTH',
      );
    }

    return loginResponse;
    // } catch (e, stackTrace) {
    //   _logger.error('Exception trong login', e, stackTrace, 'AUTH');
    //   return _createErrorResponse(
    //     code: 5000,
    //     message: 'Lỗi máy chủ: ${e.toString()}',
    //   );
    // }
  }

  /// 🔐 Đăng nhập Customer với email và mật khẩu (chỉ cho phép role CUSTOMER)
  ///
  /// 1. Gửi request tới server
  /// 2. Parse response và kiểm tra code
  /// 3. Kiểm tra role = CUSTOMER, nếu không -> trả về lỗi
  /// 4. Nếu code = 1000 và role đúng: lưu cache và trả về success
  Future<LoginResponse> customerLogin(LoginRequest loginRequest) async {
    _logger.info('🔐 [Customer Login] Bắt đầu đăng nhập customer', 'AUTH');

    // 🔔 DEBUG: Log chi tiết FCM Token trước khi gửi request
    final requestJson = loginRequest.toJson();
    print('');
    print('🔔 ═══════════════════════════════════════════════════════════════');
    print('🔔 [AuthRepo] LOGIN REQUEST - FCM TOKEN DEBUG:');
    print('🔔 [AuthRepo] Email: ${loginRequest.email}');
    print('🔔 [AuthRepo] DeviceType: ${loginRequest.deviceType}');
    print(
      '🔔 [AuthRepo] FCM Token: ${loginRequest.fcmToken ?? "⚠️ NULL - SERVER SẼ KHÔNG GỬI ĐƯỢC PUSH!"}',
    );
    if (loginRequest.fcmToken != null) {
      print('🔔 [AuthRepo] FCM Token Length: ${loginRequest.fcmToken!.length}');
    }
    print('🔔 [AuthRepo] Full Request JSON: $requestJson');
    print('🔔 ═══════════════════════════════════════════════════════════════');
    print('');

    // Gọi API - Lấy raw response
    final response = await apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.loginCusotomer,
      data: requestJson,
    );

    // Chuẩn hoá response
    final rawMap = _errorHandler.extractResponseMap(response);

    if (rawMap == null) {
      _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
      return _errorHandler.createErrorResponse(
        code: response.statusCode ?? 5000,
        message: response.message ?? 'Không nhận được dữ liệu từ server',
      );
    }

    _logger.debug('📡 Raw response: $rawMap', 'AUTH');

    // Lấy code/message
    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    // Nếu server trả về lỗi hoặc không có data
    if (code != 1000 || !rawMap.containsKey('data')) {
      _logger.error(
        'Server returned error - code: $code, message: $message',
        null,
        null,
        'AUTH',
      );
      return _errorHandler.createErrorResponse(code: code, message: message);
    }

    // Parse LoginResponse
    final loginResponse = LoginResponse.fromJson(rawMap);

    _logger.info(
      '📥 Parsed - Code: ${loginResponse.code}, Message: ${loginResponse.message}',
      'AUTH',
    );

    // Kiểm tra code từ server
    if (loginResponse.code == 1000) {
      // ✅ Kiểm tra role CUSTOMER
      final userRole = loginResponse.data.user.primaryRole.toUpperCase();
      _logger.info('   Role: $userRole', 'AUTH');

      if (userRole != 'CUSTOMER') {
        // ❌ Role không phải CUSTOMER
        _logger.error(
          'Thông tin đăng nhập không chính xác - Role: $userRole (expected: CUSTOMER)',
          null,
          null,
          'AUTH',
        );
        return _errorHandler.createErrorResponse(
          code: 4403,
          message: 'Thông tin đăng nhập không chính xác',
        );
      }

      // ✅ SUCCESS - Role đúng, đăng nhập thành công
      _logger.success('Code 1000 - Đăng nhập customer thành công', 'AUTH');
      _logger.info('   UserID: ${loginResponse.data.userId}', 'AUTH');
      _logger.info('   Email: ${loginResponse.data.user.email}', 'AUTH');
      _logger.info(
        '   Token: ${loginResponse.data.accessToken.substring(0, 20)}...',
        'AUTH',
      );

      // 🔍 DEBUG: Kiểm tra addresses từ Normal login response
      print('🔍 [Normal Login] Raw data keys: ${rawMap['data']?.keys}');
      print(
        '🔍 [Normal Login] addresses in response: ${rawMap['data']?['addresses']}',
      );
      print(
        '🔍 [Normal Login] favorites in response: ${rawMap['data']?['favorites']}',
      );
      print(
        '🔍 [Normal Login] Parsed addresses: ${loginResponse.data.addresses}',
      );
      print(
        '🔍 [Normal Login] Parsed favorites: ${loginResponse.data.favorites}',
      );

      try {
        print('🔄 [AuthRepositoryImpl] About to call saveLoginData...');
        await _cacheService.saveLoginData(loginResponse);
        print('✅ [AuthRepositoryImpl] saveLoginData completed');
      } catch (e, stackTrace) {
        print('❌ [AuthRepositoryImpl] FATAL: saveLoginData failed!');
        print('   Error: $e');
        print('   Stack: $stackTrace');
        rethrow;
      }
    } else if (loginResponse.code == 4202) {
      _errorHandler.handleClientError(
        loginResponse.code,
        loginResponse.message,
      );
    } else if (loginResponse.code >= 5000) {
      _errorHandler.handleServerError(
        loginResponse.code,
        loginResponse.message,
      );
    } else {
      _logger.warning(
        'Unknown code: ${loginResponse.code} - ${loginResponse.message}',
        'AUTH',
      );
    }

    return loginResponse;
  }

  /// Kiểm tra xem người dùng đã đăng nhập chưa
  @override
  Future<bool> isLoggedIn() async {
    final loginData = await _cacheService.getLoginData();
    return loginData != null &&
        loginData.data.accessToken.isNotEmpty &&
        loginData.data.userId.isNotEmpty;
  }

  /// 🔐 Đăng nhập Admin bằng Google (2FA - Bước 1)
  ///
  /// Flow:
  /// 1. Gửi providerId, email từ Firebase đến /admin/google-login
  /// 2. Server trả về LoginInitialResponse
  /// 3. Kiểm tra is2FAActivated:
  ///    - true: yêu cầu nhập OTP
  ///    - false: hiển thị QR code
  @override
  Future<LoginInitialResponse> adminGoogleLogin(
    LoginFirebaseRequest loginFirebaseRequest,
  ) async {
    _logger.info('[Admin Google Login] Starting Google login', 'AUTH');
    print('[Repository] adminGoogleLogin START');
    print('Email: ${loginFirebaseRequest.email}');
    print('ProviderId: ${loginFirebaseRequest.providerId}');
    print('Endpoint: ${ApiEndpoints.adminGoogleLogin}');

    try {
      // Gọi API admin Google login
      print('[Repository] Sending POST request...');
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.adminGoogleLogin,
        data: loginFirebaseRequest.toJson(),
      );
      print(
        '[Repository] Response received - statusCode: ${response.statusCode}',
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);
      print('[Repository] Extracted rawMap: ${rawMap != null ? "OK" : "NULL"}');

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        print('[Repository] rawMap is NULL - throwing exception');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';
      print('[Repository] Response code: $code, message: $message');

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        print('[Repository] Server error - throwing exception');
        throw Exception(_translateErrorMessage(message));
      }

      // Parse LoginInitialResponse
      final data = rawMap['data'] as Map<String, dynamic>;
      print('[Repository] Parsing LoginInitialResponse from data...');
      final loginInitialResponse = LoginInitialResponse.fromJson(data);
      print('[Repository] LoginInitialResponse parsed successfully');

      _logger.info(
        'Admin Google login step 1 success - is2FAActivated: ${loginInitialResponse.is2FAActivated}',
        'AUTH',
      );

      return loginInitialResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in adminGoogleLogin!');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔐 Đăng nhập Customer bằng Google (chỉ cho phép role CUSTOMER)
  ///
  /// Flow:
  /// 1. Gửi providerId, email từ Firebase đến /users/google-login
  /// 2. Server trả về LoginResponse (không có 2FA cho customer)
  /// 3. Kiểm tra role = CUSTOMER, nếu không -> trả về lỗi
  /// 4. Nếu role đúng: lưu cache và trả về success
  Future<LoginResponse> customerGoogleLogin(
    LoginFirebaseRequest loginFirebaseRequest,
  ) async {
    _logger.info('[Customer Google Login] Starting Google login', 'AUTH');
    print('[Repository] customerGoogleLogin START');
    print('Email: ${loginFirebaseRequest.email}');
    print('ProviderId: ${loginFirebaseRequest.providerId}');
    print(
      'Endpoint: ${ApiEndpoints.login}',
    ); // Customer dùng endpoint login thông thường

    try {
      // Gọi API customer Google login
      print('[Repository] Sending POST request...');
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.login, // Customer login endpoint
        data: loginFirebaseRequest.toJson(),
      );
      print(
        '[Repository] Response received - statusCode: ${response.statusCode}',
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);
      print('[Repository] Extracted rawMap: ${rawMap != null ? "OK" : "NULL"}');

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        print('[Repository] rawMap is NULL - throwing exception');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';
      print('[Repository] Response code: $code, message: $message');

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        print('[Repository] Server error - throwing exception');
        throw Exception(message);
      }

      // Parse LoginResponse (Customer không dùng LoginInitialResponse)
      final loginResponse = LoginResponse.fromJson(rawMap);
      print('[Repository] LoginResponse parsed successfully');

      // ✅ Kiểm tra role CUSTOMER
      final userRole = loginResponse.data.user.primaryRole.toUpperCase();
      _logger.info('   Role: $userRole', 'AUTH');

      if (userRole != 'CUSTOMER') {
        // ❌ Role không phải CUSTOMER
        _logger.error(
          'Thông tin đăng nhập không chính xác - Role: $userRole (expected: CUSTOMER)',
          null,
          null,
          'AUTH',
        );
        throw Exception('Thông tin đăng nhập không chính xác');
      }

      // ✅ SUCCESS - Role đúng, đăng nhập thành công
      _logger.success(
        'Customer Google login success - UserID: ${loginResponse.data.userId}',
        'AUTH',
      );
      _logger.info('   Email: ${loginResponse.data.user.email}', 'AUTH');
      _logger.info(
        '   Token: ${loginResponse.data.accessToken.substring(0, 20)}...',
        'AUTH',
      );

      try {
        print('🔄 [AuthRepositoryImpl] About to call saveLoginData...');
        await _cacheService.saveLoginData(loginResponse);
        print('✅ [AuthRepositoryImpl] saveLoginData completed');
      } catch (e, stackTrace) {
        print('❌ [AuthRepositoryImpl] FATAL: saveLoginData failed!');
        print('   Error: $e');
        print('   Stack: $stackTrace');
        rethrow;
      }

      return loginResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in customerGoogleLogin!');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔐 Kích hoạt tài khoản Admin bằng Google (2FA - Bước 1)
  ///
  /// Flow:
  /// 1. Gửi token + providerId tới /admin/manage/activate-google
  /// 2. Server trả về LoginInitialResponse
  /// 3. Kiểm tra is2FAActivated:
  ///    - false: hiển thị QR code (lần đầu kích hoạt)
  ///    - true: yêu cầu nhập OTP (đã kích hoạt trước đó)
  @override
  Future<LoginInitialResponse> activateAccountGoogle(
    RegisterGoogleManageRequest request,
  ) async {
    _logger.info(
      '[Activate Google] Starting Google account activation',
      'AUTH',
    );
    print('[Repository] activateAccountGoogle START');
    print('Token: ${request.token.substring(0, 8)}***');
    print('ProviderId: ${request.providerId}');
    print('Endpoint: ${ApiEndpoints.adminActivateGoogle}');

    try {
      // Gọi API activate account Google
      print('[Repository] Sending POST request...');
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.adminActivateGoogle,
        data: request.toJson(),
      );
      print(
        '[Repository] Response received - statusCode: ${response.statusCode}',
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);
      print('[Repository] Extracted rawMap: ${rawMap != null ? "OK" : "NULL"}');

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        print('[Repository] rawMap is NULL - throwing exception');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';
      print('[Repository] Response code: $code, message: $message');

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        print('[Repository] Server error - throwing exception');
        throw Exception(_translateErrorMessage(message));
      }

      // Parse LoginInitialResponse
      final data = rawMap['data'] as Map<String, dynamic>;
      print('[Repository] Parsing LoginInitialResponse from data...');
      final loginInitialResponse = LoginInitialResponse.fromJson(data);
      print('[Repository] LoginInitialResponse parsed successfully');

      _logger.info(
        'Activate Google success - is2FAActivated: ${loginInitialResponse.is2FAActivated}',
        'AUTH',
      );

      return loginInitialResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in activateAccountGoogle!');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔄 Làm mới token bằng refresh token
  ///
  /// 1. Gọi API /users/refresh với refresh token
  /// 2. Nhận LoginResponse với access token mới và refresh token mới
  /// 3. Lưu vào cache
  @override
  Future<LoginResponse> refreshToken(String refreshToken) async {
    _logger.info('🔄 [Refresh Token] Bắt đầu làm mới token', 'AUTH');
    print('[Repository] refreshToken START');
    print('RefreshToken: ${refreshToken.substring(0, 30)}...');

    try {
      // Gọi API refresh
      print(
        '[Repository] Sending POST request to ${ApiEndpoints.refreshToken}',
      );
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );
      print(
        '[Repository] Response received - statusCode: ${response.statusCode}',
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);
      print('[Repository] Extracted rawMap: ${rawMap != null ? "OK" : "NULL"}');

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        print('[Repository] rawMap is NULL - throwing exception');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';
      print('[Repository] Response code: $code, message: $message');

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        print('[Repository] Server error - throwing exception');
        throw Exception(message);
      }

      // Parse LoginResponse
      print('[Repository] Parsing LoginResponse from rawMap...');
      final loginResponse = LoginResponse.fromJson(rawMap);
      print('[Repository] LoginResponse parsed successfully');

      _logger.info(
        '📥 Parsed - Code: ${loginResponse.code}, Message: ${loginResponse.message}',
        'AUTH',
      );

      // Lưu token mới vào cache
      if (loginResponse.code == 1000) {
        print('[Repository] Saving new tokens to cache...');
        await _cacheService.saveLoginData(loginResponse);
        print('[Repository] Tokens saved successfully');
        _logger.success('✅ Làm mới token thành công', 'AUTH');
        _logger.info('   UserID: ${loginResponse.data.userId}', 'AUTH');
        _logger.info('   Email: ${loginResponse.data.user.email}', 'AUTH');
      } else {
        _logger.warning(
          'Refresh token returned non-success code: ${loginResponse.code}',
          'AUTH',
        );
      }

      return loginResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in refreshToken!');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      _logger.error('❌ Làm mới token thất bại', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  /// Lấy thông tin đăng nhập từ cache
  @override
  Future<LoginResponse?> getCachedLoginData() async {
    return await _cacheService.getLoginData();
  }

  /// Xóa dữ liệu đăng nhập
  @override
  Future<void> clearLoginData() async {
    await _cacheService.clearLoginData();
  }

  /// 🚪 Đăng xuất người dùng
  ///
  /// 1. Gửi refreshToken tới /users/logout
  /// 2. Server invalidate token và trả về LogoutResponse
  /// 3. Xóa cache local (dù server thành công hay thất bại)
  @override
  Future<LogoutResponse> logout(LogoutRequest logoutRequest) async {
    _logger.info('🚪 [Logout] Bắt đầu đăng xuất', 'AUTH');
    print('[Repository] logout START');

    try {
      // Gọi API logout
      print('[Repository] Sending POST request to ${ApiEndpoints.logout}');
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.logout,
        data: logoutRequest.toJson(),
      );
      print(
        '[Repository] Response received - statusCode: ${response.statusCode}',
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);
      print('[Repository] Extracted rawMap: ${rawMap != null ? "OK" : "NULL"}');

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        print('[Repository] rawMap is NULL - clearing cache anyway');
        await clearLoginData();
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Parse LogoutResponse
      final logoutResponse = LogoutResponse.fromJson(rawMap);

      _logger.info(
        '   Code: ${logoutResponse.code}, Message: ${logoutResponse.message}',
        'AUTH',
      );

      // Xóa cache local (dù server trả về code gì)
      print('[Repository] Clearing local cache...');
      await clearLoginData();
      print('[Repository] Cache cleared');

      if (logoutResponse.code == 1000) {
        _logger.success('✅ Đăng xuất thành công', 'AUTH');
      } else {
        _logger.warning(
          '⚠️ Server returned non-success code: ${logoutResponse.code}',
          'AUTH',
        );
      }

      return logoutResponse;
    } catch (e, stackTrace) {
      _logger.error('❌ Đăng xuất thất bại', e, stackTrace, 'AUTH');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      // Vẫn xóa cache local để đảm bảo user được logout
      await clearLoginData();
      rethrow;
    }
  }

  // ============================================
  // ✅ NEW: Customer Registration & Google Auth
  // ============================================

  /// 📝 Đăng ký Customer bằng email và mật khẩu
  ///
  /// Flow:
  /// 1. Gửi email, password, confirmPassword tới /users/register
  /// 2. Server tạo user mới với role = CUSTOMER
  /// 3. Trả về RegisterResponse với status = "SUCCESS"
  /// 4. Customer phải đăng nhập sau khi đăng ký
  @override
  Future<RegisterResponse> customerRegister(
    RegisterRequest registerRequest,
  ) async {
    _logger.info('📝 [Customer Register] Bắt đầu đăng ký customer', 'AUTH');
    print('[Repository] customerRegister START');
    print('Email: ${registerRequest.email}');
    print('Endpoint: ${ApiEndpoints.register}');

    try {
      // Gọi API đăng ký
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.register,
        data: registerRequest.toJson(),
      );

      print('[Repository] Response received: ${response.statusCode}');

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          '❌ Registration failed - Code: $code, Message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      // ✅ Safe parsing RegisterResponse
      final data = rawMap['data'];

      // 🔍 Debug: Kiểm tra type của data
      print('[Repository] Data type: ${data.runtimeType}');
      print('[Repository] Data value: $data');

      RegisterResponse registerResponse;

      if (data is Map<String, dynamic>) {
        // Case 1: Backend trả về object (expected)
        registerResponse = RegisterResponse.fromJson(data);
      } else if (data is String) {
        // Case 2: Backend trả về String (fallback)
        print(
          '[Repository] ⚠️ Data is String, creating RegisterResponse from message',
        );
        registerResponse = RegisterResponse(
          status: 'SUCCESS',
          statusCode: code,
          message: data, // Use the string as message
        );
      } else {
        // Case 3: Unknown type
        print('[Repository] ⚠️ Unknown data type, using rawMap message');
        registerResponse = RegisterResponse(
          status: code == 1000 ? 'SUCCESS' : 'ERROR',
          statusCode: code,
          message: message,
        );
      }

      _logger.success('✅ Registration success', 'AUTH');
      _logger.info('   Status: ${registerResponse.status}', 'AUTH');
      _logger.info('   StatusCode: ${registerResponse.statusCode}', 'AUTH');
      _logger.info('   Message: ${registerResponse.message}', 'AUTH');

      return registerResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in customerRegister!');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      _logger.error('Exception in customerRegister', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  /// 📝 Đăng ký Customer bằng Google (hoặc đăng nhập nếu đã tồn tại)
  ///
  /// Flow:
  /// 1. Gửi email, fullName, photoURL, providerId tới /users/google-register
  /// 2. Server kiểm tra:
  ///    - Nếu user chưa tồn tại: tạo mới với role = CUSTOMER
  ///    - Nếu user đã tồn tại: đăng nhập luôn
  /// 3. Trả về RegisterResponse với status = "SUCCESS"
  @override
  Future<RegisterResponse> customerGoogleRegister(
    RegisterFirebaseRequest registerFirebaseRequest,
  ) async {
    _logger.info(
      '📝 [Customer Google Register] Bắt đầu đăng ký/đăng nhập Google',
      'AUTH',
    );
    print('[Repository] customerGoogleRegister START');
    print('Email: ${registerFirebaseRequest.email}');
    print('ProviderId: ${registerFirebaseRequest.providerId}');
    print('Endpoint: ${ApiEndpoints.googleRegister}');

    try {
      // 🔍 Debug: Log request details
      print('[Repository] 🚀 Request URL: ${ApiEndpoints.googleRegister}');
      print(
        '[Repository] 📤 Request body: ${registerFirebaseRequest.toJson()}',
      );

      // Gọi API đăng ký Google
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.googleRegister,
        data: registerFirebaseRequest.toJson(),
      );

      print('[Repository] 📥 Response received: ${response.statusCode}');
      print('[Repository] 📥 Response success: ${response.success}');
      print('[Repository] 📥 Response message: ${response.message}');
      print(
        '[Repository] 📥 Response data type: ${response.data?.runtimeType}',
      );
      print('[Repository] 📥 Response raw: ${response.raw}');

      // ✅ Xử lý lỗi 403 Forbidden
      if (response.statusCode == 403) {
        print('[Repository] ❌ 403 Forbidden - Backend chặn request!');
        print('[Repository] 💡 Nguyên nhân có thể:');
        print(
          '[Repository]    1. Endpoint chưa được permit trong SecurityConfig',
        );
        print('[Repository]    2. CSRF token bị thiếu (Spring Security)');
        print('[Repository]    3. CORS policy chặn request từ localhost');
        _logger.error(
          '403 Forbidden - Backend chặn request Google register',
          null,
          null,
          'AUTH',
        );
        throw Exception(
          'Không thể đăng ký bằng Google. Vui lòng kiểm tra cấu hình backend SecurityConfig.',
        );
      }

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          '❌ Google registration failed - Code: $code, Message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      // ✅ Safe parsing RegisterResponse
      final data = rawMap['data'];

      // 🔍 Debug: Kiểm tra type của data
      print('[Repository] Data type: ${data.runtimeType}');
      print('[Repository] Data value: $data');

      RegisterResponse registerResponse;

      if (data is Map<String, dynamic>) {
        // Case 1: Backend trả về object (expected)
        registerResponse = RegisterResponse.fromJson(data);
      } else if (data is String) {
        // Case 2: Backend trả về String (fallback)
        print(
          '[Repository] ⚠️ Data is String, creating RegisterResponse from message',
        );
        registerResponse = RegisterResponse(
          status: 'SUCCESS',
          statusCode: code,
          message: data, // Use the string as message
        );
      } else {
        // Case 3: Unknown type
        print('[Repository] ⚠️ Unknown data type, using rawMap message');
        registerResponse = RegisterResponse(
          status: code == 1000 ? 'SUCCESS' : 'ERROR',
          statusCode: code,
          message: message,
        );
      }

      _logger.success('✅ Google registration success', 'AUTH');
      _logger.info('   Status: ${registerResponse.status}', 'AUTH');
      _logger.info('   StatusCode: ${registerResponse.statusCode}', 'AUTH');
      _logger.info('   Message: ${registerResponse.message}', 'AUTH');

      return registerResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in customerGoogleRegister!');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      _logger.error(
        'Exception in customerGoogleRegister',
        e,
        stackTrace,
        'AUTH',
      );
      rethrow;
    }
  }

  /// 🔐 Đăng nhập Customer bằng Google (cho user đã tồn tại)
  ///
  /// Flow:
  /// 1. Gửi email, providerId tới /users/google-login
  /// 2. Server trả về LoginResponse (có tokens)
  /// 3. Kiểm tra role = CUSTOMER
  /// 4. Lưu cache và trả về success
  @override
  Future<LoginResponse> customerGoogleLoginNew(
    new_firebase.LoginFirebaseRequest loginFirebaseRequest,
  ) async {
    _logger.info(
      '🔐 [Customer Google Login New] Bắt đầu đăng nhập Google',
      'AUTH',
    );
    print('[Repository] customerGoogleLoginNew START');
    print('Email: ${loginFirebaseRequest.email}');
    print('ProviderId: ${loginFirebaseRequest.providerId}');
    print('Endpoint: ${ApiEndpoints.googleLogin}');

    try {
      // Gọi API đăng nhập Google
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.googleLogin,
        data: loginFirebaseRequest.toJson(),
      );

      print('[Repository] Response received: ${response.statusCode}');

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        _logger.error('Không nhận được dữ liệu từ server', null, null, 'AUTH');
        return _errorHandler.createErrorResponse(
          code: 5000,
          message: 'Không nhận được dữ liệu từ server',
        );
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          '❌ Google login failed - Code: $code, Message: $message',
          null,
          null,
          'AUTH',
        );
        return _errorHandler.createErrorResponse(code: code, message: message);
      }

      // Parse LoginResponse
      final loginResponse = LoginResponse.fromJson(rawMap);

      _logger.info(
        '📥 Parsed - Code: ${loginResponse.code}, Message: ${loginResponse.message}',
        'AUTH',
      );

      // Kiểm tra role = CUSTOMER
      if (loginResponse.data.user.primaryRole != 'CUSTOMER') {
        _logger.error(
          '❌ Role không hợp lệ: ${loginResponse.data.user.primaryRole}',
          null,
          null,
          'AUTH',
        );
        return _errorHandler.createErrorResponse(
          code: 4203,
          message: 'Tài khoản này không phải là tài khoản khách hàng',
        );
      }

      // Kiểm tra code từ server
      if (loginResponse.code == 1000) {
        _logger.success('✅ Google login success', 'AUTH');
        _logger.info('   UserID: ${loginResponse.data.userId}', 'AUTH');
        _logger.info('   Email: ${loginResponse.data.user.email}', 'AUTH');
        _logger.info('   Role: ${loginResponse.data.user.primaryRole}', 'AUTH');

        // 🔍 DEBUG: Kiểm tra addresses từ Google login response
        print('🔍 [Google Login] Raw data keys: ${rawMap['data']?.keys}');
        print(
          '🔍 [Google Login] addresses in response: ${rawMap['data']?['addresses']}',
        );
        print(
          '🔍 [Google Login] favorites in response: ${rawMap['data']?['favorites']}',
        );
        print(
          '🔍 [Google Login] Parsed addresses: ${loginResponse.data.addresses}',
        );
        print(
          '🔍 [Google Login] Parsed favorites: ${loginResponse.data.favorites}',
        );

        // Lưu token vào cache
        try {
          print('🔄 [AuthRepositoryImpl] About to call saveLoginData...');
          await _cacheService.saveLoginData(loginResponse);
          print('✅ [AuthRepositoryImpl] saveLoginData completed');
        } catch (e, stackTrace) {
          print('❌ [AuthRepositoryImpl] FATAL: saveLoginData failed!');
          print('   Error: $e');
          print('   Stack: $stackTrace');
          rethrow;
        }
      } else if (loginResponse.code == 4202) {
        _errorHandler.handleClientError(
          loginResponse.code,
          loginResponse.message,
        );
      } else if (loginResponse.code >= 5000) {
        _errorHandler.handleServerError(
          loginResponse.code,
          loginResponse.message,
        );
      } else {
        _logger.warning('🔍 Unhandled code: ${loginResponse.code}', 'AUTH');
      }

      return loginResponse;
    } catch (e, stackTrace) {
      print('[Repository] EXCEPTION in customerGoogleLoginNew!');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      _logger.error(
        'Exception in customerGoogleLoginNew',
        e,
        stackTrace,
        'AUTH',
      );
      rethrow;
    }
  }

  // ============================================
  // 🔐 Forgot Password Flow Implementation
  // ============================================

  /// 📧 Gửi OTP đến email người dùng (Bước 1)
  @override
  Future<dynamic> sendOtpForForgotPassword(String email) async {
    _logger.info('[Forgot Password] Gửi OTP đến email: $email', 'AUTH');

    try {
      // Gọi API gửi OTP
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.forgotPasswordSendOtp,
        data: {'email': email},
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Parse response - Backend trả về {success: true/false, message: "...", email: "..."}
      final success = rawMap['success'] as bool? ?? false;
      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';
      final responseEmail = rawMap['email'] as String? ?? email;

      if (success) {
        _logger.success('✅ Gửi OTP thành công', 'AUTH');
        return {
          'status':
              'SUCCESS', // Convert sang format cũ để tương thích với Cubit
          'message': message,
          'email': responseEmail,
        };
      } else {
        // ❌ Backend trả về lỗi (có thể là rate limiting, email không tồn tại, v.v.)
        _logger.error('❌ Gửi OTP thất bại: $message', null, null, 'AUTH');

        // Kiểm tra nếu là lỗi rate limiting từ backend
        if (message.contains('còn hiệu lực') || message.contains('đợi')) {
          _logger.warning('⏱️ Backend rate limiting detected', 'AUTH');
        }

        throw Exception(_translateErrorMessage(message));
      }
    } catch (e, stackTrace) {
      _logger.error('Exception gửi OTP', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  /// ✅ Xác thực OTP (Bước 2)
  @override
  Future<dynamic> verifyOtpForForgotPassword(String email, String otp) async {
    _logger.info('[Verify OTP] Xác thực OTP cho email: $email', 'AUTH');

    try {
      // Gọi API verify OTP
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.forgotPasswordVerifyOtp,
        data: {'email': email, 'otp': otp},
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Parse response
      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';
      final success = rawMap['success'] as bool? ?? false;

      if (success) {
        _logger.success('✅ OTP hợp lệ', 'AUTH');
        return {'success': true, 'message': message};
      } else {
        _logger.error('❌ OTP không hợp lệ: $message', null, null, 'AUTH');
        throw Exception(_translateErrorMessage(message));
      }
    } catch (e, stackTrace) {
      _logger.error('Exception verify OTP', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  /// 🔐 Đặt lại mật khẩu (Bước 3)
  @override
  Future<dynamic> resetPasswordWithOtp(
    String email,
    String otp,
    String newPassword,
  ) async {
    _logger.info('[Reset Password] Đặt lại mật khẩu', 'AUTH');

    try {
      // Gọi API reset password
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.forgotPasswordResetPassword,
        data: {'email': email, 'otp': otp, 'newPassword': newPassword},
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Parse response - Backend trả về {success: true/false, message: "..."}
      final success = rawMap['success'] as bool? ?? false;
      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';

      if (success) {
        _logger.success('✅ Reset password thành công', 'AUTH');
        return {
          'status':
              'SUCCESS', // Convert sang format cũ để tương thích với Cubit
          'message': message,
        };
      } else {
        _logger.error(
          '❌ Reset password thất bại: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(_translateErrorMessage(message));
      }
    } catch (e, stackTrace) {
      _logger.error('Exception reset password', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  // ============================================
  // 👤 User Profile Update
  // ============================================

  /// ✏️ Cập nhật thông tin profile của user
  @override
  Future<dynamic> updateUserProfile(String userId, dynamic request) async {
    _logger.info(
      '[Update Profile] Cập nhật profile cho userId: $userId',
      'AUTH',
    );

    try {
      // Build endpoint với userId
      final endpoint = ApiEndpoints.updateUserProfile.replaceAll(
        '{userId}',
        userId,
      );

      _logger.debug('📡 Endpoint: $endpoint', 'AUTH');

      // ✅ Handle both Map and UpdateUserRequest
      final Map<String, dynamic> requestData;
      if (request is UpdateUserRequest) {
        requestData = request.toJson();
      } else if (request is Map<String, dynamic>) {
        requestData = request;
      } else {
        throw Exception('Invalid request type: ${request.runtimeType}');
      }

      _logger.debug('📡 Request data: $requestData', 'AUTH');

      // Gọi API update profile
      final response = await apiClient.put<dynamic>(
        endpoint,
        data: requestData,
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Parse response
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      // Parse UserModel từ response data
      final data = rawMap['data'] as Map<String, dynamic>;

      _logger.success('✅ Update profile thành công', 'AUTH');
      _logger.debug('📡 Response data keys: ${data.keys.toList()}', 'AUTH');

      // ✅ Convert numeric fields to string for compatibility
      if (data['userCode'] != null && data['userCode'] is! String) {
        data['userCode'] = data['userCode'].toString();
      }
      if (data['accountNumberBank'] != null &&
          data['accountNumberBank'] is! String) {
        data['accountNumberBank'] = data['accountNumberBank'].toString();
      }

      // Trả về data (UserModel sẽ được parse ở Cubit)
      return data;
    } on DioException catch (e, stackTrace) {
      // ✅ Parse error message từ DioException response
      _logger.error('DioException update profile', e, stackTrace, 'AUTH');

      final responseData = e.response?.data;
      if (responseData != null && responseData is Map<String, dynamic>) {
        final message =
            responseData['message'] as String? ?? 'Lỗi không xác định';
        final code = responseData['code'];

        _logger.error(
          'Server error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );

        // Parse error message để hiển thị đẹp hơn
        if (code == 4203 ||
            message.toLowerCase().contains('invalid') &&
                message.toLowerCase().contains('password')) {
          throw Exception('Mật khẩu hiện tại không đúng');
        }

        throw Exception(message);
      }

      rethrow;
    } catch (e, stackTrace) {
      _logger.error('Exception update profile', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  // ============================================
  // 📍 User Address Management Implementation
  // ============================================

  @override
  Future<List<dynamic>> getUserAddresses(String userId) async {
    try {
      _logger.info('📍 GET getUserAddresses for userId: $userId', 'AUTH');

      final endpoint = ApiEndpoints.getUserAddresses.replaceAll(
        '{userId}',
        userId,
      );

      final response = await apiClient.get<dynamic>(endpoint);
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      final data = rawMap['data'] as List<dynamic>;
      _logger.success('✅ Lấy ${data.length} địa chỉ thành công', 'AUTH');

      return data;
    } catch (e, stackTrace) {
      _logger.error('Exception getUserAddresses', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  @override
  Future<dynamic> createAddress(dynamic request) async {
    try {
      _logger.info('📍 POST createAddress', 'AUTH');

      // Convert request to Map
      final Map<String, dynamic> requestData;
      if (request is Map<String, dynamic>) {
        requestData = request;
      } else {
        requestData = (request as dynamic).toJson();
      }

      // 🔍 DEBUG: Log full request để debug server error
      _logger.debug('📡 Full Request data: ${jsonEncode(requestData)}', 'AUTH');
      print('🔍 [DEBUG] createAddress Request:');
      print(jsonEncode(requestData));

      final response = await apiClient.post<dynamic>(
        ApiEndpoints.createAddress,
        data: requestData,
      );

      // 🔍 DEBUG: Log response
      print('🔍 [DEBUG] createAddress Response: ${response.statusCode}');
      print('Response data: ${response.data}');

      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      final data = rawMap['data'] as Map<String, dynamic>;
      _logger.success('✅ Tạo địa chỉ thành công', 'AUTH');

      return data;
    } catch (e, stackTrace) {
      _logger.error('Exception createAddress', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  @override
  Future<dynamic> updateAddress(String addressId, dynamic request) async {
    try {
      _logger.info('📍 PUT updateAddress for addressId: $addressId', 'AUTH');

      // Convert request to Map
      final Map<String, dynamic> requestData;
      if (request is Map<String, dynamic>) {
        requestData = request;
      } else {
        requestData = (request as dynamic).toJson();
      }

      _logger.debug('📡 Request data: $requestData', 'AUTH');

      final endpoint = ApiEndpoints.updateAddress.replaceAll(
        '{addressId}',
        addressId,
      );

      final response = await apiClient.put<dynamic>(
        endpoint,
        data: requestData,
      );

      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      final data = rawMap['data'] as Map<String, dynamic>;
      _logger.success('✅ Cập nhật địa chỉ thành công', 'AUTH');

      return data;
    } catch (e, stackTrace) {
      _logger.error('Exception updateAddress', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    try {
      _logger.info('📍 DELETE deleteAddress for addressId: $addressId', 'AUTH');

      final endpoint = ApiEndpoints.deleteAddress.replaceAll(
        '{addressId}',
        addressId,
      );

      final response = await apiClient.delete<dynamic>(endpoint);
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Server không trả về dữ liệu hợp lệ');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 204)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? 'Lỗi không xác định';

      if (code != 1000) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      _logger.success('✅ Xóa địa chỉ thành công', 'AUTH');
    } catch (e, stackTrace) {
      _logger.error('Exception deleteAddress', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  // ============================================
  // 💖 Favorite Management Implementation
  // ============================================

  /// 💖 Thêm sản phẩm vào danh sách yêu thích
  @override
  Future<dynamic> addFavorite(String userId, String productId) async {
    _logger.info(
      '💖 [Add Favorite] Thêm sản phẩm $productId vào yêu thích',
      'AUTH',
    );

    try {
      // Backend expects userId in URL path: POST /users/{userId}/favorites/{productId}
      final endpoint = ApiEndpoints.addFavorite
          .replaceAll('{userId}', userId)
          .replaceAll('{productId}', productId);

      // Lấy access token từ cache
      final loginData = await _cacheService.getLoginData();
      final accessToken = loginData?.data.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('User chưa đăng nhập - Không có access token');
      }

      final response = await apiClient.post(
        endpoint,
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code'].toString()) ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      if (code != 1000) {
        _logger.error(
          '❌ Thêm vào yêu thích thất bại: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      _logger.success('✅ Thêm vào yêu thích thành công', 'AUTH');
      return rawMap;
    } catch (e, stackTrace) {
      _logger.error('Exception trong addFavorite', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  /// 💖 Xóa sản phẩm khỏi danh sách yêu thích
  @override
  Future<dynamic> removeFavorite(String userId, String productId) async {
    _logger.info(
      '💖 [Remove Favorite] Xóa sản phẩm $productId khỏi yêu thích',
      'AUTH',
    );

    try {
      // Backend expects userId in URL path: DELETE /users/{userId}/favorites/{productId}
      final endpoint = ApiEndpoints.removeFavorite
          .replaceAll('{userId}', userId)
          .replaceAll('{productId}', productId);

      // Lấy access token từ cache
      final loginData = await _cacheService.getLoginData();
      final accessToken = loginData?.data.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('User chưa đăng nhập - Không có access token');
      }

      final response = await apiClient.delete(
        endpoint,
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code'].toString()) ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      if (code != 1000) {
        _logger.error(
          '❌ Xóa khỏi yêu thích thất bại: $message',
          null,
          null,
          'AUTH',
        );
        throw Exception(message);
      }

      _logger.success('✅ Xóa khỏi yêu thích thành công', 'AUTH');
      return rawMap;
    } catch (e, stackTrace) {
      _logger.error('Exception trong removeFavorite', e, stackTrace, 'AUTH');
      rethrow;
    }
  }

  /// 💖 Lấy danh sách IDs sản phẩm yêu thích (không phân trang)
  ///
  /// Backend endpoint: GET /users/{userId}/favorites/list
  @override
  Future<dynamic> getFavoriteIds(String userId) async {
    try {
      print('💖 [getFavoriteIds] userId=$userId');

      final response = await apiClient.get(
        '${ApiEndpoints.users}/$userId/favorites/list',
      );

      final data = response.data;
      print(
        '✅ [getFavoriteIds] Success - Favorites count: ${(data['data'] as List).length}',
      );
      return data;
    } catch (e, stackTrace) {
      print('❌ [getFavoriteIds] Error: $e');
      print('   Stack: $stackTrace');
      rethrow;
    }
  }

  /// 💖 Lấy danh sách sản phẩm yêu thích (có phân trang) - SWR Pattern
  ///
  /// Pattern: Cache-first with background revalidation
  /// 1. Load from cache → emit immediately (isFromCache = true)
  /// 2. Fetch from API → compare with cache
  /// 3. Update cache if different → emit (isFromCache = false)
  @override
  Future<dynamic> getFavoriteProducts({
    required String userId,
    int page = 0,
    int size = 20,
  }) async {
    _logger.info(
      '💖 [Get Favorite Products - SWR] page=$page, size=$size',
      'AUTH',
    );

    final cacheKey = CacheKey.favoriteProducts(
      userId: userId,
      page: page,
      size: size,
    );

    try {
      // STEP 1: Check cache first
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      Map<String, dynamic>? cachedResponse;
      if (cachedData != null) {
        _logger.info('✅ [Favorites SWR] Cache HIT', 'AUTH');
        cachedResponse = {
          'data': cachedData,
          'code': 1000,
          'message': 'From cache',
        };
      }

      // STEP 2: Fetch from API (always, even if cache exists)
      final endpoint = ApiEndpoints.getFavoriteProducts.replaceAll(
        '{userId}',
        userId,
      );

      final queryString = ApiEndpoints.buildQueryString({
        'page': page.toString(),
        'size': size.toString(),
      });

      final fullEndpoint = '$endpoint$queryString';

      // Lấy access token từ cache
      final loginData = await _cacheService.getLoginData();
      final accessToken = loginData?.data.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        _logger.error('❌ [Favorites SWR] No access token', null, null, 'AUTH');
        if (cachedResponse != null) {
          return cachedResponse; // Return cache if no token
        }
        throw Exception('User chưa đăng nhập - Không có access token');
      }

      _logger.debug('📡 [Favorites SWR] API Call: $fullEndpoint', 'AUTH');

      final response = await apiClient.get(
        fullEndpoint,
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code'].toString()) ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          '❌ [Favorites SWR] API Error: $message',
          null,
          null,
          'AUTH',
        );
        if (cachedResponse != null) {
          return cachedResponse; // Return cache on API error
        }
        throw Exception(message);
      }

      final data = rawMap['data'];
      final contentCount = (data['content'] as List?)?.length ?? 0;
      _logger.success(
        '✅ [Favorites SWR] API returned $contentCount products',
        'AUTH',
      );

      // STEP 3: Save to cache
      await _cacheManager.set(
        cacheKey,
        data,
        CachePolicy.products, // 5 minutes TTL
      );

      // STEP 4: Compare and return
      final apiResponse = {'data': data, 'code': code, 'message': message};

      // If we had cache, compare content
      if (cachedData != null) {
        final cacheContent =
            (cachedData['content'] as List?)?.map((e) => e['id']).toList() ??
            [];
        final apiContent =
            (data['content'] as List?)?.map((e) => e['id']).toList() ?? [];

        if (jsonEncode(cacheContent) != jsonEncode(apiContent)) {
          _logger.info(
            '🔄 [Favorites SWR] Cache outdated, using API data',
            'AUTH',
          );
        } else {
          _logger.info('✅ [Favorites SWR] Cache is fresh', 'AUTH');
        }
      }

      return apiResponse;
    } catch (e, stackTrace) {
      _logger.error(
        'Exception trong getFavoriteProducts',
        e,
        stackTrace,
        'AUTH',
      );

      // Return cache on error if available
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        _logger.info('⚠️ [Favorites SWR] Returning cache due to error', 'AUTH');
        return {
          'data': cachedData,
          'code': 1000,
          'message': 'From cache (API error)',
        };
      }
      rethrow;
    }
  }

  /// 💖 Lấy thông tin sản phẩm với trạng thái yêu thích
  @override
  Future<dynamic> getProductWithFavoriteStatus(
    String productId, {
    String? userId,
  }) async {
    _logger.info(
      '💖 [Get Product With Favorite] Lấy sản phẩm $productId với favorite status',
      'AUTH',
    );

    try {
      final endpoint = ApiEndpoints.getProductWithFavoriteStatus.replaceAll(
        '{productId}',
        productId,
      );

      // Lấy access token từ cache (optional cho endpoint này)
      final loginData = await _cacheService.getLoginData();
      final accessToken = loginData?.data.accessToken;

      Map<String, dynamic>? headers;
      if (accessToken != null && accessToken.isNotEmpty) {
        headers = {'Authorization': 'Bearer $accessToken'};
      }

      final response = await apiClient.get(endpoint, headers: headers);

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      _logger.debug('📡 Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code'].toString()) ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error('❌ Lấy sản phẩm thất bại: $message', null, null, 'AUTH');
        throw Exception(message);
      }

      _logger.success('✅ Lấy sản phẩm với favorite status thành công', 'AUTH');
      return rawMap['data']; // Trả về ProductResponse data
    } catch (e, stackTrace) {
      _logger.error(
        'Exception trong getProductWithFavoriteStatus',
        e,
        stackTrace,
        'AUTH',
      );
      rethrow;
    }
  }

  // ============================================
  // 🔔 Device/FCM Token Management
  // ============================================

  /// 🔔 Đăng ký FCM token lên server
  ///
  /// Gọi API này để đảm bảo server có FCM token mới nhất
  /// Đặc biệt quan trọng khi:
  /// - Auto-login (FCM token có thể đã thay đổi)
  /// - FCM token được refresh
  ///
  /// [fcmToken] FCM token của thiết bị
  /// [deviceType] Loại thiết bị (ANDROID/IOS/WEB)
  /// [deviceInfo] Thông tin thiết bị (optional)
  ///
  /// Backend endpoint: POST /devices/register
  @override
  Future<dynamic> registerDevice({
    required String fcmToken,
    required String deviceType,
    String? deviceInfo,
  }) async {
    _logger.info('🔔 [registerDevice] Đăng ký FCM token lên server', 'AUTH');
    _logger.debug('   FCM Token: ${fcmToken.substring(0, 30)}...', 'AUTH');
    _logger.debug('   Device Type: $deviceType', 'AUTH');
    _logger.debug('   Device Info: $deviceInfo', 'AUTH');

    try {
      final requestBody = {
        'fcmToken': fcmToken,
        'deviceType': deviceType,
        if (deviceInfo != null) 'deviceInfo': deviceInfo,
      };

      print('');
      print(
        '🔔 ═══════════════════════════════════════════════════════════════',
      );
      print('🔔 [AuthRepo] REGISTER DEVICE - FCM TOKEN DEBUG:');
      print('🔔 [AuthRepo] FCM Token: ${fcmToken.substring(0, 50)}...');
      print('🔔 [AuthRepo] Device Type: $deviceType');
      print('🔔 [AuthRepo] Device Info: $deviceInfo');
      print('🔔 [AuthRepo] Request Body: $requestBody');
      print(
        '🔔 ═══════════════════════════════════════════════════════════════',
      );
      print('');

      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.registerDevice,
        data: requestBody,
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        _logger.warning('⚠️ [registerDevice] Response data is null', 'AUTH');
        return {'success': false, 'message': 'Response data is null'};
      }

      _logger.debug('📡 [registerDevice] Raw response: $rawMap', 'AUTH');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code'].toString()) ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      if (code == 1000) {
        _logger.success(
          '✅ [registerDevice] FCM token registered successfully',
          'AUTH',
        );
        print('✅ [AuthRepo] FCM Token đã được đăng ký lên server thành công!');
        return {'success': true, 'message': message, 'data': rawMap['data']};
      } else {
        _logger.warning(
          '⚠️ [registerDevice] Registration failed: $message',
          'AUTH',
        );
        return {'success': false, 'message': message};
      }
    } catch (e, stackTrace) {
      _logger.error('❌ [registerDevice] Exception', e, stackTrace, 'AUTH');
      print('❌ [AuthRepo] Lỗi đăng ký FCM token: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Implement abstract methods từ BaseRepository
  @override
  Future<void> clearCache() async {
    await _cacheService.clearLoginData();
  }

  @override
  Future<void> refresh() async {
    // TODO: Implement refresh token logic
  }
}
