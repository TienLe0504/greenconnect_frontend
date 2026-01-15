// lib/features/13_account/Profile/widgets/address_form_state.dart
import '../models/address_model.dart';
import '../services/address_converter.dart';

/// Class quản lý state cho form địa chỉ
class AddressFormState {
  // Controllers
  String fullName = '';
  String phone = '';
  String detailAddress = '';
  String instructions = '';

  // Validation
  String? errorMessage;
  bool isSaving = false;

  // Address type
  bool isPreMerge = false; // false = Sau sáp nhập (34 tỉnh)

  // Địa chỉ hiện tại đang hiển thị
  String? selectedProvince;
  String? selectedProvinceCode; // ✅ Backend lưu String, không phải int
  String? selectedDistrict;
  String? selectedDistrictCode; // ✅ Backend lưu String, không phải int
  String? selectedWard;
  String? selectedWardCode; // ✅ Backend lưu String, không phải int

  // Lưu địa chỉ 34 tỉnh (sau sáp nhập)
  String? province34;
  String? provinceCode34; // ✅ Backend lưu String, không phải int
  String? ward34;
  String? wardCode34; // ✅ Backend lưu String, không phải int

  // Lưu địa chỉ 63 tỉnh (trước sáp nhập)
  String? province63;
  String? provinceCode63; // ✅ Backend lưu String, không phải int
  String? district63;
  String? districtCode63; // ✅ Backend lưu String, không phải int
  String? ward63;
  String? wardCode63; // ✅ Backend lưu String, không phải int

  // Data lists
  List<Map<String, dynamic>> provinces = [];
  List<Map<String, dynamic>> districts = [];
  List<Map<String, dynamic>> wards = [];
  bool isLoadingProvinces = false;
  bool isLoadingDistricts = false;
  bool isLoadingWards = false;

  // Danh sách các lựa chọn convert từ 34 → 63
  List<AddressConverterData> convertOptions = [];
  AddressConverterData? selectedConvertOption;

  // Initialize from existing address
  void initializeFromAddress(Address? address) {
    if (address == null) return;

    fullName = address.fullName;
    phone = address.phoneNumber;
    detailAddress = address.detailAddress;
    instructions = address.instructions ?? '';
    isPreMerge = address.isPreMerge;
    selectedProvince = address.province;
    selectedProvinceCode = address.provinceCode;
    selectedDistrict = address.district;
    selectedDistrictCode = address.districtCode;
    selectedWard = address.ward;
    selectedWardCode = address.wardCode;

    // ✅ Load đầy đủ địa chỉ 63 tỉnh đã lưu (để match option khi edit)
    if (address.province63 != null) {
      province63 = address.province63;
      provinceCode63 = address.provinceCode63;
    }
    if (address.district63 != null) {
      district63 = address.district63;
      districtCode63 = address.districtCode63;
    }
    if (address.ward63 != null) {
      ward63 = address.ward63;
      wardCode63 = address.wardCode63;
    }

    // ✅ Load địa chỉ 34 tỉnh đã lưu (cityNew là tên tỉnh 34)
    // Nếu là 63 tỉnh và có cityNew → đó là province34
    if (address.isPreMerge && address.cityNew != null) {
      province34 = address.cityNew;
      // Note: Backend không lưu riêng provinceCode34/ward34 khi addressType=CU63
      // Sẽ được auto-convert lại trong _initializeMapping()
    }
  }

  // Clear province selection
  void clearProvinceSelection() {
    selectedProvince = null;
    selectedProvinceCode = null;
    selectedDistrict = null;
    selectedDistrictCode = null;
    selectedWard = null;
    selectedWardCode = null;
    districts = [];
    wards = [];
  }

  // Clear district selection
  void clearDistrictSelection() {
    selectedDistrict = null;
    selectedDistrictCode = null;
    selectedWard = null;
    selectedWardCode = null;
    wards = [];
  }

  // Clear ward selection
  void clearWardSelection() {
    selectedWard = null;
    selectedWardCode = null;
  }

  // Clear convert options
  void clearConvertOptions() {
    convertOptions = [];
    selectedConvertOption = null;
  }

  // Clear 34-province mapping
  void clear34Mapping() {
    province34 = null;
    provinceCode34 = null;
    ward34 = null;
    wardCode34 = null;
  }

  // Clear 63-province mapping
  void clear63Mapping() {
    province63 = null;
    provinceCode63 = null;
    district63 = null;
    districtCode63 = null;
    ward63 = null;
    wardCode63 = null;
  }

  // Save current selection to 34-province variables
  void saveTo34Variables() {
    province34 = selectedProvince;
    provinceCode34 = selectedProvinceCode;
    ward34 = selectedWard;
    wardCode34 = selectedWardCode;
  }

  // Save current selection to 63-province variables
  void saveTo63Variables() {
    province63 = selectedProvince;
    provinceCode63 = selectedProvinceCode;
    district63 = selectedDistrict;
    districtCode63 = selectedDistrictCode;
    ward63 = selectedWard;
    wardCode63 = selectedWardCode;
  }

  // Restore from 34-province variables
  void restoreFrom34Variables() {
    selectedProvince = province34;
    selectedProvinceCode = provinceCode34;
    selectedDistrict = null;
    selectedDistrictCode = null;
    selectedWard = ward34;
    selectedWardCode = wardCode34;
  }

  // Restore from 63-province variables
  void restoreFrom63Variables() {
    selectedProvince = province63;
    selectedProvinceCode = provinceCode63;
    selectedDistrict = district63;
    selectedDistrictCode = districtCode63;
    selectedWard = ward63;
    selectedWardCode = wardCode63;
  }

  // Check if has 34-province address
  bool has34Address() {
    return province34 != null && ward34 != null;
  }

  // Check if has 63-province address
  bool has63Address() {
    return province63 != null && district63 != null && ward63 != null;
  }

  // Validate form
  String? validateForm() {
    if (fullName.trim().isEmpty) {
      return 'Vui lòng nhập họ và tên';
    }

    if (phone.trim().isEmpty) {
      return 'Vui lòng nhập số điện thoại';
    }

    if (!RegExp(r'^\d{10,11}$').hasMatch(phone.trim())) {
      return 'Số điện thoại không hợp lệ';
    }

    if (selectedProvince == null) {
      return 'Vui lòng chọn Tỉnh/Thành phố';
    }

    if (!isPreMerge) {
      // 34 tỉnh: chỉ cần Tỉnh và Phường/Xã
      if (selectedWard == null) {
        return 'Vui lòng chọn Phường/Xã';
      }
    } else {
      // 63 tỉnh: cần đủ 3 cấp
      if (selectedDistrict == null) {
        return 'Vui lòng chọn Quận/Huyện';
      }
      if (selectedWard == null) {
        return 'Vui lòng chọn Phường/Xã';
      }
    }

    if (detailAddress.trim().isEmpty) {
      return 'Vui lòng nhập địa chỉ chi tiết';
    }

    return null;
  }

  // Create Address object (local UI model)
  Address toAddress({String? id, bool isDefault = false}) {
    return Address(
      id: id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName.trim(),
      phoneNumber: phone.trim(),
      province: selectedProvince!,
      provinceCode: selectedProvinceCode,
      district: selectedDistrict ?? '',
      districtCode: selectedDistrictCode,
      ward: selectedWard!,
      wardCode: selectedWardCode,
      detailAddress: detailAddress.trim(),
      instructions: instructions.trim().isEmpty ? null : instructions.trim(),
      isDefault: isDefault,
      isPreMerge: isPreMerge,
      // Lưu district 63 nếu là 34 tỉnh (để nhớ lựa chọn cũ)
      district63: !isPreMerge ? district63 : null,
      districtCode63: !isPreMerge ? districtCode63 : null,
    );
  }

  /// Convert sang AddressRequest để gửi lên backend
  ///
  /// Backend structure:
  /// - 63 tỉnh (6 fields): provinceCode63, provinceName63, districtCode63, districtName63, wardCode63, wardName63
  /// - 34 tỉnh (4 fields): provinceCode34, provinceName34, wardCode34, wardName34
  /// - addressType: "CU63" (63 tỉnh) hoặc "MOI34" (34 tỉnh)
  /// - city: Tên tỉnh/thành phố (required by backend)
  Map<String, dynamic> toAddressRequest({String? userId}) {
    final Map<String, dynamic> request = {
      'recipientName': fullName.trim(),
      'recipientPhone': phone.trim(),
      'streetAddress': detailAddress.trim(),
      'addressType': isPreMerge ? 'CU63' : 'MOI34',
      'isDefault': false, // Will be set by caller if needed
    };

    // Optional userId
    if (userId != null) request['userId'] = userId;

    // ✅ Note: Backend yêu cầu NOT NULL, gửi "" thay vì null
    request['note'] = instructions.trim().isNotEmpty ? instructions.trim() : '';

    // ✅ LOGIC: Lưu đầy đủ 63 fields + 34 fields
    if (isPreMerge) {
      // 📌 63 tỉnh (CU): Lưu 63 fields từ selection hiện tại
      if (selectedProvinceCode != null) {
        request['provinceCode63'] = selectedProvinceCode.toString();
      }
      if (selectedProvince != null) {
        request['provinceName63'] = selectedProvince;
      }
      if (selectedDistrictCode != null) {
        request['districtCode63'] = selectedDistrictCode.toString();
      }
      if (selectedDistrict != null) {
        request['districtName63'] = selectedDistrict;
      }
      if (selectedWardCode != null) {
        request['wardCode63'] = selectedWardCode.toString();
      }
      if (selectedWard != null) {
        request['wardName63'] = selectedWard;
      }

      // Nếu có địa chỉ 34 tỉnh đã convert → lưu vào 34 fields
      if (province34 != null && provinceCode34 != null) {
        request['provinceCode34'] = provinceCode34.toString();
        request['provinceName34'] = province34;
      }
      if (ward34 != null && wardCode34 != null) {
        request['wardCode34'] = wardCode34.toString();
        request['wardName34'] = ward34;
      }
    } else {
      // 📌 34 tỉnh (MOI): Lưu 34 fields từ selection hiện tại
      if (selectedProvinceCode != null) {
        request['provinceCode34'] = selectedProvinceCode.toString();
      }
      if (selectedProvince != null) {
        request['provinceName34'] = selectedProvince;
      }
      if (selectedWardCode != null) {
        request['wardCode34'] = selectedWardCode.toString();
      }
      if (selectedWard != null) {
        request['wardName34'] = selectedWard;
      }

      // ✅ LƯU 63 fields CŨ từ convert options (user đã chọn)
      if (province63 != null && provinceCode63 != null) {
        request['provinceCode63'] = provinceCode63.toString();
        request['provinceName63'] = province63;
      }
      if (district63 != null && districtCode63 != null) {
        request['districtCode63'] = districtCode63.toString();
        request['districtName63'] = district63;
      }
      if (ward63 != null && wardCode63 != null) {
        request['wardCode63'] = wardCode63.toString();
        request['wardName63'] = ward63;
      }
    }

    return request;
  }
}
