import 'package:jwt_decoder/jwt_decoder.dart';

/// 🔐 JWT Helper - Giải mã và xử lý JWT Token
///
/// Chức năng:
/// - Decode JWT để lấy payload
/// - Extract roles từ token
/// - Kiểm tra token còn hạn không
/// - Extract userId, email, và các claims khác
class JwtHelper {
  /// 📝 Decode JWT token và trả về payload
  ///
  /// Returns null nếu token invalid hoặc không thể decode
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      return JwtDecoder.decode(token);
    } catch (e) {
      print('❌ Failed to decode token: $e');
      return null;
    }
  }

  /// 🎭 Lấy danh sách roles từ access token
  ///
  /// Backend JWT payload structure (hỗ trợ nhiều format):
  /// ```json
  /// // Format 1: roles array
  /// {
  ///   "sub": "userId",
  ///   "roles": ["ADMIN", "SUPPLIER"]
  /// }
  ///
  /// // Format 2: roles string
  /// {
  ///   "sub": "userId",
  ///   "roles": "ADMIN"
  /// }
  ///
  /// // Format 3: role string (single)
  /// {
  ///   "sub": "userId",
  ///   "role": "ADMIN"
  /// }
  /// ```
  ///
  /// Returns: List<String> roles hoặc empty list nếu không có roles
  static List<String> getRolesFromToken(String token) {
    try {
      final payload = decodeToken(token);
      if (payload == null) return [];

      // Thử lấy từ field "roles" trước
      var rolesData = payload['roles'];

      // Nếu không có "roles", thử lấy từ field "role"
      if (rolesData == null) {
        rolesData = payload['role'];
      }

      // Xử lý nhiều trường hợp cấu trúc roles
      if (rolesData == null) return [];

      if (rolesData is List) {
        return rolesData.map((e) => e.toString()).toList();
      }

      if (rolesData is String) {
        return [rolesData];
      }

      return [];
    } catch (e) {
      print('❌ Failed to extract roles from token: $e');
      return [];
    }
  }

  /// ⏰ Kiểm tra token có còn hạn không
  ///
  /// Returns:
  /// - true: Token đã hết hạn
  /// - false: Token còn hạn
  static bool isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      print('❌ Failed to check token expiration: $e');
      return true; // Coi như hết hạn nếu không check được
    }
  }

  /// 🆔 Lấy userId từ token
  ///
  /// Thường nằm trong claim 'sub' (subject)
  static String? getUserIdFromToken(String token) {
    try {
      final payload = decodeToken(token);
      if (payload == null) return null;

      // Thử các key phổ biến
      return payload['sub'] ??
          payload['userId'] ??
          payload['user_id'] ??
          payload['id'];
    } catch (e) {
      print('❌ Failed to extract userId from token: $e');
      return null;
    }
  }

  /// 📧 Lấy email từ token
  static String? getEmailFromToken(String token) {
    try {
      final payload = decodeToken(token);
      return payload?['email'];
    } catch (e) {
      print('❌ Failed to extract email from token: $e');
      return null;
    }
  }

  /// ⏱️ Lấy thời gian hết hạn của token (timestamp)
  static int? getExpirationTime(String token) {
    try {
      final payload = decodeToken(token);
      return payload?['exp'];
    } catch (e) {
      print('❌ Failed to extract expiration time: $e');
      return null;
    }
  }

  /// 📅 Lấy thời gian còn lại của token (Duration)
  static Duration? getTimeRemaining(String token) {
    try {
      final exp = getExpirationTime(token);
      if (exp == null) return null;

      final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();

      if (expirationDate.isBefore(now)) {
        return Duration.zero; // Đã hết hạn
      }

      return expirationDate.difference(now);
    } catch (e) {
      print('❌ Failed to calculate time remaining: $e');
      return null;
    }
  }

  /// 🔍 Debug: In toàn bộ payload của token
  static void printTokenPayload(String token) {
    try {
      final payload = decodeToken(token);
      print('🔍 JWT Payload:');
      payload?.forEach((key, value) {
        print('  $key: $value');
      });
    } catch (e) {
      print('❌ Failed to print token payload: $e');
    }
  }
}
