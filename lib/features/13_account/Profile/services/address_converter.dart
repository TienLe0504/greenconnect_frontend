// lib/features/13_account/Profile/services/address_converter.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'address_data_service.dart';

class AddressConverterData {
  final String provinceCode63; // ✅ Backend lưu String, không phải int
  final String provinceName63;
  final String? districtCode63; // ✅ Backend lưu String, không phải int
  final String districtName63;
  final String wardCode63; // ✅ Backend lưu String, không phải int
  final String wardName63;

  AddressConverterData({
    required this.provinceCode63,
    required this.provinceName63,
    this.districtCode63,
    required this.districtName63,
    required this.wardCode63,
    required this.wardName63,
  });
}

class AddressConverter {
  // Cache detailed conversion data
  static List<dynamic>? _convertDataCache;

  /// Load detailed conversion data (ward-level mapping)
  static Future<List<dynamic>> _getConvertData() async {
    if (_convertDataCache != null) {
      return _convertDataCache!;
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'lib/ListAddress/json_output/convert_legacy_2025_with_location_and_default_ward.json',
      );
      _convertDataCache = json.decode(jsonString);
      return _convertDataCache!;
    } catch (e) {
      print('Error loading convert data: $e');
      return [];
    }
  }

  /// Convert từ 34 tỉnh (province + ward) sang 63 tỉnh (province + district + ward)
  /// Trả về DANH SÁCH các lựa chọn (nhiều phường 63 có thể gộp thành 1 phường 34)
  static Future<List<AddressConverterData>> convertFrom34To63({
    required String provinceCode34,
    required String wardCode34,
    required String wardName34,
    required String provinceName34,
  }) async {
    try {
      final convertData = await _getConvertData();
      List<AddressConverterData> results = [];

      // Tìm TẤT CẢ records matching: newProvince = tỉnh 34, newWard = phường 34
      for (var record in convertData) {
        if (record['newProvince'] == provinceName34 &&
            record['newWard'] == wardName34) {
          // Found matching record - Parse codes as String
          final String provinceCode63 = record['provinceCode'].toString();
          final String provinceName63 = record['province'];
          final String districtCode63 = record['districtCode'].toString();
          final String districtName63 = record['district'];
          final dynamic wardCodeRaw = record['wardCode'];
          // Convert to String (handle both int and double from JSON)
          final String wardCode63 = wardCodeRaw is double
              ? wardCodeRaw.toInt().toString()
              : wardCodeRaw.toString();
          final String wardName63 = record['ward'];

          results.add(
            AddressConverterData(
              provinceCode63: provinceCode63,
              provinceName63: provinceName63,
              districtCode63: districtCode63,
              districtName63: districtName63,
              wardCode63: wardCode63,
              wardName63: wardName63,
            ),
          );
        }
      }

      if (results.isNotEmpty) {
        print(
          'Convert 34→63: $provinceName34 > $wardName34 → Found ${results.length} options',
        );
        for (var result in results) {
          print(
            '  ↳ ${result.provinceName63} > ${result.districtName63} > ${result.wardName63}',
          );
        }
      } else {
        print('Convert 34→63 failed: Not found $provinceName34 > $wardName34');
      }

      return results;
    } catch (e) {
      print('Error converting address 34→63: $e');
      return [];
    }
  }

  /// Convert từ 63 tỉnh (province + district + ward) sang 34 tỉnh (province + ward)
  /// Tìm mapping chi tiết theo tên tỉnh + quận + phường
  static Future<AddressConverterData?> convertFrom63To34({
    required String provinceCode63,
    required String districtCode63,
    required String wardCode63,
    required String provinceName63,
    required String districtName63,
    required String wardName63,
  }) async {
    try {
      final convertData = await _getConvertData();

      // Tìm record matching: province/district/ward = 63
      for (var record in convertData) {
        if (record['province'] == provinceName63 &&
            record['district'] == districtName63 &&
            record['ward'] == wardName63) {
          // Found matching record
          final String provinceName34 = record['newProvince'];
          final String wardName34 = record['newWard'];

          // Lấy code 34 từ dữ liệu provinces/wards 34
          final provinces34 = await AddressDataService.getProvinces34();
          final province34 = provinces34.firstWhere(
            (p) => p['name'] == provinceName34,
            orElse: () => {'name': provinceName34, 'code': 0},
          );
          final String provinceCode34 = province34['code'].toString();

          // Lấy ward code 34
          final wards34 = await AddressDataService.getWards34(provinceCode34);
          final ward34 = wards34.firstWhere(
            (w) => w['name'] == wardName34,
            orElse: () => {'name': wardName34, 'code': 0},
          );
          final dynamic wardCodeRaw = ward34['code'];
          // Convert to String (handle both int and double from JSON)
          final String wardCode34 = wardCodeRaw is double
              ? wardCodeRaw.toInt().toString()
              : wardCodeRaw.toString();

          print(
            'Convert 63→34: $provinceName63 > $districtName63 > $wardName63 → $provinceName34 > $wardName34',
          );

          return AddressConverterData(
            provinceCode63: provinceCode34,
            provinceName63: provinceName34,
            districtCode63: null, // 34 tỉnh không có quận
            districtName63: '',
            wardCode63: wardCode34,
            wardName63: wardName34,
          );
        }
      }

      print(
        'Convert 63→34 failed: Not found $provinceName63 > $districtName63 > $wardName63',
      );
      return null;
    } catch (e) {
      print('Error converting address 63→34: $e');
      return null;
    }
  }

  /// Clear cache
  static void clearCache() {
    _convertDataCache = null;
  }
}
