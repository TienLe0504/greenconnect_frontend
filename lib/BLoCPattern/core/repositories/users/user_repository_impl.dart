import '../../api/api_client.dart';
import '../../api/api_endpoints.dart';
import '../../cache/cache_manager.dart';
import '../../cache/services/user_cache_service.dart';
import '../../services/cloudinary_service.dart';
import '../base_repository.dart';
import 'user_repository.dart';

/// 👤 User Repository Implementation
class UserRepositoryImpl extends BaseRepository implements UserRepository {
  final UserCacheService _cacheService;
  final CloudinaryService _cloudinaryService;

  UserRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    UserCacheService? cacheService,
    CloudinaryService? cloudinaryService,
  }) : _cacheService = cacheService ?? UserCacheService(),
       _cloudinaryService = cloudinaryService ?? CloudinaryService(),
       super(apiClient: apiClient, cacheManager: cacheManager);

  @override
  Future<dynamic> login(String email, String password) async {
    final response = await apiClient.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
      fromJson: (data) => data,
    );

    if (response.success && response.data != null) {
      // TODO: Save tokens to secure storage
      // await _saveTokens(response.data['accessToken'], response.data['refreshToken']);
      return response.data;
    }

    throw Exception(response.message ?? 'Login failed');
  }

  @override
  Future<dynamic> loginWithGoogle() async {
    // TODO: Implement Google Sign In
    throw UnimplementedError('Google Sign In not implemented');
  }

  @override
  Future<dynamic> register(Map<String, dynamic> userData) async {
    final response = await apiClient.post(
      ApiEndpoints.register,
      data: userData,
      fromJson: (data) => data,
    );

    if (response.success) {
      return response.data;
    }

    throw Exception(response.message ?? 'Registration failed');
  }

  @override
  Future<void> logout() async {
    await apiClient.post(ApiEndpoints.logout);
    await clearUserCache();
    // TODO: Clear tokens from secure storage
  }

  @override
  Future<dynamic> getCurrentUser() async {
    // Try cache first
    final cached = await _cacheService.getCurrentUser((data) => data);
    if (cached != null) return cached;

    // Fetch from API
    final response = await apiClient.get(
      ApiEndpoints.users, // Adjust endpoint
      fromJson: (data) => data,
    );

    if (response.success && response.data != null) {
      await _cacheService.setCurrentUser(response.data!);
      return response.data;
    }

    throw Exception('Failed to load user');
  }

  @override
  Future<dynamic> getUserById(String userId) async {
    final endpoint = ApiEndpoints.replaceParams(ApiEndpoints.userById, {
      'id': userId,
    });

    final response = await apiClient.get(endpoint, fromJson: (data) => data);

    if (response.success) {
      return response.data;
    }

    throw Exception('User not found');
  }

  @override
  Future<dynamic> updateProfile(Map<String, dynamic> data) async {
    final response = await apiClient.put(
      ApiEndpoints.users,
      data: data,
      fromJson: (data) => data,
    );

    if (response.success && response.data != null) {
      await _cacheService.setCurrentUser(response.data!);
      return response.data;
    }

    throw Exception('Thât bại khi cập nhật hồ sơ');
  }

  @override
  Future<String> uploadAvatar(String filePath) async {
    return await _cloudinaryService.uploadImage(filePath, folder: 'avatars');
  }

  @override
  Future<void> changePassword(String oldPassword, String newPassword) async {
    await apiClient.post(
      '/api/auth/change-password',
      data: {'oldPassword': oldPassword, 'newPassword': newPassword},
    );
  }

  @override
  Future<void> resetPassword(String email) async {
    await apiClient.post('/api/auth/reset-password', data: {'email': email});
  }

  @override
  Future<void> sendOtp(String email) async {
    await apiClient.post(ApiEndpoints.sendOtp, data: {'email': email});
  }

  @override
  Future<bool> verifyOtp(String email, String otpCode) async {
    final response = await apiClient.post<bool>(
      ApiEndpoints.verifyOtp,
      data: {'email': email, 'otpCode': otpCode},
      fromJson: (data) => data['verified'] as bool,
    );

    return response.data ?? false;
  }

  @override
  Future<void> clearUserCache() async {
    await _cacheService.clearAll();
  }

  @override
  Future<void> clearCache() async {
    await clearUserCache();
  }

  @override
  Future<void> refresh() async {
    await clearUserCache();
  }
}
