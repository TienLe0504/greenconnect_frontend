// lib/features/13_account/Profile/services/address_data_service.dart
import 'dart:convert';
import 'package:flutter/services.dart';

class AddressDataService {
  // Cache để tránh load lại nhiều lần
  static Map<String, dynamic>? _provinces63Cache;
  static List<dynamic>? _districts63Cache;
  static List<dynamic>? _wards63Cache;

  static Map<String, dynamic>? _provinces34Cache;
  static Map<String, dynamic>? _wards34Cache;

  /// Load danh sách tỉnh (63 tỉnh - trước sáp nhập)
  static Future<List<Map<String, dynamic>>> getProvinces63() async {
    if (_provinces63Cache != null) {
      return List<Map<String, dynamic>>.from(_provinces63Cache!['data']);
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'lib/ListAddress/63/provinces.json',
      );
      final List<dynamic> data = json.decode(jsonString);

      _provinces63Cache = {'data': data};
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('Error loading provinces 63: $e');
      return [];
    }
  }

  /// Load danh sách quận/huyện theo tỉnh (63 tỉnh)
  static Future<List<Map<String, dynamic>>> getDistricts63(
    String provinceCode,
  ) async {
    try {
      if (_districts63Cache == null) {
        final String jsonString = await rootBundle.loadString(
          'lib/ListAddress/63/districts.json',
        );
        _districts63Cache = json.decode(jsonString);
      }

      // Compare as String (JSON may contain int or String)
      return List<Map<String, dynamic>>.from(
        _districts63Cache!.where(
          (d) => d['province_code'].toString() == provinceCode,
        ),
      );
    } catch (e) {
      print('Error loading districts 63: $e');
      return [];
    }
  }

  /// Load danh sách phường/xã theo quận (63 tỉnh)
  static Future<List<Map<String, dynamic>>> getWards63(
    String districtCode,
  ) async {
    try {
      if (_wards63Cache == null) {
        final String jsonString = await rootBundle.loadString(
          'lib/ListAddress/63/wards.json',
        );
        _wards63Cache = json.decode(jsonString);
      }

      // Compare as String (JSON may contain int or String)
      return List<Map<String, dynamic>>.from(
        _wards63Cache!.where(
          (w) => w['district_code'].toString() == districtCode,
        ),
      );
    } catch (e) {
      print('Error loading wards 63: $e');
      return [];
    }
  }

  /// Load danh sách tỉnh (34 tỉnh - sau sáp nhập)
  static Future<List<Map<String, dynamic>>> getProvinces34() async {
    if (_provinces34Cache != null) {
      return List<Map<String, dynamic>>.from(_provinces34Cache!['data']);
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'lib/ListAddress/34_ad/provinces.json',
      );
      final List<dynamic> data = json.decode(jsonString);

      _provinces34Cache = {'data': data};
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('Error loading provinces 34: $e');
      return [];
    }
  }

  /// Load danh sách phường/xã theo tỉnh (34 tỉnh - sau sáp nhập)
  /// Sau sáp nhập không có cấp quận/huyện, chỉ có tỉnh -> phường/xã
  static Future<List<Map<String, dynamic>>> getWards34(
    String provinceCode,
  ) async {
    try {
      if (_wards34Cache == null) {
        final String jsonString = await rootBundle.loadString(
          'lib/ListAddress/34_ad/by_province.json',
        );
        _wards34Cache = json.decode(jsonString);
      }

      // provinceCode already a String, no need to convert
      if (_wards34Cache!.containsKey(provinceCode)) {
        return List<Map<String, dynamic>>.from(_wards34Cache![provinceCode]);
      }

      return [];
    } catch (e) {
      print('Error loading wards 34: $e');
      return [];
    }
  }

  /// Find province code từ province name (63 tỉnh) - ✅ Return String
  static Future<String?> getProvinceCode63(String provinceName) async {
    try {
      final provinces = await getProvinces63();
      final province = provinces.firstWhere(
        (p) =>
            (p['name'] as String?)?.trim().toLowerCase() ==
            provinceName.trim().toLowerCase(),
        orElse: () => {},
      );
      return province.isEmpty ? null : province['code']?.toString();
    } catch (e) {
      print('Error finding province code 63: $e');
      return null;
    }
  }

  /// Find district code từ district name (63 tỉnh) - ✅ Return String
  static Future<String?> getDistrictCode63(String districtName) async {
    try {
      if (_districts63Cache == null) {
        final String jsonString = await rootBundle.loadString(
          'lib/ListAddress/63/districts.json',
        );
        _districts63Cache = json.decode(jsonString);
      }

      final district = _districts63Cache!.firstWhere(
        (d) =>
            (d['name'] as String?)?.trim().toLowerCase() ==
            districtName.trim().toLowerCase(),
        orElse: () => {},
      );
      return district.isEmpty ? null : district['code']?.toString();
    } catch (e) {
      print('Error finding district code 63: $e');
      return null;
    }
  }

  /// Find ward code từ ward name (63 tỉnh) - ✅ Return String
  static Future<String?> getWardCode63(String wardName) async {
    try {
      if (_wards63Cache == null) {
        final String jsonString = await rootBundle.loadString(
          'lib/ListAddress/63/wards.json',
        );
        _wards63Cache = json.decode(jsonString);
      }

      final ward = _wards63Cache!.firstWhere(
        (w) =>
            (w['name'] as String?)?.trim().toLowerCase() ==
            wardName.trim().toLowerCase(),
        orElse: () => {},
      );
      return ward.isEmpty ? null : ward['code']?.toString();
    } catch (e) {
      print('Error finding ward code 63: $e');
      return null;
    }
  }

  /// Find province code từ province name (34 tỉnh) - ✅ Return String
  static Future<String?> getProvinceCode34(String provinceName) async {
    try {
      final provinces = await getProvinces34();
      final province = provinces.firstWhere(
        (p) =>
            (p['name'] as String?)?.trim().toLowerCase() ==
            provinceName.trim().toLowerCase(),
        orElse: () => {},
      );
      return province.isEmpty ? null : province['code']?.toString();
    } catch (e) {
      print('Error finding province code 34: $e');
      return null;
    }
  }

  /// Find ward code từ ward name (34 tỉnh) - ✅ Return String
  static Future<String?> getWardCode34(String wardName) async {
    try {
      if (_wards34Cache == null) {
        final String jsonString = await rootBundle.loadString(
          'lib/ListAddress/34_ad/by_province.json',
        );
        _wards34Cache = json.decode(jsonString);
      }

      // Tìm trong tất cả wards
      for (final provinceWards in _wards34Cache!.values) {
        if (provinceWards is List) {
          final ward = provinceWards.firstWhere(
            (w) =>
                (w['name'] as String?)?.trim().toLowerCase() ==
                wardName.trim().toLowerCase(),
            orElse: () => {},
          );
          if (ward.isNotEmpty) {
            return ward['code']?.toString();
          }
        }
      }
      return null;
    } catch (e) {
      print('Error finding ward code 34: $e');
      return null;
    }
  }

  /// Clear cache (dùng khi cần refresh data)
  static void clearCache() {
    _provinces63Cache = null;
    _districts63Cache = null;
    _wards63Cache = null;
    _provinces34Cache = null;
    _wards34Cache = null;
  }
}
