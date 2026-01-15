import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/18_payment/widgets/AddressSelectionPopup.dart';
import 'package:intl/intl.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import '../utils/delivery_date_calculator.dart';
import 'delivery_date_picker.dart';
import 'product_details_list.dart';

class DeliveryTimeSection extends StatefulWidget {
  final PaymentLoaded state;

  const DeliveryTimeSection({Key? key, required this.state}) : super(key: key);

  @override
  State<DeliveryTimeSection> createState() => _DeliveryTimeSectionState();
}

class _DeliveryTimeSectionState extends State<DeliveryTimeSection> {
  late DateTime _selectedDate;

  final Map<String, List<String>> _groupedAddresses = {
    'Đông Nam Bộ': [
      'Nam 102, đường 41, P. Tân Hưng, Quận 7, TP. Hồ Chí Minh',
      'Chung cư Sunrise City, 27 Nguyễn Hữu Thọ, P. Tân Hưng, Quận 7, TP. Hồ Chí Minh',
      '35 Lê Thánh Tôn, P. Bến Nghé, Quận 1, TP. Hồ Chí Minh',
    ],
    'Tây Nam Bộ': [
      '130 Nguyễn Văn Cừ, P. An Khánh, Quận Ninh Kiều, Cần Thơ',
      'Vincom Hùng Vương, 2 Hùng Vương, P. Thới Bình, Quận Ninh Kiều, Cần Thơ',
    ],
  };

  String? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    if (_groupedAddresses.isNotEmpty &&
        _groupedAddresses.values.first.isNotEmpty) {
      _selectedAddress = _groupedAddresses.values.first.first;
    }

    debugPrint(
      '📦 [DeliveryTimeSection] Init với ${widget.state.cartItems.length} sản phẩm',
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> deliveryOptions = [
      {
        'id': 'slot1',
        'timeRange': '9-12',
        'requirement': '8',
        'displayRange': '09:00 AM - 12:00 PM',
      },
      {
        'id': 'slot2',
        'timeRange': '14-17',
        'requirement': '13',
        'displayRange': '02:00 PM - 05:00 PM',
      },
      {
        'id': 'slot3',
        'timeRange': '19-22',
        'requirement': '17',
        'displayRange': '07:00 PM - 10:00 PM',
      },
    ];

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth <= 500;

    final containerPadding = isMobileSmall
        ? const EdgeInsets.all(12)
        : const EdgeInsets.all(16);
    final spacingHeight = isMobileSmall ? 12.0 : 16.0;

    return Container(
      padding: containerPadding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(),
          SizedBox(height: spacingHeight),
          // Row(
          //   children: [
          //     Flexible(child: _buildAddressSelectorButton()),
          //     const SizedBox(width: 12),
          //     _buildDateSelector(),
          //   ],
          // ),
          //  SizedBox(height: isMobileSmall ? 10.0 : 12.0),
          _buildItemsTotal(),
          SizedBox(height: spacingHeight),

          // ✅ SỬA LỖI: THAY THẾ GRIDVIEW BẰNG LAYOUTBUILDER + WRAP/LISTVIEW
          // LayoutBuilder(
          //   builder: (context, constraints) {
          //     const double spacing = 12.0;

          //     // Helper function để build danh sách card
          //     List<Widget> buildCards() {
          //       return deliveryOptions.map((option) {
          //         final isSelected =
          //             widget.state.selectedTimeSlot.id == option['id'];
          //         final isAvailable = _isSlotAvailable(
          //           int.parse(option['requirement']),
          //           _selectedDate,
          //         );
          //         return _buildTimeSlotCard(
          //           option: option,
          //           isSelected: isSelected,
          //           isAvailable: isAvailable,
          //           onTap: () {
          //             if (isAvailable) {
          //               context.read<PaymentCubit>().selectTimeSlot(
          //                 option['id'],
          //               );
          //             }
          //           },
          //         );
          //       }).toList();
          //     }

          //     // Layout 1 cột cho màn hình nhỏ
          //     if (constraints.maxWidth <= 500) {
          //       final cards = buildCards();
          //       return ListView.separated(
          //         shrinkWrap: true,
          //         physics: const NeverScrollableScrollPhysics(),
          //         itemCount: cards.length,
          //         itemBuilder: (context, index) => cards[index],
          //         separatorBuilder: (context, index) =>
          //             const SizedBox(height: spacing),
          //       );
          //     }
          //     // Layout 2 cột cho màn hình lớn hơn
          //     else {
          //       return Wrap(
          //         spacing: spacing,
          //         runSpacing: spacing,
          //         children: buildCards().map((card) {
          //           final itemWidth = (constraints.maxWidth - spacing) / 2.0;
          //           return SizedBox(width: itemWidth, child: card);
          //         }).toList(),
          //       );
          //     }
          //   },
          // ),
          SizedBox(height: spacingHeight),
          _buildShippingFeeDetails(),
          SizedBox(height: isMobileSmall ? 6.0 : 8.0),
          //_buildDeliveryTimeInfo(),

          // ✅ Ngày giao dự kiến từ API shipping (chỉ hiện sau khi tính toán)
          if (widget.state.estimatedDeliveryDate != null) ...[
            SizedBox(height: isMobileSmall ? 6.0 : 8.0),
            Text(
              'Ngày giao dự kiến: ${DeliveryDateCalculator.formatDeliveryDate(widget.state.estimatedDeliveryDate!)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF10B981),
              ),
            ),
          ],

          SizedBox(height: spacingHeight),
          _buildProductDetailsList(),
        ],
      ),
    );
  }

  String _formatTimeRange(String timeRange) {
    try {
      final parts = timeRange.split('-');
      final startTime = int.parse(parts[0]);
      final endTime = int.parse(parts[1]);

      final formatHour = (int hour) {
        final tempDate = DateTime(2025, 1, 1, hour);
        return DateFormat('hh:mm a').format(tempDate);
      };

      return 'Đến vào ${formatHour(startTime)} - ${formatHour(endTime)}';
    } catch (e) {
      return timeRange;
    }
  }

  String _formatRequirementTime(String requirementHour) {
    try {
      final hour = int.parse(requirementHour);
      final tempDate = DateTime(2025, 1, 1, hour);
      return '(Đặt trước ${DateFormat('hh:mm a').format(tempDate)})';
    } catch (e) {
      return '(Đặt trước ${requirementHour}h)';
    }
  }

  Widget _buildAddressSelectorButton() {
    return GestureDetector(
      onTap: () async {
        final result = await showDialog<String>(
          context: context,
          builder: (BuildContext context) => AddressSelectionPopup(
            groupedAddresses: _groupedAddresses,
            currentAddress: _selectedAddress,
          ),
        );

        if (result != null) {
          setState(() {
            _selectedAddress = result;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0EA5E9).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF0EA5E9), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on, color: Color(0xFF0EA5E9), size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _selectedAddress ?? 'Chọn địa chỉ',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0EA5E9),
                  fontFamily: 'Montserrat',
                ),
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotCard({
    required Map<String, dynamic> option,
    required bool isSelected,
    required bool isAvailable,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth <= 500;

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Container(
        padding: isMobileSmall
            ? const EdgeInsets.all(12)
            : const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: !isAvailable
              ? Colors.grey.shade200
              : isSelected
              ? const Color(0xFFEBF8FF)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: !isAvailable
                ? Colors.transparent
                : isSelected
                ? const Color(0xFFBEE3F8)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: isMobileSmall
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Giao hàng đảm bảo',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isAvailable
                                    ? const Color(0xFF0EA5E9)
                                    : Colors.grey.shade500,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              option['displayRange'] ??
                                  _formatTimeRange(option['timeRange']),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isAvailable
                                    ? Colors.black87
                                    : Colors.grey.shade400,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              _formatRequirementTime(option['requirement']),
                              style: TextStyle(
                                fontSize: 11,
                                color: isAvailable
                                    ? Colors.grey.shade600
                                    : Colors.grey.shade400,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: !isAvailable
                              ? Colors.grey.shade300
                              : isSelected
                              ? const Color(0xFF0EA5E9)
                              : Colors.white,
                          border: Border.all(
                            color: !isAvailable
                                ? Colors.grey.shade300
                                : isSelected
                                ? const Color(0xFF0EA5E9)
                                : const Color.fromARGB(255, 0, 0, 0),
                            width: 1.5,
                          ),
                        ),
                        child: !isAvailable
                            ? Icon(
                                Icons.close,
                                size: 10,
                                color: Colors.grey.shade500,
                              )
                            : isSelected
                            ? const Icon(
                                Icons.check,
                                size: 10,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Giao hàng đảm bảo',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isAvailable
                                ? const Color(0xFF0EA5E9)
                                : Colors.grey.shade500,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          option['displayRange'] ??
                              _formatTimeRange(option['timeRange']),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isAvailable
                                ? Colors.black87
                                : Colors.grey.shade400,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          _formatRequirementTime(option['requirement']),
                          style: TextStyle(
                            fontSize: 12,
                            color: isAvailable
                                ? Colors.grey.shade600
                                : Colors.grey.shade400,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: !isAvailable
                          ? Colors.grey.shade300
                          : isSelected
                          ? const Color(0xFF0EA5E9)
                          : Colors.white,
                      border: Border.all(
                        color: !isAvailable
                            ? Colors.grey.shade300
                            : isSelected
                            ? const Color(0xFF0EA5E9)
                            : const Color.fromARGB(255, 0, 0, 0),
                        width: 1.5,
                      ),
                    ),
                    child: !isAvailable
                        ? Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.grey.shade500,
                          )
                        : isSelected
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                ],
              ),
      ),
    );
  }

  String _formatVietnameseCurrency(double value) {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatCurrency.format(value);
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF0EA5E9).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.local_shipping,
            size: 20,
            color: Color(0xFF0EA5E9),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Giao hàng tận nơi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                  fontFamily: 'Montserrat',
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Chọn thời gian giao hàng phù hợp',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    final dayName = DateFormat('EEE', 'vi_VN').format(_selectedDate);
    final dayDate = DateFormat('M/dd').format(_selectedDate);
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => DeliveryDatePicker(
            selectedDate: _selectedDate,
            onDateSelected: (date) {
              setState(() {
                _selectedDate = date;
              });
            },
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0EA5E9).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF0EA5E9), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$dayName, $dayDate',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0EA5E9),
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF0EA5E9)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsTotal() {
    return Row(
      children: [
        Text(
          '${widget.state.cartItemCount} tổng món hàng',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _formatVietnameseCurrency(widget.state.itemsTotal),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  Widget _buildShippingFeeDetails() {
    final shippingFee = widget.state.pricing.shippingFee;
    final isFree = shippingFee == 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const Text(
          'Phí vận chuyển',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 121, 121, 121),
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(width: 8),
        if (isFree) ...[
          const Icon(Icons.check_circle, size: 16, color: Color(0xFF10B981)),
          const SizedBox(width: 4),
          const Text(
            'Miễn phí',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF10B981),
              fontFamily: 'Montserrat',
            ),
          ),
        ] else ...[
          Text(
            _formatVietnameseCurrency(shippingFee),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
              fontFamily: 'Montserrat',
            ),
          ),
        ],
        if (isFree) ...[
          const SizedBox(width: 8),
          const Text(
            '(< 5km)',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF6B7280),
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDeliveryTimeInfo() {
    final daysOfWeek = [
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ nhật',
      '',
    ];

    final dayOfWeek = _selectedDate.weekday % 7;
    final dayName = daysOfWeek[dayOfWeek == 0 ? 6 : dayOfWeek - 1];

    final formattedTimeRange = _formatTimeRange(
      widget.state.selectedTimeSlot.timeRange,
    );
    final timeRangeOnly = formattedTimeRange.replaceFirst('Đến vào ', '');

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // const Text(
        //   'Nhận hàng vào lúc',
        //   style: TextStyle(
        //     fontSize: 13,
        //     fontWeight: FontWeight.w600,
        //     color: Color.fromARGB(255, 121, 121, 121),
        //   ),
        // ),
        const SizedBox(width: 8),
        Text(
          '$dayName, $timeRangeOnly',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 121, 121, 121),
          ),
        ),
      ],
    );
  }

  Widget _buildProductDetailsList() {
    return ProductDetailsListWidget(cartItems: widget.state.cartItems);
  }

  bool _isSlotAvailable(int requirementHour, DateTime selectedDate) {
    final now = DateTime.now();

    if (selectedDate.day != now.day ||
        selectedDate.month != now.month ||
        selectedDate.year != now.year) {
      return true;
    }

    return now.hour < requirementHour;
  }
}
