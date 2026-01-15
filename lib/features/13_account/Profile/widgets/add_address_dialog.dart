// lib/features/13_account/Profile/widgets/add_address_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/address_model.dart';
// ✅ ĐÃ ẨN: import '../services/address_converter.dart';
import '../cubit/user_profile_cubit.dart';
import 'address_form_state.dart';
import 'address_form_helpers.dart';
// ✅ ĐÃ ẨN: import 'conversion_options_widget.dart';

/// Dialog để thêm hoặc chỉnh sửa địa chỉ
class AddAddressDialog extends StatefulWidget {
  final Address? initialAddress;
  final Function(Address) onSave;

  const AddAddressDialog({
    super.key,
    this.initialAddress,
    required this.onSave,
  });

  @override
  State<AddAddressDialog> createState() => _AddAddressDialogState();
}

class _AddAddressDialogState extends State<AddAddressDialog> {
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _detailAddressController;
  late TextEditingController _instructionsController;

  // ✅ Error states cho từng field
  String? _fullNameError;
  String? _phoneError;
  String? _provinceError;
  String? _districtError;
  String? _wardError;
  String? _detailAddressError;

  // Form state - Mặc định dùng 63 tỉnh (isPreMerge = true)
  final AddressFormState _state = AddressFormState()..isPreMerge = true;

  @override
  void initState() {
    super.initState();

    _fullNameController = TextEditingController();
    _phoneController = TextEditingController();
    _detailAddressController = TextEditingController();
    _instructionsController = TextEditingController();

    // ✅ Load data theo cấp từ cao xuống thấp
    if (widget.initialAddress != null) {
      _initializeEditMode();
    } else {
      _loadProvinces();
    }
  }

  // Khởi tạo mode edit: load data theo thứ tự tỉnh → huyện → xã → set selected
  Future<void> _initializeEditMode() async {
    final address = widget.initialAddress!;

    // Lấy thông tin từ address
    _state.initializeFromAddress(address);
    _fullNameController.text = _state.fullName;
    _phoneController.text = _state.phone;
    _detailAddressController.text = _state.detailAddress;
    _instructionsController.text = _state.instructions;

    // Bước 1: Load tỉnh/thành
    await _loadProvinces();

    if (_state.selectedProvinceCode == null) return;

    // Bước 2: Load quận/huyện (63 tỉnh) hoặc phường/xã (34 tỉnh)
    if (_state.isPreMerge) {
      // 63 tỉnh: load quận/huyện
      await _loadDistricts(_state.selectedProvinceCode!);

      if (_state.selectedDistrictCode != null) {
        // Bước 3: Load phường/xã
        await _loadWards63(_state.selectedDistrictCode!);
      }
    } else {
      // 34 tỉnh: chỉ có tỉnh → phường/xã (không có quận/huyện)
      await _loadWards34(_state.selectedProvinceCode!);
    }

    // Bước 4: Trigger rebuild để hiển thị selected values
    if (mounted) {
      setState(() {});
    }

    // Bước 5: Tự động tìm mapping (34→63 sẽ load conversion options)
    await _initializeMapping();

    // Bước 6: Rebuild để hiển thị conversion options đã auto-select
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _detailAddressController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _initializeMapping() async {
    await AddressFormHelpers.initializeMapping(_state);
    if (mounted) setState(() {});
  }

  Future<void> _loadProvinces() async {
    setState(() {
      _state.isLoadingProvinces = true;
    });

    try {
      final provinces = await AddressFormHelpers.loadProvinces(
        _state.isPreMerge,
      );

      if (mounted) {
        setState(() {
          _state.provinces = provinces;
          _state.isLoadingProvinces = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state.isLoadingProvinces = false;
          _state.errorMessage = 'Không thể tải danh sách tỉnh/thành phố';
        });
      }
    }
  }

  Future<void> _loadDistricts(String provinceCode) async {
    setState(() {
      _state.isLoadingDistricts = true;
      _state.districts = [];
      _state.wards = [];
    });

    try {
      final districts = await AddressFormHelpers.loadDistricts63(provinceCode);

      if (mounted) {
        setState(() {
          _state.districts = districts;
          _state.isLoadingDistricts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state.isLoadingDistricts = false;
          _state.errorMessage = 'Không thể tải danh sách quận/huyện';
        });
      }
    }
  }

  Future<void> _loadWards63(String districtCode) async {
    setState(() {
      _state.isLoadingWards = true;
      _state.wards = [];
    });

    try {
      final wards = await AddressFormHelpers.loadWards63(districtCode);

      if (mounted) {
        setState(() {
          _state.wards = wards;
          _state.isLoadingWards = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state.isLoadingWards = false;
          _state.errorMessage = 'Không thể tải danh sách phường/xã';
        });
      }
    }
  }

  Future<void> _loadWards34(String provinceCode) async {
    setState(() {
      _state.isLoadingWards = true;
      _state.wards = [];
      _state.clearConvertOptions();
    });

    try {
      final wards = await AddressFormHelpers.loadWards34(provinceCode);

      if (mounted) {
        setState(() {
          _state.wards = wards;
          _state.isLoadingWards = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state.isLoadingWards = false;
          _state.errorMessage = 'Không thể tải danh sách phường/xã';
        });
      }
    }
  }

  Future<void> _autoFindConvertOptions() async {
    final results = await AddressFormHelpers.findConvertOptions(_state);
    if (mounted && results.isNotEmpty) {
      setState(() {
        _state.convertOptions = results;
        _state.selectedConvertOption = null;
      });
    }
  }

  /// ✅ Auto-convert từ 63 tỉnh sang 34 tỉnh khi chọn phường/xã
  Future<void> _autoConvert63To34() async {
    final converted = await AddressFormHelpers.convertFrom63To34(_state);
    if (mounted && converted != null) {
      setState(() {
        // Lưu địa chỉ 34 tỉnh (converted trả về dữ liệu 34 trong các field *63)
        _state.province34 = converted.provinceName63;
        _state.provinceCode34 = converted.provinceCode63;
        _state.ward34 = converted.wardName63;
        _state.wardCode34 = converted.wardCode63;
      });
      print(
        '✅ [AddAddressDialog] Auto-converted 63→34: ${_state.province34} > ${_state.ward34}',
      );
    } else {
      print(
        '⚠️ [AddAddressDialog] Cannot convert 63→34 for: ${_state.selectedProvince} > ${_state.selectedDistrict} > ${_state.selectedWard}',
      );
    }
  }

  Future<void> _handleSave() async {
    // Update state from controllers
    _state.fullName = _fullNameController.text;
    _state.phone = _phoneController.text;
    _state.detailAddress = _detailAddressController.text;
    _state.instructions = _instructionsController.text;

    // ✅ Clear tất cả errors
    setState(() {
      _fullNameError = null;
      _phoneError = null;
      _provinceError = null;
      _districtError = null;
      _wardError = null;
      _detailAddressError = null;
      _state.errorMessage = null;
    });

    // ✅ Validate từng field riêng
    bool hasError = false;

    if (_fullNameController.text.trim().isEmpty) {
      setState(() => _fullNameError = 'Vui lòng nhập họ và tên');
      hasError = true;
    }

    if (_phoneController.text.trim().isEmpty) {
      setState(() => _phoneError = 'Vui lòng nhập số điện thoại');
      hasError = true;
    } else if (!RegExp(r'^0[0-9]{9}$').hasMatch(_phoneController.text.trim())) {
      setState(
        () => _phoneError = 'Số điện thoại phải bắt đầu bằng 0 và có 10 chữ số',
      );
      hasError = true;
    }

    if (_state.selectedProvince == null) {
      setState(() => _provinceError = 'Vui lòng chọn Tỉnh/Thành phố');
      hasError = true;
    }

    if (_state.isPreMerge && _state.selectedDistrict == null) {
      setState(() => _districtError = 'Vui lòng chọn Quận/Huyện');
      hasError = true;
    }

    if (_state.selectedWard == null) {
      setState(() => _wardError = 'Vui lòng chọn Phường/Xã');
      hasError = true;
    }

    if (_detailAddressController.text.trim().isEmpty) {
      setState(() => _detailAddressError = 'Vui lòng nhập địa chỉ chi tiết');
      hasError = true;
    }

    if (hasError) {
      return;
    }

    setState(() {
      _state.isSaving = true;
      _state.errorMessage = null;
    });

    try {
      // ✅ Auto-convert và lưu cityNew/districtNew cho backend
      await AddressFormHelpers.autoConvertAndSaveForBackend(_state);

      // ✅ VALIDATE: CHỈ áp dụng cho ADD (không áp dụng cho EDIT)
      // Nếu là 34 tỉnh, có nhiều convert options, và chưa chọn option → Bắt buộc phải chọn
      if (widget.initialAddress == null && // ✅ CHỈ validate khi ADD (tạo mới)
          !_state.isPreMerge &&
          _state.convertOptions.length > 1 &&
          _state.selectedConvertOption == null) {
        if (mounted) {
          setState(() {
            _state.isSaving = false;
            _state.errorMessage =
                'Vui lòng chọn 1 trong ${_state.convertOptions.length} địa chỉ tương ứng trong hệ thống 63 tỉnh';
          });
        }
        return;
      }

      // ✅ Convert sang AddressRequest để gửi lên backend
      final addressRequest = _state.toAddressRequest();

      // Set isDefault nếu là edit mode
      if (widget.initialAddress != null) {
        addressRequest['isDefault'] = widget.initialAddress!.isDefault;
      }

      print('📡 [AddAddressDialog] Sending request: $addressRequest');

      // ✅ Gọi UserProfileCubit để save
      final userProfileCubit = context.read<UserProfileCubit>();

      dynamic addressResponse;
      if (widget.initialAddress == null) {
        // Tạo mới
        addressResponse = await userProfileCubit.createUserAddress(
          addressRequest,
        );
      } else {
        // Cập nhật
        addressResponse = await userProfileCubit.updateUserAddress(
          widget.initialAddress!.id,
          addressRequest,
        );
      }

      print('✅ [AddAddressDialog] Response: $addressResponse');

      // ✅ Convert response thành Address model để trả về
      final address = Address.fromAddressResponse(addressResponse);

      // ✅ Call legacy onSave callback (để compatibility với code cũ)
      await widget.onSave(address);

      if (mounted) {
        Navigator.of(context).pop(address);
        // ✅ ĐÃ BỎ: Dialog thành công - Không cần hiển thị nữa
        // _showSuccessDialog(context);
      }
    } catch (e) {
      print('❌ [AddAddressDialog] Error saving address: $e');
      if (mounted) {
        setState(() {
          _state.isSaving = false;
          _state.errorMessage = e.toString();
        });
      }
    }
  }

  // ✅ ĐÃ BỎ: Dialog thành công - Không cần hiển thị nữa
  // void _showSuccessDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       Future.delayed(const Duration(seconds: 2), () {
  //         if (context.mounted) {
  //           Navigator.of(context).pop();
  //         }
  //       });
  //
  //       return Dialog(
  //         backgroundColor: Colors.transparent,
  //         elevation: 0,
  //         child: Container(
  //           padding: const EdgeInsets.all(32),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(16),
  //           ),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Container(
  //                 width: 80,
  //                 height: 80,
  //                 decoration: BoxDecoration(
  //                   color: const Color(0xFF4CAF50).withOpacity(0.1),
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: const Icon(
  //                   Icons.check_circle,
  //                   color: Color(0xFF4CAF50),
  //                   size: 50,
  //                 ),
  //               ),
  //               const SizedBox(height: 24),
  //               const Text(
  //                 'Thành công!',
  //                 style: TextStyle(
  //                   fontSize: 24,
  //                   fontWeight: FontWeight.bold,
  //                   color: Colors.black87,
  //                 ),
  //               ),
  //               const SizedBox(height: 8),
  //               Text(
  //                 widget.initialAddress == null
  //                     ? 'Địa chỉ đã được thêm'
  //                     : 'Địa chỉ đã được cập nhật',
  //                 style: TextStyle(
  //                   fontSize: 14,
  //                   color: Colors.grey.shade600,
  //                   fontFamily: 'Montserrat',
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  // ✅ ĐÃ ẨN: Method chuyển đổi giữa 34/63 tỉnh - Không dùng nữa vì chỉ dùng 63 tỉnh
  // Future<void> _handleAddressTypeChange(bool toPreMerge) async {
  //   if (_state.isPreMerge == toPreMerge) return;
  //   ... (code đã được comment)
  // }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.initialAddress == null
                          ? 'Thêm địa chỉ mới'
                          : 'Cập nhật địa chỉ',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _state.isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 24,
                        color: _state.isSaving ? Colors.grey : Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Họ và tên
                    _buildTextField(
                      controller: _fullNameController,
                      label: 'Họ và tên *',
                      hint: 'Nhập họ và tên',
                      icon: Icons.person_outline,
                      errorText: _fullNameError,
                      onChanged: (value) {
                        if (_fullNameError != null) {
                          setState(() => _fullNameError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // Số điện thoại
                    _buildTextField(
                      controller: _phoneController,
                      label: 'Số điện thoại *',
                      hint: 'Nhập số điện thoại',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      errorText: _phoneError,
                      onChanged: (value) {
                        if (_phoneError != null) {
                          setState(() => _phoneError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // ✅ ĐÃ ẨN: Loại địa chỉ (Trước/Sau sáp nhập) - Chỉ dùng 63 tỉnh
                    // Text(
                    //   'Địa chỉ',
                    //   style: TextStyle(
                    //     fontSize: 13,
                    //     color: Colors.grey.shade600,
                    //     fontWeight: FontWeight.w500,
                    //     fontFamily: 'Montserrat',
                    //   ),
                    // ),
                    // const SizedBox(height: 8),
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: _buildAddressTypeOption(
                    //         title: 'Sau sáp nhập',
                    //         subtitle: '34 tỉnh',
                    //         isSelected: !_state.isPreMerge,
                    //         onTap: () => _handleAddressTypeChange(false),
                    //       ),
                    //     ),
                    //     const SizedBox(width: 12),
                    //     Expanded(
                    //       child: _buildAddressTypeOption(
                    //         title: 'Trước sáp nhập',
                    //         subtitle: '63 tỉnh',
                    //         isSelected: _state.isPreMerge,
                    //         onTap: () => _handleAddressTypeChange(true),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // const SizedBox(height: 16),

                    // Tỉnh/Thành phố
                    _buildDropdown(
                      label: 'Tỉnh/Thành phố *',
                      hint: 'Chọn Tỉnh/TP',
                      value: _state.selectedProvince,
                      items: _getProvinceItems(),
                      onChanged: (value) {
                        // ✅ Clear error khi user chọn
                        if (_provinceError != null) {
                          setState(() => _provinceError = null);
                        }

                        final selected = _state.provinces.firstWhere(
                          (p) => p['name'] == value,
                          orElse: () => {},
                        );
                        setState(() {
                          _state.selectedProvince = value;
                          // ✅ Convert int to String
                          _state.selectedProvinceCode = selected['code']
                              ?.toString();
                          _state.clearDistrictSelection();

                          if (_state.isPreMerge) {
                            _state.province63 = value;
                            _state.provinceCode63 = selected['code']
                                ?.toString();
                            _state.clear34Mapping();
                          } else {
                            _state.province34 = value;
                            _state.provinceCode34 = selected['code']
                                ?.toString();
                            _state.clear63Mapping();
                            _state.clearConvertOptions();
                          }
                        });

                        if (_state.selectedProvinceCode != null) {
                          if (_state.isPreMerge) {
                            _loadDistricts(_state.selectedProvinceCode!);
                          } else {
                            _loadWards34(_state.selectedProvinceCode!);
                          }
                        }
                      },
                      isLoading: _state.isLoadingProvinces,
                      errorText: _provinceError,
                    ),

                    // Quận/Huyện (chỉ hiện khi là trước sáp nhập)
                    if (_state.isPreMerge) ...[
                      const SizedBox(height: 16),
                      _buildDropdown(
                        label: 'Quận/Huyện',
                        hint: 'Chọn Quận/Huyện',
                        value: _state.selectedDistrict,
                        items: _getDistrictItems(),
                        onChanged: (value) {
                          // ✅ Clear error khi user chọn
                          if (_districtError != null) {
                            setState(() => _districtError = null);
                          }

                          final selected = _state.districts.firstWhere(
                            (d) => d['name'] == value,
                            orElse: () => {},
                          );
                          setState(() {
                            _state.selectedDistrict = value;
                            // ✅ Convert int to String
                            _state.selectedDistrictCode = selected['code']
                                ?.toString();
                            _state.clearWardSelection();

                            _state.district63 = value;
                            _state.districtCode63 = selected['code']
                                ?.toString();
                            _state.clear34Mapping();
                          });

                          if (_state.selectedDistrictCode != null) {
                            _loadWards63(_state.selectedDistrictCode!);
                          }
                        },
                        isLoading: _state.isLoadingDistricts,
                        errorText: _districtError,
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Phường/Xã
                    _buildDropdown(
                      label: 'Phường/Xã *',
                      hint: 'Chọn Phường/Xã',
                      value: _state.selectedWard,
                      items: _getWardItems(),
                      onChanged: (value) async {
                        // ✅ Clear error khi user chọn
                        if (_wardError != null) {
                          setState(() => _wardError = null);
                        }

                        final selected = _state.wards.firstWhere(
                          (w) => w['name'] == value,
                          orElse: () => {},
                        );
                        setState(() {
                          _state.selectedWard = value;
                          // ✅ Convert int/double to String
                          final codeValue = selected['code'];
                          _state.selectedWardCode = codeValue is double
                              ? codeValue.toInt().toString()
                              : codeValue?.toString();

                          if (_state.isPreMerge) {
                            _state.ward63 = value;
                            _state.wardCode63 = codeValue is double
                                ? codeValue.toInt().toString()
                                : codeValue?.toString();
                            // ✅ Clear 34 mapping để auto-convert lại
                            _state.clear34Mapping();
                          } else {
                            _state.ward34 = value;
                            _state.wardCode34 = codeValue is double
                                ? codeValue.toInt().toString()
                                : codeValue?.toString();
                            _state.clear63Mapping();
                            _state.selectedConvertOption = null;
                          }
                        });

                        // ✅ Auto-convert 63→34 khi chọn phường/xã trong hệ thống 63 tỉnh
                        if (_state.isPreMerge) {
                          await _autoConvert63To34();
                        } else {
                          await _autoFindConvertOptions();
                        }
                      },
                      isLoading: _state.isLoadingWards,
                      errorText: _wardError,
                    ),

                    // ✅ ĐÃ ẨN: Hiển thị danh sách các lựa chọn convert (không cần vì chỉ dùng 63 tỉnh)
                    // const SizedBox(height: 16),
                    // ConversionOptionsWidget(
                    //   options: _state.convertOptions,
                    //   selectedOption: _state.selectedConvertOption,
                    //   selectedWardName: _state.selectedWard,
                    //   onOptionSelected: (option) {
                    //     setState(() {
                    //       _state.selectedConvertOption = option;
                    //       _state.province63 = option.provinceName63;
                    //       _state.provinceCode63 = option.provinceCode63;
                    //       _state.district63 = option.districtName63;
                    //       _state.districtCode63 = option.districtCode63;
                    //       _state.ward63 = option.wardName63;
                    //       _state.wardCode63 = option.wardCode63;
                    //     });
                    //   },
                    // ),

                    // ✅ Hiển thị 2 dòng địa chỉ: Địa chỉ cũ (đầy đủ) + Địa chỉ mới (phường/xã + tỉnh/thành phố)
                    if (_state.selectedProvince != null &&
                        _state.selectedWard != null) ...[
                      const SizedBox(height: 16),
                      _buildAddressPreview(),
                    ],

                    const SizedBox(height: 16),

                    // Địa chỉ chi tiết
                    _buildTextField(
                      controller: _detailAddressController,
                      label: 'Địa chỉ chi tiết *',
                      hint: 'Số nhà, tên đường, tòa nhà, v.v.',
                      icon: Icons.home_outlined,
                      maxLines: 2,
                      errorText: _detailAddressError,
                      onChanged: (value) {
                        if (_detailAddressError != null) {
                          setState(() => _detailAddressError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // Hướng dẫn (không bắt buộc)
                    _buildTextField(
                      controller: _instructionsController,
                      label: 'Hướng dẫn (không bắt buộc)',
                      hint: 'Ví dụ: Gọi trước khi giao',
                      icon: Icons.info_outline,
                      maxLines: 2,
                    ),

                    // Error message
                    if (_state.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFEF5350),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Color(0xFFEF5350),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _state.errorMessage!,
                                style: const TextStyle(
                                  color: Color(0xFFEF5350),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const Divider(height: 1),

            // Nút thêm/cập nhật địa chỉ
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _state.isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0000CD),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                  icon: _state.isSaving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          widget.initialAddress == null
                              ? Icons.add_circle_outline
                              : Icons.edit_outlined,
                          size: 18,
                        ),
                  label: Text(
                    widget.initialAddress == null ? 'Thêm địa chỉ' : 'Cập nhật',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: errorText != null ? Colors.red : Colors.grey.shade300,
              width: errorText != null ? 1.5 : 1,
            ),
          ),
          child: TextField(
            controller: controller,
            enabled: !_state.isSaving,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            maxLines: maxLines,
            onChanged: onChanged,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.normal,
                fontFamily: 'Montserrat',
              ),
              prefixIcon: Icon(icon, color: Colors.grey.shade600, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
        // ✅ Hiển thị error message màu đỏ bên dưới field
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
      ],
    );
  }

  // ✅ ĐÃ ẨN: Method _buildAddressTypeOption - Không dùng nữa vì chỉ dùng 63 tỉnh
  // Widget _buildAddressTypeOption({
  //   required String title,
  //   required String subtitle,
  //   required bool isSelected,
  //   required VoidCallback onTap,
  // }) {
  //   return InkWell(
  //     ... (code đã được comment)
  //   );
  // }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    bool isLoading = false,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: errorText != null ? Colors.red : Colors.grey.shade300,
              width: errorText != null ? 1.5 : 1,
            ),
          ),
          child: isLoading
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Đang tải...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                )
              : DropdownButtonFormField<String>(
                  value: value,
                  isExpanded: true,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                      fontFamily: 'Montserrat',
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  dropdownColor: Colors.white,
                  items: items,
                  onChanged: _state.isSaving ? null : onChanged,
                ),
        ),
        // ✅ Hiển thị error message màu đỏ bên dưới dropdown
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
      ],
    );
  }

  List<DropdownMenuItem<String>> _getProvinceItems() {
    return _state.provinces
        .map(
          (p) => DropdownMenuItem<String>(
            value: p['name'] as String,
            child: Text(p['name'] as String),
          ),
        )
        .toList();
  }

  List<DropdownMenuItem<String>> _getDistrictItems() {
    return _state.districts
        .map(
          (d) => DropdownMenuItem<String>(
            value: d['name'] as String,
            child: Text(d['name'] as String),
          ),
        )
        .toList();
  }

  List<DropdownMenuItem<String>> _getWardItems() {
    return _state.wards
        .map(
          (w) => DropdownMenuItem<String>(
            value: w['name'] as String,
            child: Text(w['name'] as String),
          ),
        )
        .toList();
  }

  /// ✅ Widget hiển thị preview 2 dòng địa chỉ:
  /// - Dòng 1: Địa chỉ cũ đầy đủ (Phường/Xã, Quận/Huyện, Tỉnh/TP) - 63 tỉnh
  /// - Dòng 2: Địa chỉ mới (Phường/Xã + Tỉnh/TP) - 34 tỉnh - style nhỏ, màu xanh, in nghiêng
  Widget _buildAddressPreview() {
    // Địa chỉ cũ đầy đủ (63 tỉnh): Phường/Xã, Quận/Huyện, Tỉnh/TP
    final String oldAddress = [
      _state.selectedWard,
      _state.selectedDistrict,
      _state.selectedProvince,
    ].where((e) => e != null && e.isNotEmpty).join(', ');

    // ✅ Địa chỉ mới (34 tỉnh): Lấy từ state.province34, state.ward34 (đã convert)
    final String newAddress = [
      _state.ward34,
      _state.province34,
    ].where((e) => e != null && e.isNotEmpty).join(', ');

    // Nếu chưa có địa chỉ 34, không hiển thị dòng 2
    final bool hasNewAddress =
        _state.province34 != null && _state.ward34 != null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Text(
            'Địa chỉ đã chọn:',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 8),

          // Dòng 1: Địa chỉ cũ đầy đủ (63 tỉnh)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on, size: 16, color: Colors.grey.shade700),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  oldAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ],
          ),

          // Dòng 2: Địa chỉ mới (34 tỉnh) - Chỉ hiển thị khi đã có dữ liệu convert
          if (hasNewAddress) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 22), // Căn lề với dòng trên
                Expanded(
                  child: Text(
                    '↳ Địa chỉ mới: $newAddress',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF1976D2), // Màu xanh dương
                      fontStyle: FontStyle.italic, // In nghiêng
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
