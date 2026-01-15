// lib/features/13_account/Profile/widgets/address_form_helpers.dart
import '../services/address_data_service.dart';
import '../services/address_converter.dart';
import 'address_form_state.dart';

/// Helper functions cho form địa chỉ
class AddressFormHelpers {
  /// Load provinces based on address type
  static Future<List<Map<String, dynamic>>> loadProvinces(
    bool isPreMerge,
  ) async {
    return isPreMerge
        ? await AddressDataService.getProvinces63()
        : await AddressDataService.getProvinces34();
  }

  /// Load districts for 63-province system
  static Future<List<Map<String, dynamic>>> loadDistricts63(
    String provinceCode,
  ) async {
    return await AddressDataService.getDistricts63(provinceCode);
  }

  /// Load wards for 63-province system
  static Future<List<Map<String, dynamic>>> loadWards63(
    String districtCode,
  ) async {
    return await AddressDataService.getWards63(districtCode);
  }

  /// Load wards for 34-province system
  static Future<List<Map<String, dynamic>>> loadWards34(
    String provinceCode,
  ) async {
    return await AddressDataService.getWards34(provinceCode);
  }

  /// Initialize mapping when opening edit form
  static Future<void> initializeMapping(AddressFormState state) async {
    if (state.isPreMerge) {
      // Địa chỉ 63 tỉnh → tìm mapping sang 34 tỉnh
      if (state.selectedProvinceCode != null &&
          state.selectedDistrictCode != null &&
          state.selectedWardCode != null &&
          state.selectedProvince != null &&
          state.selectedDistrict != null &&
          state.selectedWard != null) {
        final converted = await AddressConverter.convertFrom63To34(
          provinceCode63: state.selectedProvinceCode!,
          districtCode63: state.selectedDistrictCode!,
          wardCode63: state.selectedWardCode!,
          provinceName63: state.selectedProvince!,
          districtName63: state.selectedDistrict!,
          wardName63: state.selectedWard!,
        );

        if (converted != null) {
          // Lưu địa chỉ 34 tỉnh
          state.province34 = converted.provinceName63;
          state.provinceCode34 = converted.provinceCode63;
          state.ward34 = converted.wardName63;
          state.wardCode34 = converted.wardCode63;

          // Lưu lại địa chỉ 63 tỉnh
          state.saveTo63Variables();
        }
      }
    } else {
      // Địa chỉ 34 tỉnh → tìm TẤT CẢ options sang 63 tỉnh
      if (state.selectedProvinceCode != null &&
          state.selectedWardCode != null &&
          state.selectedProvince != null &&
          state.selectedWard != null) {
        final results = await AddressConverter.convertFrom34To63(
          provinceCode34: state.selectedProvinceCode!,
          wardCode34: state.selectedWardCode!,
          wardName34: state.selectedWard!,
          provinceName34: state.selectedProvince!,
        );

        if (results.isNotEmpty) {
          // Lưu lại địa chỉ 34 tỉnh
          state.saveTo34Variables();

          // Lưu TẤT CẢ convert options
          state.convertOptions = results;

          // Nếu chỉ có 1 option → tự động dùng luôn
          if (results.length == 1) {
            final option = results[0];
            state.selectedConvertOption = option;

            state.province63 = option.provinceName63;
            state.provinceCode63 = option.provinceCode63;
            state.district63 = option.districtName63;
            state.districtCode63 = option.districtCode63;
            state.ward63 = option.wardName63;
            state.wardCode63 = option.wardCode63;
          } else if (results.length > 1) {
            // Có nhiều options - TRY tìm option khớp với lựa chọn cũ
            if (state.district63 != null && state.districtCode63 != null) {
              // Đã lưu district 63 cũ → Tìm option khớp
              try {
                final matchedOption = results.firstWhere(
                  (opt) =>
                      opt.districtCode63 == state.districtCode63 &&
                      opt.wardCode63 ==
                          state.wardCode63, // ✅ So sánh cả wardCode
                );
                state.selectedConvertOption = matchedOption;

                // Auto-save lựa chọn cũ
                state.province63 = matchedOption.provinceName63;
                state.provinceCode63 = matchedOption.provinceCode63;
                state.district63 = matchedOption.districtName63;
                state.districtCode63 = matchedOption.districtCode63;
                state.ward63 = matchedOption.wardName63;
                state.wardCode63 = matchedOption.wardCode63;
              } catch (e) {
                // ❌ Không tìm được khớp → Để user chọn (không tự động chọn results[0])
                print(
                  '⚠️ [AddressFormHelpers] initializeMapping: Không tìm được option khớp với district63: ${state.district63}',
                );
              }
            }
            // Nếu không có district63 lưu trước → Để user chọn từ list
          }
        }
      }
    }
  }

  /// Find conversion options from 34-province to 63-province
  static Future<List<AddressConverterData>> findConvertOptions(
    AddressFormState state,
  ) async {
    if (state.selectedProvinceCode != null &&
        state.selectedWardCode != null &&
        state.selectedProvince != null &&
        state.selectedWard != null) {
      return await AddressConverter.convertFrom34To63(
        provinceCode34: state.selectedProvinceCode!,
        wardCode34: state.selectedWardCode!,
        wardName34: state.selectedWard!,
        provinceName34: state.selectedProvince!,
      );
    }
    return [];
  }

  /// Convert from 63-province to 34-province
  static Future<AddressConverterData?> convertFrom63To34(
    AddressFormState state,
  ) async {
    if (state.selectedProvinceCode != null &&
        state.selectedDistrictCode != null &&
        state.selectedWardCode != null &&
        state.selectedProvince != null &&
        state.selectedDistrict != null &&
        state.selectedWard != null) {
      return await AddressConverter.convertFrom63To34(
        provinceCode63: state.selectedProvinceCode!,
        districtCode63: state.selectedDistrictCode!,
        wardCode63: state.selectedWardCode!,
        provinceName63: state.selectedProvince!,
        districtName63: state.selectedDistrict!,
        wardName63: state.selectedWard!,
      );
    }
    return null;
  }

  /// ✅ Auto-convert và lưu 34/63 fields cho backend
  ///
  /// Logic:
  /// - Nếu đang chọn 63 tỉnh: convert sang 34 tỉnh → lưu province34, ward34
  /// - Nếu đang chọn 34 tỉnh: convert sang 63 tỉnh → lưu province63, district63, ward63 (user chọn option)
  static Future<void> autoConvertAndSaveForBackend(
    AddressFormState state,
  ) async {
    if (state.isPreMerge) {
      // 📌 63 tỉnh → Convert sang 34 tỉnh để lưu province34, ward34
      final converted = await convertFrom63To34(state);
      if (converted != null) {
        // Lưu province34, ward34 (AddressConverterData có sẵn các fields này)
        state.province34 = converted.provinceName63; // Tên tỉnh 34
        state.provinceCode34 = converted.provinceCode63;
        state.ward34 = converted.wardName63;
        state.wardCode34 = converted.wardCode63;
      }
    } else {
      // 📌 34 tỉnh → Convert sang 63 tỉnh → User PHẢI chọn 1 option
      final results = await findConvertOptions(state);

      if (results.isNotEmpty) {
        state.convertOptions = results;

        // Nếu có lựa chọn cũ (district63), tự động khớp
        if (state.district63 != null && state.districtCode63 != null) {
          try {
            final matchedOption = results.firstWhere(
              (opt) =>
                  opt.districtCode63 == state.districtCode63 &&
                  opt.wardCode63 == state.wardCode63, // ✅ So sánh cả wardCode
            );
            state.selectedConvertOption = matchedOption;

            // Lưu địa chỉ 63 tỉnh
            state.province63 = matchedOption.provinceName63;
            state.provinceCode63 = matchedOption.provinceCode63;
            state.district63 = matchedOption.districtName63;
            state.districtCode63 = matchedOption.districtCode63;
            state.ward63 = matchedOption.wardName63;
            state.wardCode63 = matchedOption.wardCode63;
          } catch (e) {
            // ❌ Không tìm được khớp → Để user chọn (không tự động chọn results[0])
            print(
              '⚠️ [AddressFormHelpers] autoConvert: Không tìm được option khớp với district63: ${state.district63}',
            );
          }
        } else if (results.length == 1) {
          // Chỉ có 1 option → Tự động dùng
          final option = results[0];
          state.selectedConvertOption = option;

          state.province63 = option.provinceName63;
          state.provinceCode63 = option.provinceCode63;
          state.district63 = option.districtName63;
          state.districtCode63 = option.districtCode63;
          state.ward63 = option.wardName63;
          state.wardCode63 = option.wardCode63;
        }
        // Nếu có nhiều options và chưa có lựa chọn → UI sẽ hiện dialog cho user chọn
      }
    }
  }
}
