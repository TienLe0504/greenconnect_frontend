// lib/features/18_payment/services/shipping_fee_service.dart
import 'package:flutter/foundation.dart';
import '../../../BLoCPattern/core/api/api_client.dart';
import '../../../BLoCPattern/core/api/api_endpoints.dart';

/// Service để tính phí ship qua backend proxy
class ShippingFeeService {
  // ✅ Sử dụng ApiClient (có cấu hình baseUrl từ api_config.dart)
  final ApiClient _apiClient;

  ShippingFeeService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  /// Tính phí ship dựa trên địa chỉ người nhận (qua backend proxy)
  /// Trả về: {fee: double, distance: double, message: String}
  /// Miễn phí nếu khoảng cách < 3km
  Future<Map<String, dynamic>> calculateShippingFee({
    required String province,
    required String district,
    required String ward,
    String pickProvince = 'Thành phố Hồ Chí Minh',
    String pickDistrict = 'Quận 7',
    String pickWard = 'Phường Tân Quy',
    int weight = 2000, // gram (mặc định 2kg)
    String deliverOption = 'xteam',
    String transport = 'road',
  }) async {
    try {
      debugPrint('🚚 [ShippingFee] ===== REQUEST =====');
      debugPrint('   Endpoint: ${ApiEndpoints.calculateShippingFee}');
      debugPrint('   Pick: $pickProvince > $pickDistrict > $pickWard');
      debugPrint('   Dest: $province > $district > $ward');
      debugPrint('   Weight: ${weight}g');

      // 1. Tạo request body (theo format backend GHTK yêu cầu)
      final requestData = {
        'pick_province': pickProvince,
        'pick_district': pickDistrict,
        'pick_ward': pickWard,
        'province': province,
        'district': district,
        'ward': ward,
        'weight': weight,
        'deliver_option': deliverOption,
        'transport': transport,
      };

      // 2. Gọi backend API qua ApiClient
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.calculateShippingFee,
        data: requestData,
      );

      debugPrint('🚚 [ShippingFee] ===== RESPONSE =====');
      debugPrint('   Success: ${response.success}');
      debugPrint('   Data: ${response.data}');

      // 3. Parse response từ backend
      if (response.success && response.data != null) {
        final rawData = response.data!;

        // Backend trả về: {code: 1000, message: "...", data: {success: true, fee: {...}}}
        // ApiClient đã unwrap nên response.data = toàn bộ response từ server

        // Kiểm tra code = 1000 (success)
        final code = rawData['code'] as int?;
        if (code != 1000) {
          debugPrint('❌ [ShippingFee] Backend returned code=$code');
          return {
            'fee': 0.0,
            'distance': 0.0,
            'message': rawData['message'] ?? 'Không thể tính phí ship',
            'success': false,
          };
        }

        // Lấy data object bên trong
        final data = rawData['data'] as Map<String, dynamic>?;
        if (data == null) {
          debugPrint('❌ [ShippingFee] No data object in response');
          return {
            'fee': 0.0,
            'distance': 0.0,
            'message': 'Dữ liệu không hợp lệ',
            'success': false,
          };
        }

        final success = data['success'] as bool? ?? false;
        if (!success) {
          debugPrint('❌ [ShippingFee] data.success=false');
          return {
            'fee': 0.0,
            'distance': 0.0,
            'message': data['message'] ?? 'Không thể tính phí ship',
            'success': false,
          };
        }

        final feeData = data['fee'] as Map<String, dynamic>?;
        if (feeData == null) {
          debugPrint('❌ [ShippingFee] No fee data in response');
          return {
            'fee': 0.0,
            'distance': 0.0,
            'message': 'Dữ liệu phí ship không hợp lệ',
            'success': false,
          };
        }

        final shipFeeOnly =
            (feeData['ship_fee_only'] as num?)?.toDouble() ??
            (feeData['shipFeeOnly'] as num?)?.toDouble() ??
            0.0;
        final distance = (feeData['distance'] as num?)?.toDouble() ?? 0.0;
        final options = feeData['options'] as Map<String, dynamic>?;
        final displayText =
            options?['shipMoneyText'] as String? ??
            options?['ship_money_text'] as String?;

        // ✅ Miễn phí nếu khoảng cách < 3km
        if (distance < 3.0) {
          // ✅ Lấy area và transport cho trường hợp miễn phí
          final area = feeData['area'] as String?;
          final transportType = feeData['transport'] as String?;

          debugPrint(
            '✅ [ShippingFee] FREE (distance: ${distance.toStringAsFixed(2)}km < 3km)',
          );
          return {
            'fee': 0.0,
            'distance': distance,
            'area': area ?? 'area1', // Mặc định area1 cho nội thành
            'transport':
                transportType ?? 'xfast', // Mặc định xfast cho giao nhanh
            'message': 'Miễn phí giao hàng trong 3km',
            'success': true,
          };
        }

        // ✅ Lấy thêm area và transport để tính ngày giao dự kiến
        final area = feeData['area'] as String?;
        final transportType = feeData['transport'] as String?;

        debugPrint(
          '✅ [ShippingFee] Fee: ${shipFeeOnly.toStringAsFixed(0)}₫ (distance: ${distance.toStringAsFixed(2)}km, area: $area, transport: $transportType)',
        );
        return {
          'fee': shipFeeOnly,
          'distance': distance,
          'area': area,
          'transport': transportType,
          'message': displayText != null
              ? 'Phí ship: $displayText'
              : 'Phí ship: ${_formatCurrency(shipFeeOnly)}',
          'success': true,
        };
      } else {
        debugPrint('❌ [ShippingFee] API error: ${response.message}');
        return {
          'fee': 0.0,
          'distance': 0.0,
          'message': response.message ?? 'Không thể tính phí ship',
          'success': false,
        };
      }
    } catch (e) {
      debugPrint('❌ [ShippingFee] Exception: $e');
      debugPrint('⚠️  [ShippingFee] Backend unreachable - using fallback');

      // ✅ Fallback: Ước tính phí ship dựa trên tên tỉnh
      return _estimateShippingFee(province, district);
    }
  }

  /// Fallback: Ước tính phí ship khi không gọi được API
  Map<String, dynamic> _estimateShippingFee(String province, String district) {
    // Danh sách tỉnh gần (miễn phí hoặc phí thấp)
    const nearbyProvinces = [
      'Thành phố Hồ Chí Minh',
      'TP Hồ Chí Minh',
      'TP.HCM',
      'Hồ Chí Minh',
    ];

    // Kiểm tra có phải TP.HCM không
    if (nearbyProvinces.any((p) => province.contains(p))) {
      // Trong TP.HCM: Miễn phí
      debugPrint('💡 [ShippingFee] Estimated: FREE (within HCM)');
      return {
        'fee': 0.0,
        'distance': 2.0,
        'area': 'area1',
        'transport': 'xfast',
        'message': 'Miễn phí giao hàng trong TP.HCM',
        'success': true,
      };
    }

    // Tỉnh xa: Phí cố định 50,000₫
    debugPrint('💡 [ShippingFee] Estimated: 50,000₫ (outside HCM)');
    return {
      'fee': 50000.0,
      'distance': 50.0,
      'area': 'area3',
      'transport': 'road',
      'message': 'Phí ship ước tính (ngoài TP.HCM)',
      'success': true,
    };
  }

  String _formatCurrency(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}.000₫';
    }
    return '${value.toStringAsFixed(0)}₫';
  }
}
