// lib/features/13_account/Profile/widgets/conversion_options_widget.dart
import 'package:flutter/material.dart';
import '../services/address_converter.dart';

/// Widget hiển thị danh sách các lựa chọn convert từ 34 tỉnh sang 63 tỉnh
class ConversionOptionsWidget extends StatelessWidget {
  final List<AddressConverterData> options;
  final AddressConverterData? selectedOption;
  final String? selectedWardName;
  final String? errorMessage;
  final Function(AddressConverterData) onOptionSelected;

  const ConversionOptionsWidget({
    super.key,
    required this.options,
    required this.selectedOption,
    required this.selectedWardName,
    required this.onOptionSelected,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    // Chỉ hiển thị khi có nhiều hơn 1 lựa chọn
    if (options.length <= 1) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Phường "$selectedWardName" (34 tỉnh) được gộp từ ${options.length} phường/xã trong hệ thống 63 tỉnh. Vui lòng chọn địa chỉ phù hợp:',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...options.map((option) {
                // ✅ So sánh theo districtCode63 + wardCode63 thay vì object reference
                final isSelected =
                    selectedOption != null &&
                    selectedOption?.districtCode63 == option.districtCode63 &&
                    selectedOption?.wardCode63 == option.wardCode63;
                return InkWell(
                  onTap: () => onOptionSelected(option),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue.shade100 : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Colors.blue.shade700
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.blue.shade700
                                  : Colors.grey.shade400,
                              width: 2,
                            ),
                            color: isSelected
                                ? Colors.blue.shade700
                                : Colors.transparent,
                          ),
                          child: isSelected
                              ? const Center(
                                  child: Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${option.provinceName63} › ${option.districtName63}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.blue.shade900
                                      : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '› ${option.wardName63}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.blue.shade700
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
        // Hiển thị error message inline (nếu có)
        if (errorMessage != null && errorMessage!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEF5350), width: 1),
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
                    errorMessage!,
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
    );
  }
}
