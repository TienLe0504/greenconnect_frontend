import '../../api/api_client.dart';
import '../../api/api_endpoints.dart';
import '../../api/api_response.dart';

/// 👤 User Repository
///
/// Xử lý các API calls liên quan đến user (profile, loyalty info, etc.)
class UserRepository {
  final ApiClient _apiClient;

  UserRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  /// 💰 Lấy thông tin loyalty points và total payment amount
  ///
  /// Endpoint: GET /users/{userId}/loyalty-info
  /// Returns: {"code": 1000, "message": "...", "data": {"loyaltyPoints": BigDecimal, "totalPaymentAmount": BigDecimal}}
  Future<ApiResponse<Map<String, double>>> getUserLoyaltyInfo(
    String userId,
  ) async {
    try {
      print('💰 [UserRepository] Getting loyalty info for user: $userId');

      final endpoint = ApiEndpoints.userLoyaltyInfo.replaceAll(
        '{userId}',
        userId,
      );

      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('🔍 [UserRepository] Raw response.data: ${response.data}');

      if (response.success && response.data != null) {
        // ✅ API trả về: {"code": 1000, "message": "...", "data": {...}}
        // Nên cần lấy response.data['data'] để lấy loyalty info
        final rawData = response.data!;
        final loyaltyInfo = rawData['data'] as Map<String, dynamic>?;

        print('🔍 [UserRepository] Extracted loyaltyInfo: $loyaltyInfo');

        if (loyaltyInfo == null) {
          print('❌ [UserRepository] loyaltyInfo is null in response');
          return ApiResponse.error(
            message: 'Loyalty info not found in response',
          );
        }

        final result = {
          'loyaltyPoints':
              (loyaltyInfo['loyaltyPoints'] as num?)?.toDouble() ?? 0.0,
          'totalPaymentAmount':
              (loyaltyInfo['totalPaymentAmount'] as num?)?.toDouble() ?? 0.0,
        };

        print('✅ [UserRepository] Loyalty info retrieved successfully');
        print('   Loyalty Points: ${result['loyaltyPoints']}');
        print('   Total Payment: ${result['totalPaymentAmount']}');

        return ApiResponse.success(
          data: result,
          message: response.message ?? 'Success',
        );
      }

      print('❌ [UserRepository] Failed to get loyalty info');
      return ApiResponse.error(
        message: response.message ?? 'Failed to get loyalty info',
      );
    } catch (e) {
      print('❌ [UserRepository] Error getting loyalty info: $e');
      return ApiResponse.error(message: 'Error: ${e.toString()}');
    }
  }
}
