import 'package:flutter/material.dart';

class AddressSelectionPopup extends StatelessWidget {
  final Map<String, List<String>> groupedAddresses;
  final String? currentAddress;

  const AddressSelectionPopup({
    Key? key,
    required this.groupedAddresses,
    this.currentAddress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48.0,
                      vertical: 20.0,
                    ),
                    child: Text(
                      'Chọn địa chỉ giao hàng',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color.fromARGB(255, 0, 0, 0),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Divider(height: 1, thickness: 0.5, color: Colors.grey),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      children: _buildAddressList(context),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: Icon(Icons.close, color: Colors.grey.shade600),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  tooltip: 'Đóng',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ HÀM ĐÃ ĐƯỢC CẬP NHẬT HOÀN TOÀN
  List<Widget> _buildAddressList(BuildContext context) {
    final List<Widget> widgets = [];
    groupedAddresses.forEach((group, addresses) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 16.0, 8.0, 8.0),
          child: Text(
            group,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 0, 0, 0),
              fontSize: 16,
            ),
          ),
        ),
      );

      for (var address in addresses) {
        final isSelected = address == currentAddress;

        // Định nghĩa màu sắc dựa trên hình ảnh
        final Color backgroundColor = isSelected
            ? const Color.fromARGB(255, 240, 244, 250)
            : const Color.fromARGB(255, 243, 248, 255);
        final Color borderColor = isSelected
            ? const Color.fromARGB(255, 31, 142, 221)
            : Colors.grey.shade300;
        final Color textColor = isSelected
            ? const Color.fromARGB(255, 31, 142, 221)
            : Colors.black87;
        final Color iconColor = const Color.fromARGB(255, 31, 142, 221);

        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: InkWell(
              onTap: () {
                Navigator.of(context).pop(address);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        address,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: textColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.check_circle, color: iconColor),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }
    });
    return widgets;
  }
}
