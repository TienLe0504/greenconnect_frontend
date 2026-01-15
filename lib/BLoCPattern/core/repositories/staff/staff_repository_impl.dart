import 'dart:convert';
import 'package:green_connect/BLoCPattern/common/error_handler.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/base_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/staff/staff_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/get_non_customer_users_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/get_non_customer_users_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/filter_users_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/filter_users_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/update_user_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/invite_user_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/invite_user_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/resend_activation_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:green_connect/BLoCPattern/core/responses/user/user_response.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/BLoCPattern/core/api/api_response.dart';

/// 👥 Staff Repository Implementation với SWR Pattern
///
/// Luồng SWR (Stale-While-Revalidate):
/// 1. Stale (Cũ): Ngay lập tức trả về dữ liệu từ cache (nếu có)
/// 2. While-Revalidate: Âm thầm gọi API server để lấy dữ liệu mới
/// 3. So sánh: Khi có dữ liệu server, so sánh với cache
/// 4. Cập nhật: Nếu khác, cập nhật cache và trả về dữ liệu mới
class StaffRepositoryImpl extends BaseRepository implements StaffRepository {
  final _StaffCacheService _cacheService;
  final LoggerService _logger = LoggerService();
  late final ErrorHandler _errorHandler;

  StaffRepositoryImpl({ApiClient? apiClient, _StaffCacheService? cacheService})
    : _cacheService = cacheService ?? _StaffCacheService(),
      super(apiClient: apiClient) {
    _errorHandler = ErrorHandler(logger: _logger, tag: 'STAFF');
  }

  @override
  Future<GetNonCustomerUsersResponse> getNonCustomerUsers(
    GetNonCustomerUsersRequest request, {
    OnNonCustomerUsersDataReceived? onDataReceived,
  }) async {
    _logger.info(
      '👥 [Get Non-Customer Users] START - Page: ${request.pageNumber}, Size: ${request.pageSize}',
      'STAFF',
    );

    // 🔑 Tạo params cho cache
    final cacheParams = {
      'type': 'non_customer_users',
      'pageNumber': request.pageNumber,
      'pageSize': request.pageSize,
      'sort': request.sort,
      'sortDirection': request.sortDirection,
    };

    try {
      // 1️⃣ STALE: Lấy dữ liệu từ cache trước (nếu có)
      final cachedData = await _cacheService.get<GetNonCustomerUsersResponse>(
        cacheParams,
        (json) =>
            GetNonCustomerUsersResponse.fromJson(json as Map<String, dynamic>),
      );

      if (cachedData != null) {
        _logger.info('✅ [SWR] Returning cached data immediately', 'STAFF');

        // Emit cached data ngay lập tức
        onDataReceived?.call(cachedData, isFromCache: true);

        // 2️⃣ WHILE-REVALIDATE: Âm thầm fetch data mới từ server
        _revalidateNonCustomerUsers(
          request,
          cacheParams,
          cachedData,
          onDataReceived,
        );

        return cachedData;
      }

      // ⏳ Không có cache, phải đợi fetch từ server
      _logger.info('❌ [SWR] No cache, fetching from server...', 'STAFF');
      final serverResponse = await _fetchNonCustomerUsersFromServer(
        request,
        cacheParams,
      );

      // Emit fresh data
      onDataReceived?.call(serverResponse, isFromCache: false);

      return serverResponse;
    } catch (e, stackTrace) {
      _logger.error('❌ [Get Non-Customer Users] Error', e, stackTrace, 'STAFF');
      rethrow;
    }
  }

  @override
  Future<FilterUsersResponse> filterUsers(
    FilterUsersRequest request, {
    OnFilterUsersDataReceived? onDataReceived,
  }) async {
    _logger.info(
      '🔍 [Filter Users] START - Search: ${request.searchField}, Status: ${request.status}, Roles: ${request.roles}',
      'STAFF',
    );

    // 🔑 Tạo params cho cache
    final cacheParams = {'type': 'filter_users', ...request.toJson()};

    try {
      // 1️⃣ STALE: Lấy dữ liệu từ cache trước (nếu có)
      final cachedData = await _cacheService.get<FilterUsersResponse>(
        cacheParams,
        (json) => FilterUsersResponse.fromJson(json as Map<String, dynamic>),
      );

      if (cachedData != null) {
        _logger.info(
          '✅ [SWR] Returning cached filter data immediately',
          'STAFF',
        );

        // Emit cached data ngay lập tức
        onDataReceived?.call(cachedData, isFromCache: true);

        // 2️⃣ WHILE-REVALIDATE: Âm thầm fetch data mới từ server
        _revalidateFilterUsers(
          request,
          cacheParams,
          cachedData,
          onDataReceived,
        );

        return cachedData;
      }

      // ⏳ Không có cache, phải đợi fetch từ server
      _logger.info('❌ [SWR] No cache, fetching from server...', 'STAFF');
      final serverResponse = await _fetchFilterUsersFromServer(
        request,
        cacheParams,
      );

      // Emit fresh data
      onDataReceived?.call(serverResponse, isFromCache: false);

      return serverResponse;
    } catch (e, stackTrace) {
      _logger.error('❌ [Filter Users] Error', e, stackTrace, 'STAFF');
      rethrow;
    }
  }

  /// 🔄 REVALIDATE: Âm thầm fetch data mới và so sánh với cache
  Future<void> _revalidateNonCustomerUsers(
    GetNonCustomerUsersRequest request,
    Map<String, dynamic> cacheParams,
    GetNonCustomerUsersResponse cachedResponse,
    OnNonCustomerUsersDataReceived? onDataReceived,
  ) async {
    try {
      _logger.info('🔄 [SWR] Revalidating non-customer users...', 'STAFF');

      // Fetch dữ liệu mới từ server (skipCache = false để cập nhật cache)
      final serverResponse = await _fetchNonCustomerUsersFromServer(
        request,
        cacheParams,
        skipCache: false, // ✅ Cho phép cập nhật cache
      );

      // 3️⃣ SO SÁNH: Kiểm tra xem dữ liệu có thay đổi không
      // ⚠️ Dùng toJsonForCache() để có List<Map> thay vì List<UserModel>
      if (_hasDataChanged(
        cachedResponse.toJsonForCache(),
        serverResponse.toJsonForCache(),
      )) {
        _logger.info('📝 [SWR] Data changed, cache updated', 'STAFF');
        // 4️⃣ EMIT: Thông báo có dữ liệu mới từ server
        onDataReceived?.call(serverResponse, isFromCache: false);
      } else {
        _logger.info('✅ [SWR] Data unchanged, no update needed', 'STAFF');
      }
    } catch (e, stackTrace) {
      _logger.error('⚠️ [SWR] Revalidation failed', e, stackTrace, 'STAFF');
      // Không throw lỗi, vì user đã nhận được dữ liệu cũ
    }
  }

  /// 🔄 REVALIDATE: Âm thầm fetch filter data mới và so sánh với cache
  Future<void> _revalidateFilterUsers(
    FilterUsersRequest request,
    Map<String, dynamic> cacheParams,
    FilterUsersResponse cachedResponse,
    OnFilterUsersDataReceived? onDataReceived,
  ) async {
    try {
      _logger.info('🔄 [SWR] Revalidating filter users...', 'STAFF');

      // Fetch dữ liệu mới từ server (skipCache = false để cập nhật cache)
      final serverResponse = await _fetchFilterUsersFromServer(
        request,
        cacheParams,
        skipCache: false, // ✅ Cho phép cập nhật cache
      );

      // 3️⃣ SO SÁNH: Kiểm tra xem dữ liệu có thay đổi không
      // ⚠️ Dùng toJsonForCache() để có List<Map> thay vì List<UserModel>
      if (_hasDataChanged(
        cachedResponse.toJsonForCache(),
        serverResponse.toJsonForCache(),
      )) {
        _logger.info('📝 [SWR] Filter data changed, cache updated', 'STAFF');
        // 4️⃣ EMIT: Thông báo có dữ liệu mới từ server
        onDataReceived?.call(serverResponse, isFromCache: false);
      } else {
        _logger.info(
          '✅ [SWR] Filter data unchanged, no update needed',
          'STAFF',
        );
      }
    } catch (e, stackTrace) {
      _logger.error('⚠️ [SWR] Revalidation failed', e, stackTrace, 'STAFF');
      // Không throw lỗi, vì user đã nhận được dữ liệu cũ
    }
  }

  /// 📡 Fetch non-customer users từ server
  Future<GetNonCustomerUsersResponse> _fetchNonCustomerUsersFromServer(
    GetNonCustomerUsersRequest request,
    Map<String, dynamic> cacheParams, {
    bool skipCache = false,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.getNonCustomerUsers,
      queryParameters: request.toJson(),
    );

    final rawMap = _errorHandler.extractResponseMap(response);
    if (rawMap == null) {
      throw Exception('Không nhận được dữ liệu từ server');
    }

    _logger.debug('📡 Raw response: $rawMap', 'STAFF');

    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    if (code != 1000 || !rawMap.containsKey('data')) {
      throw Exception(message);
    }

    final data = rawMap['data'] as Map<String, dynamic>;
    final staffResponse = GetNonCustomerUsersResponse.fromJson(data);

    // 4️⃣ CẬP NHẬT CACHE - Convert sang JSON thuần túy (deep conversion)
    if (!skipCache) {
      await _cacheService.set(cacheParams, staffResponse.toJsonForCache());
      _logger.info('💾 [SWR] Data cached successfully', 'STAFF');
    }

    return staffResponse;
  }

  /// 📡 Fetch filter users từ server
  Future<FilterUsersResponse> _fetchFilterUsersFromServer(
    FilterUsersRequest request,
    Map<String, dynamic> cacheParams, {
    bool skipCache = false,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.filterUsers,
      queryParameters: request.toJson(),
    );

    final rawMap = _errorHandler.extractResponseMap(response);
    if (rawMap == null) {
      throw Exception('Không nhận được dữ liệu từ server');
    }

    _logger.debug('📡 Raw filter response: $rawMap', 'STAFF');

    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    if (code != 1000 || !rawMap.containsKey('data')) {
      throw Exception(message);
    }

    final data = rawMap['data'] as Map<String, dynamic>;
    final filterResponse = FilterUsersResponse.fromJson(data);

    // 4️⃣ CẬP NHẬT CACHE - Convert sang JSON thuần túy (deep conversion)
    if (!skipCache) {
      await _cacheService.set(cacheParams, filterResponse.toJsonForCache());
      _logger.info('💾 [SWR] Filter data cached successfully', 'STAFF');
    }

    return filterResponse;
  }

  /// 🔍 So sánh 2 map để kiểm tra xem dữ liệu có thay đổi không
  bool _hasDataChanged(
    Map<String, dynamic> cached,
    Map<String, dynamic> fresh,
  ) {
    // So sánh totalElements và users length
    final cachedTotal = cached['totalElements'] ?? 0;
    final freshTotal = fresh['totalElements'] ?? 0;

    if (cachedTotal != freshTotal) return true;

    // So sánh users (compare by ID and basic info)
    final cachedUsers = cached['users'] as List? ?? [];
    final freshUsers = fresh['users'] as List? ?? [];

    if (cachedUsers.length != freshUsers.length) return true;

    // So sánh từng user (comprehensive comparison)
    for (int i = 0; i < cachedUsers.length; i++) {
      final cachedUser = cachedUsers[i] as Map<String, dynamic>;
      final freshUser = freshUsers[i] as Map<String, dynamic>;

      // So sánh các trường quan trọng
      if (cachedUser['id'] != freshUser['id'] ||
          cachedUser['email'] != freshUser['email'] ||
          cachedUser['status'] != freshUser['status'] ||
          cachedUser['updatedAt'] != freshUser['updatedAt']) {
        return true;
      }

      // So sánh roles (List comparison)
      final cachedRoles = cachedUser['roles'] as List? ?? [];
      final freshRoles = freshUser['roles'] as List? ?? [];

      if (cachedRoles.length != freshRoles.length) return true;

      // So sánh từng role
      final cachedRolesSet = Set.from(cachedRoles);
      final freshRolesSet = Set.from(freshRoles);
      if (!cachedRolesSet.containsAll(freshRolesSet) ||
          !freshRolesSet.containsAll(cachedRolesSet)) {
        return true;
      }
    }

    return false;
  }

  @override
  Future<void> clearStaffCache() async {
    await _cacheService.clearAll();
    _logger.info('🗑️ [Staff] Cache cleared', 'STAFF');
  }

  /// 🔄 Update user (status and/or roles)
  @override
  Future<UserModel> updateUser(UpdateUserRequest request) async {
    _logger.info(
      '✏️ [Update User] START - Email: ${request.email}, Status: ${request.status}, Roles: ${request.roles}',
      'STAFF',
    );

    try {
      final response = await apiClient.put<Map<String, dynamic>>(
        '${ApiEndpoints.updateUser}/${request.email}',
        data: request.toJson(),
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw update response: $rawMap', 'STAFF');

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        throw Exception(message);
      }

      final data = rawMap['data'] as Map<String, dynamic>;
      final updatedUser = UserModel.fromJson(data);

      // 🗑️ Clear cache after successful update
      await clearStaffCache();
      _logger.info('✅ [Update User] Success - Cache cleared', 'STAFF');

      return updatedUser;
    } catch (e, stackTrace) {
      _logger.error('❌ [Update User] Error', e, stackTrace, 'STAFF');
      rethrow;
    }
  }

  @override
  Future<void> refresh() async {
    await clearStaffCache();
    _logger.info('🔄 [Staff] Repository refreshed', 'STAFF');
  }

  @override
  Future<void> clearCache() async {
    await clearStaffCache();
  }

  /// 📨 Mời user mới (admin only)
  @override
  Future<InvitationResponse> inviteUser(InviteUserRequest request) async {
    _logger.info(
      '📨 [Invite User] START - Email: ${request.email}, Roles: ${request.roles}',
      'STAFF',
    );

    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.inviteUser,
        data: request.toJson(),
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        _logger.error(
          '❌ [Invite User] No response from server',
          null,
          null,
          'STAFF',
        );
        // ✅ Return error response thay vì throw exception
        return InvitationResponse.error(
          email: request.email,
          errorMessage: 'Không thể kết nối đến server. Vui lòng thử lại sau.',
        );
      }

      _logger.debug('📡 Raw invite response: $rawMap', 'STAFF');

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      // ✅ Xử lý các mã lỗi cụ thể
      if (code != 1000) {
        String errorMessage;

        if (code == 5000) {
          // Server error - thông báo thân thiện
          errorMessage = 'Không thể gửi lời mời. Vui lòng thử lại sau.';
          _logger.error(
            '❌ [Invite User] Server error (5000)',
            null,
            null,
            'STAFF',
          );
        } else if (code == 4000 || code == 4001) {
          // Validation error
          errorMessage = message.isNotEmpty
              ? message
              : 'Email hoặc vai trò không hợp lệ. Vui lòng kiểm tra lại.';
        } else if (code == 4003) {
          // Duplicate email
          errorMessage = message.isNotEmpty
              ? message
              : 'Email này đã tồn tại trong hệ thống.';
        } else if (code == 4010) {
          // Unauthorized
          errorMessage = 'Bạn không có quyền thực hiện chức năng này.';
        } else {
          // Other errors - use server message if available
          errorMessage = message.isNotEmpty
              ? message
              : 'Không thể gửi lời mời. Vui lòng thử lại sau.';
        }

        // ✅ Return error response thay vì throw exception
        return InvitationResponse.error(
          email: request.email,
          errorMessage: errorMessage,
        );
      }

      // ✅ Kiểm tra data field
      if (!rawMap.containsKey('data')) {
        _logger.error(
          '❌ [Invite User] No data field in response',
          null,
          null,
          'STAFF',
        );
        // ✅ Return error response thay vì throw exception
        return InvitationResponse.error(
          email: request.email,
          errorMessage:
              'Phản hồi từ server không hợp lệ. Vui lòng thử lại sau.',
        );
      }

      final data = rawMap['data'] as Map<String, dynamic>;
      final invitationResponse = InvitationResponse.fromJson(data);

      // 🗑️ Clear cache CHỈ KHI thành công
      await clearStaffCache();
      _logger.info('✅ [Invite User] Success - Cache cleared', 'STAFF');

      return invitationResponse;
    } catch (e, stackTrace) {
      _logger.error('❌ [Invite User] Error', e, stackTrace, 'STAFF');
      // ✅ Return error response thay vì rethrow
      return InvitationResponse.error(
        email: request.email,
        errorMessage: 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại sau.',
      );
    }
  }

  /// 🔄 Gửi lại email kích hoạt (admin only)
  @override
  Future<InvitationResponse> resendActivation(
    ResendActivationRequest request,
  ) async {
    _logger.info(
      '🔄 [Resend Activation] START - Email: ${request.email}',
      'STAFF',
    );

    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.resendActivation,
        data: request.toJson(),
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        _logger.error(
          '❌ [Resend Activation] No response from server',
          null,
          null,
          'STAFF',
        );
        // ✅ Return error response thay vì throw exception
        return InvitationResponse.error(
          email: request.email,
          errorMessage: 'Không thể kết nối đến server. Vui lòng thử lại sau.',
        );
      }

      _logger.debug('📡 Raw resend response: $rawMap', 'STAFF');

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      // ✅ Xử lý các mã lỗi cụ thể
      if (code != 1000) {
        String errorMessage;

        if (code == 5000) {
          // Server error - thông báo thân thiện
          errorMessage = 'Không thể gửi lại email. Vui lòng thử lại sau.';
          _logger.error(
            '❌ [Resend Activation] Server error (5000)',
            null,
            null,
            'STAFF',
          );
        } else if (code == 4000 || code == 4001) {
          // Validation error
          errorMessage = message.isNotEmpty
              ? message
              : 'Email không hợp lệ. Vui lòng kiểm tra lại.';
        } else if (code == 4004) {
          // User not found
          errorMessage = message.isNotEmpty
              ? message
              : 'Không tìm thấy người dùng với email này.';
        } else if (code == 4010) {
          // Unauthorized
          errorMessage = 'Bạn không có quyền thực hiện chức năng này.';
        } else {
          // Other errors - use server message if available
          errorMessage = message.isNotEmpty
              ? message
              : 'Không thể gửi lại email. Vui lòng thử lại sau.';
        }

        // ✅ Return error response thay vì throw exception
        return InvitationResponse.error(
          email: request.email,
          errorMessage: errorMessage,
        );
      }

      // ✅ Kiểm tra data field
      if (!rawMap.containsKey('data')) {
        _logger.error(
          '❌ [Resend Activation] No data field in response',
          null,
          null,
          'STAFF',
        );
        // ✅ Return error response thay vì throw exception
        return InvitationResponse.error(
          email: request.email,
          errorMessage:
              'Phản hồi từ server không hợp lệ. Vui lòng thử lại sau.',
        );
      }

      final data = rawMap['data'] as Map<String, dynamic>;
      final invitationResponse = InvitationResponse.fromJson(data);

      // ℹ️ KHÔNG clear cache vì resend không thay đổi dữ liệu user
      _logger.info('✅ [Resend Activation] Success', 'STAFF');

      return invitationResponse;
    } catch (e, stackTrace) {
      _logger.error('❌ [Resend Activation] Error', e, stackTrace, 'STAFF');
      // ✅ Return error response thay vì rethrow
      return InvitationResponse.error(
        email: request.email,
        errorMessage: 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại sau.',
      );
    }
  }

  @override
  Future<UserModel> reset2FA(String email) async {
    _logger.info('🔐 [Reset 2FA] START - Email: $email', 'STAFF');

    try {
      // Gọi API DELETE /admin/users/{email}/reset-2fa
      final endpoint = ApiEndpoints.reset2FA(email);
      final response = await apiClient.delete<Map<String, dynamic>>(
        endpoint,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        final errorMessage = response.message ?? 'Không thể reset 2FA';
        _logger.error(
          '❌ [Reset 2FA] Failed - $errorMessage',
          null,
          null,
          'STAFF',
        );
        throw Exception(errorMessage);
      }

      // 🐛 DEBUG: Log response data để xem cấu trúc
      _logger.info(
        '🐛 DEBUG: [Reset 2FA] Response data: ${response.data}',
        'STAFF',
      );

      // Parse UserResponse từ response.data['data'] (nested structure)
      final userResponse = UserResponse.fromJson(
        response.data!['data'] as Map<String, dynamic>,
      );

      // Convert UserResponse → UserModel
      final updatedUser = UserModel(
        id: userResponse.id,
        email: userResponse.email,
        fullName: userResponse.fullName ?? '',
        phoneNumber: userResponse.phoneNumber,
        avatarUrl: userResponse.avatarUrl,
        provider: userResponse.provider,
        roles: userResponse.roles,
        primaryRole: userResponse.primaryRole,
        status: userResponse.status,
        userCode: userResponse.userCode?.toString(),
        loyaltyPoints: userResponse.loyaltyPoints ?? 0.0,
        totalPaymentAmount: userResponse.totalPaymentAmount,
        nameAccountBank: userResponse.nameAccountBank,
        nameBank: userResponse.nameBank,
        accountNumberBank: userResponse.accountNumberBank,
        nameBankCode: userResponse.nameBankCode,
        preferredPaymentMethod: userResponse.preferredPaymentMethod,
        totpEnabled: userResponse.totpEnabled ?? false,
        createdAt: userResponse.createdAt ?? '',
        updatedAt: userResponse.updatedAt ?? '',
      );

      _logger.info(
        '✅ [Reset 2FA] Success - User: ${updatedUser.email}',
        'STAFF',
      );

      return updatedUser;
    } catch (e, stackTrace) {
      _logger.error('❌ [Reset 2FA] Error', e, stackTrace, 'STAFF');
      rethrow;
    }
  }
}

/// 💾 Staff Cache Service - Quản lý cache cho staff data
class _StaffCacheService extends BaseCacheService<Map<String, dynamic>> {
  _StaffCacheService() : super(policy: CachePolicy.userProfile);

  @override
  String generateKey(Map<String, dynamic> params) {
    // Loại bỏ các giá trị null
    final cleanParams = Map<String, dynamic>.from(params)
      ..removeWhere((key, value) => value == null);

    final type = cleanParams['type'] ?? 'staff_data';
    final paramsString = jsonEncode(cleanParams);
    return 'staff:$type:$paramsString';
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('staff:*');
  }
}
