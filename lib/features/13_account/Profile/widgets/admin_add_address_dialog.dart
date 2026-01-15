// lib/features/13_account/Profile/widgets/admin_add_address_dialog.dart
import 'package:flutter/material.dart';
import '../models/address_model.dart';
import '../services/address_converter.dart';
import 'address_form_state.dart';
import 'address_form_helpers.dart';
import 'conversion_options_widget.dart';

/// Dialog để thêm hoặc chỉnh sửa địa chỉ Khu Vực (Admin)
///
/// Phiên bản đơn giản: Chỉ có Tỉnh/Quận/Phường + Địa chỉ chi tiết
/// Bỏ qua: Họ tên, Số điện thoại, Hướng dẫn
class AdminAddAddressDialog extends StatefulWidget {
  final Address? initialAddress;
  final Function(Address) onSave;

  const AdminAddAddressDialog({
    super.key,
    this.initialAddress,
    required this.onSave,
  });

  @override
  State<AdminAddAddressDialog> createState() => _AdminAddAddressDialogState();
}

class _AdminAddAddressDialogState extends State<AdminAddAddressDialog> {
  late TextEditingController _detailAddressController;

  // Form state
  final AddressFormState _state = AddressFormState();

  @override
  void initState() {
    super.initState();

    _detailAddressController = TextEditingController();

    if (widget.initialAddress != null) {
      _state.initializeFromAddress(widget.initialAddress);
      _detailAddressController.text = _state.detailAddress;

      // Tự động tìm mapping khi mở form edit
      _initializeMapping();
    }

    // Load provinces
    _loadProvinces();
  }

  @override
  void dispose() {
    _detailAddressController.dispose();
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

          // Load districts/wards if editing existing address
          if (widget.initialAddress != null &&
              _state.selectedProvinceCode != null) {
            if (_state.isPreMerge) {
              _loadDistricts(_state.selectedProvinceCode!);
            } else {
              _loadWards34(_state.selectedProvinceCode!);
            }
          }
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

          // Load wards if editing existing address
          if (widget.initialAddress != null &&
              _state.selectedDistrictCode != null) {
            _loadWards63(_state.selectedDistrictCode!);
          }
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

  /// Validation form (Admin version - chỉ cần Tỉnh/Quận/Phường + Địa chỉ)
  String? _validateForm() {
    if (_state.selectedProvince == null) {
      return 'Vui lòng chọn Tỉnh/Thành phố';
    }

    if (_state.isPreMerge) {
      // 63 tỉnh: cần Tỉnh, Quận, Phường
      if (_state.selectedDistrict == null) {
        return 'Vui lòng chọn Quận/Huyện';
      }
      if (_state.selectedWard == null) {
        return 'Vui lòng chọn Phường/Xã';
      }
    } else {
      // 34 tỉnh: cần Tỉnh, Phường
      if (_state.selectedWard == null) {
        return 'Vui lòng chọn Phường/Xã';
      }
    }

    if (_detailAddressController.text.trim().isEmpty) {
      return 'Vui lòng nhập địa chỉ chi tiết';
    }

    return null;
  }

  Future<void> _handleSave() async {
    // Update state from controller
    _state.detailAddress = _detailAddressController.text;

    // Clear error
    setState(() {
      _state.errorMessage = null;
    });

    // Validate
    final error = _validateForm();
    if (error != null) {
      setState(() {
        _state.errorMessage = error;
      });
      return;
    }

    setState(() {
      _state.isSaving = true;
      _state.errorMessage = null;
    });

    try {
      // Tạo Address cho admin (không cần fullName, phoneNumber)
      final address = Address(
        id:
            widget.initialAddress?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: '', // Admin không cần
        phoneNumber: '', // Admin không cần
        province: _state.selectedProvince!,
        provinceCode: _state.selectedProvinceCode!,
        district: _state.selectedDistrict ?? '',
        districtCode: _state.selectedDistrictCode,
        ward: _state.selectedWard!,
        wardCode: _state.selectedWardCode!,
        detailAddress: _state.detailAddress.trim(),
        instructions: null, // Admin không cần
        isDefault: false,
        isPreMerge: _state.isPreMerge,
        district63: !_state.isPreMerge ? _state.district63 : null,
        districtCode63: !_state.isPreMerge ? _state.districtCode63 : null,
      );

      await widget.onSave(address);

      if (mounted) {
        Navigator.of(context).pop(address);
        _showSuccessDialog(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state.isSaving = false;
          _state.errorMessage = e.toString();
        });
      }
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 2), () {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 50,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Thành công!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.initialAddress == null
                      ? 'Địa chỉ đã được thêm'
                      : 'Địa chỉ đã được cập nhật',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleAddressTypeChange(bool toPreMerge) async {
    if (_state.isPreMerge == toPreMerge) return;

    if (toPreMerge) {
      // Chuyển từ 34 tỉnh → 63 tỉnh
      _state.saveTo34Variables();

      if (_state.has63Address()) {
        setState(() {
          _state.isPreMerge = true;
          _state.restoreFrom63Variables();
          _state.clearConvertOptions();
        });

        await _loadProvinces();
        if (_state.selectedProvinceCode != null) {
          await _loadDistricts(_state.selectedProvinceCode!);
        }
        if (_state.selectedDistrictCode != null) {
          await _loadWards63(_state.selectedDistrictCode!);
        }
      } else if (_state.selectedProvinceCode != null &&
          _state.selectedWardCode != null &&
          _state.selectedProvince != null &&
          _state.selectedWard != null) {
        // Chưa có địa chỉ 63 → convert hoặc chọn từ list
        AddressConverterData? selectedResult;

        if (_state.selectedConvertOption != null) {
          selectedResult = _state.selectedConvertOption;
        } else {
          final results = await AddressFormHelpers.findConvertOptions(_state);

          if (results.isNotEmpty) {
            if (results.length > 1) {
              // Có nhiều options
              setState(() {
                _state.convertOptions = results;
              });
              return;
            } else {
              selectedResult = results[0];
            }
          }
        }

        if (selectedResult != null && mounted) {
          setState(() {
            _state.isPreMerge = true;
            _state.selectedProvince = selectedResult!.provinceName63;
            _state.selectedProvinceCode = selectedResult.provinceCode63;
            _state.selectedDistrict = selectedResult.districtName63;
            _state.selectedDistrictCode = selectedResult.districtCode63;
            _state.selectedWard = selectedResult.wardName63;
            _state.selectedWardCode = selectedResult.wardCode63;

            _state.province63 = selectedResult.provinceName63;
            _state.provinceCode63 = selectedResult.provinceCode63;
            _state.district63 = selectedResult.districtName63;
            _state.districtCode63 = selectedResult.districtCode63;
            _state.ward63 = selectedResult.wardName63;
            _state.wardCode63 = selectedResult.wardCode63;

            _state.selectedConvertOption = null;
          });

          await _loadProvinces();
          if (_state.selectedProvinceCode != null) {
            await _loadDistricts(_state.selectedProvinceCode!);
          }
          if (_state.selectedDistrictCode != null) {
            await _loadWards63(_state.selectedDistrictCode!);
          }
        } else {
          setState(() {
            _state.isPreMerge = true;
            _state.clearProvinceSelection();
            _state.selectedConvertOption = null;
          });
          _loadProvinces();
        }
      } else {
        setState(() {
          _state.isPreMerge = true;
          _state.clearConvertOptions();
        });
        _loadProvinces();
      }
    } else {
      // Chuyển từ 63 tỉnh → 34 tỉnh
      _state.saveTo63Variables();

      if (_state.has34Address()) {
        setState(() {
          _state.isPreMerge = false;
          _state.restoreFrom34Variables();
        });

        await _loadProvinces();
        if (_state.selectedProvinceCode != null) {
          await _loadWards34(_state.selectedProvinceCode!);
        }
      } else if (_state.selectedProvinceCode != null &&
          _state.selectedDistrictCode != null &&
          _state.selectedWardCode != null &&
          _state.selectedProvince != null &&
          _state.selectedDistrict != null &&
          _state.selectedWard != null) {
        final converted = await AddressFormHelpers.convertFrom63To34(_state);

        if (converted != null && mounted) {
          setState(() {
            _state.isPreMerge = false;
            _state.selectedProvince = converted.provinceName63;
            _state.selectedProvinceCode = converted.provinceCode63;
            _state.selectedDistrict = null;
            _state.selectedDistrictCode = null;
            _state.selectedWard = converted.wardName63;
            _state.selectedWardCode = converted.wardCode63;

            _state.province34 = converted.provinceName63;
            _state.provinceCode34 = converted.provinceCode63;
            _state.ward34 = converted.wardName63;
            _state.wardCode34 = converted.wardCode63;
          });

          await _loadProvinces();
          if (_state.selectedProvinceCode != null) {
            await _loadWards34(_state.selectedProvinceCode!);
          }
        } else {
          setState(() {
            _state.isPreMerge = false;
            _state.clearProvinceSelection();
          });
          _loadProvinces();
        }
      } else {
        setState(() {
          _state.isPreMerge = false;
        });
        _loadProvinces();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 650),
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
                          ? 'Thêm địa chỉ khu vực'
                          : 'Cập nhật địa chỉ khu vực',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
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
                    // Loại địa chỉ (Trước/Sau sáp nhập)
                    Text(
                      'Hệ thống địa chỉ',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildAddressTypeOption(
                            title: '63 Tỉnh (Cũ)',
                            subtitle: 'Tỉnh → Quận → Phường',
                            isSelected: _state.isPreMerge,
                            onTap: () => _handleAddressTypeChange(true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildAddressTypeOption(
                            title: '34 Tỉnh (Mới)',
                            subtitle: 'Tỉnh → Phường',
                            isSelected: !_state.isPreMerge,
                            onTap: () => _handleAddressTypeChange(false),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Tỉnh/Thành phố
                    _buildDropdown(
                      label: 'Tỉnh/Thành phố',
                      hint: 'Chọn Tỉnh/TP',
                      value: _state.selectedProvince,
                      items: _getProvinceItems(),
                      onChanged: (value) {
                        if (value != null) {
                          final province = _state.provinces.firstWhere(
                            (p) => p['name'] == value,
                          );
                          setState(() {
                            _state.selectedProvince = value;
                            _state.selectedProvinceCode = province['code']
                                ?.toString();
                          });

                          if (_state.isPreMerge) {
                            _loadDistricts(_state.selectedProvinceCode ?? '');
                          } else {
                            _loadWards34(_state.selectedProvinceCode ?? '');
                          }
                        }
                      },
                      isLoading: _state.isLoadingProvinces,
                    ),

                    // Quận/Huyện (chỉ hiện khi là 63 tỉnh)
                    if (_state.isPreMerge) ...[
                      const SizedBox(height: 16),
                      _buildDropdown(
                        label: 'Quận/Huyện',
                        hint: 'Chọn Quận/Huyện',
                        value: _state.selectedDistrict,
                        items: _getDistrictItems(),
                        onChanged: (value) {
                          if (value != null) {
                            final district = _state.districts.firstWhere(
                              (d) => d['name'] == value,
                            );
                            setState(() {
                              _state.selectedDistrict = value;
                              _state.selectedDistrictCode = district['code']
                                  ?.toString();
                            });

                            _loadWards63(_state.selectedDistrictCode ?? '');
                          }
                        },
                        isLoading: _state.isLoadingDistricts,
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Phường/Xã
                    _buildDropdown(
                      label: 'Phường/Xã',
                      hint: 'Chọn Phường/Xã',
                      value: _state.selectedWard,
                      items: _getWardItems(),
                      onChanged: (value) {
                        if (value != null) {
                          final ward = _state.wards.firstWhere(
                            (w) => w['name'] == value,
                          );
                          setState(() {
                            _state.selectedWard = value;
                            _state.selectedWardCode = ward['code']?.toString();
                          });

                          // Auto find convert options nếu là 34 tỉnh
                          if (!_state.isPreMerge) {
                            _autoFindConvertOptions();
                          }
                        }
                      },
                      isLoading: _state.isLoadingWards,
                    ),

                    // Hiển thị danh sách các lựa chọn convert
                    const SizedBox(height: 16),
                    ConversionOptionsWidget(
                      options: _state.convertOptions,
                      selectedOption: _state.selectedConvertOption,
                      selectedWardName: _state.selectedWard,
                      onOptionSelected: (option) {
                        setState(() {
                          _state.selectedConvertOption = option;
                          _state.province63 = option.provinceName63;
                          _state.provinceCode63 = option.provinceCode63;
                          _state.district63 = option.districtName63;
                          _state.districtCode63 = option.districtCode63;
                          _state.ward63 = option.wardName63;
                          _state.wardCode63 = option.wardCode63;
                        });
                      },
                      errorMessage: _state.errorMessage,
                    ),

                    const SizedBox(height: 16),

                    // Địa chỉ chi tiết (ADMIN: BẮT BUỘC)
                    _buildTextField(
                      controller: _detailAddressController,
                      label: 'Địa chỉ chi tiết',
                      hint: '123 Đường ABC, Tòa nhà XYZ, ...',
                      icon: Icons.location_on_outlined,
                      maxLines: 3,
                    ),

                    // Error message
                    if (_state.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _state.errorMessage!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.red.shade600,
                                  fontFamily: 'Montserrat',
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

            // Action buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _state.isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Text(
                        'Hủy',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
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
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              widget.initialAddress == null
                                  ? Icons.add
                                  : Icons.check,
                              size: 18,
                            ),
                      label: Text(
                        widget.initialAddress == null
                            ? 'Thêm địa chỉ'
                            : 'Cập nhật',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                ],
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
    int maxLines = 1,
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
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: TextField(
            controller: controller,
            enabled: !_state.isSaving,
            maxLines: maxLines,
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
      ],
    );
  }

  Widget _buildAddressTypeOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _state.isSaving ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.grey.shade400 : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? Colors.grey.shade600
                      : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected ? Colors.grey.shade600 : Colors.transparent,
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.check, size: 12, color: Colors.white),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    bool isLoading = false,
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
            border: Border.all(color: Colors.grey.shade300, width: 1),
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
                          fontSize: 14,
                          color: Colors.grey.shade600,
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
      ],
    );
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
}
