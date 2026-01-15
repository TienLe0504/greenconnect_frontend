import 'package:green_connect/BLoCPattern/core/api/api_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

/// 🛠️ Error Handler Utilities
/// Các hàm tiện ích để xử lý lỗi từ API response
class ErrorHandler {
  final LoggerService _logger;
  final String _tag;

  ErrorHandler({LoggerService? logger, String tag = 'API'})
    : _logger = logger ?? LoggerService(),
      _tag = tag;

  /// Normalize ApiResponse -> Map<String, dynamic>
  /// - Prefer `response.data`
  /// - Fallback to `response.raw`
  /// - If neither exists, build a small map from statusCode/message
  Map<String, dynamic>? extractResponseMap(ApiResponse response) {
    try {
      // Try .data first
      final data = response.data;
      if (data is Map<String, dynamic> && data.isNotEmpty) {
        return Map<String, dynamic>.from(data);
      }

      // Then try .raw (ApiResponse.raw)
      final raw = response.raw;
      if (raw is Map<String, dynamic> && raw.isNotEmpty) {
        return Map<String, dynamic>.from(raw);
      }

      // Last resort: if we have message/statusCode, return them
      if (response.message != null || response.statusCode != null) {
        final map = <String, dynamic>{};
        if (response.statusCode != null) {
          map['code'] = response.statusCode;
        }
        if (response.message != null) {
          map['message'] = response.message;
        }
        return map;
      }
    } catch (e) {
      _logger.debug('Error extracting response map: ${e.toString()}', _tag);
    }

    return null;
  }

  /// Tạo error response dựa trên error code từ server
  LoginResponse createErrorResponse({
    required int code,
    required String message,
  }) {
    return LoginResponse(
      code: code,
      message: message,
      data: LoginData(
        userId: '',
        accessToken: '',
        accessTokenExpiresIn: 0,
        refreshToken: '',
        refreshTokenExpiresIn: 0,
        tokenType: '',
        issuedAt: '',
        user: _getDummyUser(),
      ),
    );
  }

  /// Xử lý lỗi client (4xxx) dựa trên error code từ server
  void handleClientError(int code, String message) {
    switch (code) {
      // 4000 - BAD_REQUEST
      case 4000:
        _logger.error('[4000] Bad request: $message', null, null, _tag);
        break;

      // 4001 - UNAUTHORIZED
      case 4001:
        _logger.error('[4001] Unauthorized: $message', null, null, _tag);
        break;

      // 4003 - FORBIDDEN
      case 4003:
        _logger.error('[4003] Không có quyền: $message', null, null, _tag);
        break;

      // 4004 - NOT_FOUND
      case 4004:
        _logger.error('[4004] Resource not found: $message', null, null, _tag);
        break;

      // 4100 - VALIDATION_ERROR
      case 4100:
        _logger.error('[4100] Lỗi xác thực: $message', null, null, _tag);
        break;

      // 4101 - USERNAME_INVALID
      case 4101:
        _logger.error(
          '[4101] Tên người dùng không hợp lệ: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4102 - EMAIL_INVALID
      case 4102:
        _logger.error('[4102] Email không hợp lệ: $message', null, null, _tag);
        break;

      // 4201 - USER_ALREADY_EXISTS
      case 4201:
        _logger.error(
          '[4201] Tài khoản đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4202 - USER_NOT_FOUND
      case 4202:
        _logger.error(
          '[4202] Người dùng không tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4203 - INVALID_CREDENTIALS
      case 4203:
        _logger.error(
          '[4203] Email hoặc mật khẩu không chính xác: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4204 - SUPPLIER_NAME_ALREADY_EXISTS
      case 4204:
        _logger.error(
          '[4204] Tên nhà cung cấp đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4205 - SUPPLIER_EMAIL_ALREADY_EXISTS
      case 4205:
        _logger.error(
          '[4205] Email nhà cung cấp đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4206 - SUPPLIER_NOT_FOUND
      case 4206:
        _logger.error(
          '[4206] Nhà cung cấp không tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4207 - EMAIL_ALREADY_EXISTS
      case 4207:
        _logger.error(
          '[4207] Email đã được sử dụng: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4208 - EXPIRED_TOKEN
      case 4208:
        _logger.error(
          '[4208] Token kích hoạt đã hết hạn: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4209 - INVALID_STATUS
      case 4209:
        _logger.error(
          '[4209] Trạng thái người dùng không hợp lệ: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4210 - CATEGORY_ALREADY_EXISTS
      case 4210:
        _logger.error(
          '[4210] Tên danh mục đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4211 - CATEGORY_NOT_FOUND
      case 4211:
        _logger.error(
          '[4211] Danh mục không tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4320-4327 - Product errors
      case 4320:
        _logger.error(
          '[4320] Tên sản phẩm đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4321:
        _logger.error(
          '[4321] Slug sản phẩm đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4322:
        _logger.error(
          '[4322] SKU sản phẩm đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4323:
        _logger.error(
          '[4323] Sản phẩm không tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4324:
        _logger.error(
          '[4324] Chỉ được có 1 variant mặc định: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4325:
        _logger.error(
          '[4325] Biến thể sản phẩm không tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4326:
        _logger.error(
          '[4326] Sản phẩm không khả dụng: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4327:
        _logger.error(
          '[4327] Không đủ hàng trong kho: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4340-4341 - Cart errors
      case 4340:
        _logger.error(
          '[4340] Sản phẩm không có trong giỏ hàng: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4341:
        _logger.error(
          '[4341] Không có quyền truy cập: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4360-4369 - Voucher errors
      case 4360:
        _logger.error(
          '[4360] Mã voucher đã tồn tại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4361:
        _logger.error(
          '[4361] Không tìm thấy voucher: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4362:
        _logger.error(
          '[4362] Ngày bắt đầu phải trước ngày kết thúc: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4363:
        _logger.error(
          '[4363] Mã voucher không được để trống: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4364:
        _logger.error(
          '[4364] Voucher không khả dụng hoặc đã hết hạn: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4365:
        _logger.error('[4365] Voucher đã hết hạn: $message', null, null, _tag);
        break;
      case 4366:
        _logger.error(
          '[4366] Voucher không hoạt động: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4367:
        _logger.error(
          '[4367] Voucher đã hết lượt sử dụng: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4368:
        _logger.error(
          '[4368] Bạn đã sử dụng hết lượt voucher này: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4369:
        _logger.error(
          '[4369] Giá trị đơn hàng chưa đạt yêu cầu tối thiểu: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4380-4382 - Order errors
      case 4380:
        _logger.error(
          '[4380] Không tìm thấy đơn hàng: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4381:
        _logger.error(
          '[4381] Yêu cầu không hợp lệ: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4382:
        _logger.error(
          '[4382] Trạng thái đơn hàng không hợp lệ: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4400-4403 - Favorite errors
      case 4400:
        _logger.error(
          '[4400] Sản phẩm đã có trong danh sách yêu thích: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4401:
        _logger.error(
          '[4401] Sản phẩm không có trong danh sách yêu thích: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4402:
        _logger.error(
          '[4402] Đã đạt giới hạn 20 sản phẩm yêu thích: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4403:
        _logger.error(
          '[4403] Sản phẩm không hoạt động: $message',
          null,
          null,
          _tag,
        );
        break;

      // 4420-4427 - Token & Auth errors
      case 4420:
        _logger.error('[4420] Chưa xác thực: $message', null, null, _tag);
        break;
      case 4421:
        _logger.error('[4421] Token không hợp lệ: $message', null, null, _tag);
        break;
      case 4422:
        _logger.error('[4422] Token đã hết hạn: $message', null, null, _tag);
        break;
      case 4423:
        _logger.error(
          '[4423] Access token đã hết hạn - vui lòng refresh: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4424:
        _logger.error(
          '[4424] Refresh token đã hết hạn - vui lòng login lại: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4425:
        _logger.error(
          '[4425] Refresh token không hợp lệ: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4426:
        _logger.error(
          '[4426] Tài khoản bị ban - không thể đăng nhập: $message',
          null,
          null,
          _tag,
        );
        break;
      case 4427:
        _logger.error(
          '[4427] Tài khoản chưa được kích hoạt: $message',
          null,
          null,
          _tag,
        );
        break;

      default:
        _logger.error('[Client Error $code]: $message', null, null, _tag);
    }
  }

  /// Xử lý lỗi server (5xxx) dựa trên error code từ server
  void handleServerError(int code, String message) {
    switch (code) {
      // 5000 - INTERNAL_SERVER_ERROR
      case 5000:
        _logger.error('[5000] Lỗi máy chủ nội bộ: $message', null, null, _tag);
        break;

      // 5001 - DATABASE_ERROR
      case 5001:
        _logger.error(
          '[5001] Lỗi kết nối cơ sở dữ liệu: $message',
          null,
          null,
          _tag,
        );
        break;

      default:
        _logger.error('[Server Error $code]: $message', null, null, _tag);
    }
  }

  /// Dummy user cho lỗi
  UserModel _getDummyUser() {
    return UserModel(
      id: '',
      email: '',
      fullName: 'Unknown',
      provider: 'LOCAL',
      roles: [],
      primaryRole: 'USER',
      status: 'INACTIVE',
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
  }
}
