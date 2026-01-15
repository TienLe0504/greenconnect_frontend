// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/features/18_payment/widgets/AddressSelectionPopup.dart';
// import 'package:intl/intl.dart';
// import '../cubit/payment_cubit.dart';
// import '../cubit/payment_state.dart';
// import 'delivery_date_picker.dart';
// import 'product_details_card.dart';

// class DeliveryTimeSection extends StatefulWidget {
//   final PaymentLoaded state;

//   const DeliveryTimeSection({Key? key, required this.state}) : super(key: key);

//   @override
//   State<DeliveryTimeSection> createState() => _DeliveryTimeSectionState();
// }

// class _DeliveryTimeSectionState extends State<DeliveryTimeSection> {
//   late DateTime _selectedDate;

//   final Map<String, List<String>> _groupedAddresses = {
//     'Đông Nam Bộ': [
//       'Nam 102, đường 41, P. Tân Hưng, Quận 7, TP. Hồ Chí Minh',
//       'Chung cư Sunrise City, 27 Nguyễn Hữu Thọ, P. Tân Hưng, Quận 7, TP. Hồ Chí Minh',
//       '35 Lê Thánh Tôn, P. Bến Nghé, Quận 1, TP. Hồ Chí Minh',
//     ],
//     'Tây Nam Bộ': [
//       '130 Nguyễn Văn Cừ, P. An Khánh, Quận Ninh Kiều, Cần Thơ',
//       'Vincom Hùng Vương, 2 Hùng Vương, P. Thới Bình, Quận Ninh Kiều, Cần Thơ',
//     ],
//   };

//   String? _selectedAddress;

//   @override
//   void initState() {
//     super.initState();
//     _selectedDate = DateTime.now();
//     if (_groupedAddresses.isNotEmpty &&
//         _groupedAddresses.values.first.isNotEmpty) {
//       _selectedAddress = _groupedAddresses.values.first.first;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final List<Map<String, dynamic>> deliveryOptions = [
//       {'id': 'slot_1', 'timeRange': '9h - 12h', 'requirement': 'Đặt trước 8h'},
//       {
//         'id': 'slot_2',
//         'timeRange': '14h - 15h',
//         'requirement': 'Đặt trước 13h',
//       },
//       {
//         'id': 'slot_3',
//         'timeRange': '19h - 22h',
//         'requirement': 'Đặt trước 17h',
//       },
//     ];

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200, width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader(),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Flexible(child: _buildAddressSelectorButton()),
//               const SizedBox(width: 12),
//               _buildDateSelector(),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildItemsTotal(),
//           const SizedBox(height: 16),
//           GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               // ✅ Tăng tỉ lệ để card thấp hơn và gọn hơn
//               childAspectRatio: 2.2,
//               crossAxisSpacing: 12,
//               mainAxisSpacing: 12,
//             ),
//             itemCount: deliveryOptions.length,
//             itemBuilder: (context, index) {
//               final option = deliveryOptions[index];
//               final isSelected =
//                   widget.state.selectedTimeSlot.id == option['id'];
//               return _buildTimeSlotCard(
//                 option: option,
//                 isSelected: isSelected,
//                 onTap: () =>
//                     context.read<PaymentCubit>().selectTimeSlot(option['id']),
//               );
//             },
//           ),
//           const SizedBox(height: 16),
//           _buildShippingFeeDetails(),
//           const SizedBox(height: 16),
//           _buildProductDetailsList(),
//         ],
//       ),
//     );
//   }

//   Widget _buildAddressSelectorButton() {
//     return GestureDetector(
//       onTap: () async {
//         final result = await showDialog<String>(
//           context: context,
//           builder: (BuildContext context) => AddressSelectionPopup(
//             groupedAddresses: _groupedAddresses,
//             currentAddress: _selectedAddress,
//           ),
//         );

//         if (result != null) {
//           setState(() {
//             _selectedAddress = result;
//           });
//         }
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: const Color(0xFF0EA5E9).withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: const Color(0xFF0EA5E9), width: 1.5),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.location_on, color: Color(0xFF0EA5E9), size: 18),
//             const SizedBox(width: 6),
//             Flexible(
//               child: Text(
//                 _selectedAddress ?? 'Chọn địa chỉ',
//                 style: const TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF0EA5E9),
//                 ),
//                 overflow: TextOverflow.ellipsis,
//                 softWrap: false,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ✅ WIDGET CARD ĐÃ ĐƯỢC THIẾT KẾ LẠI HOÀN TOÀN
//   Widget _buildTimeSlotCard({
//     required Map<String, dynamic> option,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     final Color selectedColor = const Color(0xFF0EA5E9);
//     final Color unselectedTextColor = Colors.grey.shade800;
//     final Color unselectedSubtitleColor = Colors.grey.shade600;

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? selectedColor.withOpacity(0.1)
//               : Colors.grey.shade100,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: isSelected ? selectedColor : Colors.transparent,
//             width: 1.5,
//           ),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min, // Giúp Column co lại
//                 children: [
//                   Text(
//                     'Giao hàng',
//                     style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: isSelected ? selectedColor : unselectedTextColor,
//                     ),
//                   ),
//                   const SizedBox(height: 2), // Khoảng cách nhỏ
//                   Text(
//                     option['timeRange'],
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: isSelected ? selectedColor : unselectedTextColor,
//                     ),
//                   ),
//                   const SizedBox(height: 2), // Khoảng cách nhỏ
//                   Text(
//                     '(${option['requirement']})',
//                     style: TextStyle(
//                       fontSize: 11,
//                       color: isSelected
//                           ? selectedColor.withOpacity(0.8)
//                           : unselectedSubtitleColor,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               width: 20,
//               height: 20,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: isSelected ? selectedColor : Colors.white,
//                 border: Border.all(
//                   color: isSelected ? selectedColor : Colors.black,
//                   width: 1.5,
//                 ),
//               ),
//               child: isSelected
//                   ? const Icon(Icons.check, size: 12, color: Colors.white)
//                   : null,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatVietnameseCurrency(double value) {
//     final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
//     return formatCurrency.format(value);
//   }

//   Widget _buildSectionHeader() {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             color: const Color(0xFF0EA5E9).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: const Icon(
//             Icons.local_shipping,
//             size: 20,
//             color: Color(0xFF0EA5E9),
//           ),
//         ),
//         const SizedBox(width: 12),
//         const Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Giao hàng tận nơi',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF1F2937),
//                 ),
//               ),
//               SizedBox(height: 2),
//               Text(
//                 'Chọn thời gian giao hàng phù hợp',
//                 style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDateSelector() {
//     final dayName = DateFormat('EEE', 'vi_VN').format(_selectedDate);
//     final dayDate = DateFormat('M/dd').format(_selectedDate);
//     return GestureDetector(
//       onTap: () {
//         showDialog(
//           context: context,
//           builder: (context) => DeliveryDatePicker(
//             selectedDate: _selectedDate,
//             onDateSelected: (date) {
//               setState(() {
//                 _selectedDate = date;
//               });
//             },
//           ),
//         );
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: const Color(0xFF0EA5E9).withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: const Color(0xFF0EA5E9), width: 1.5),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               '$dayName, $dayDate',
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: Color(0xFF0EA5E9),
//               ),
//             ),
//             const SizedBox(width: 6),
//             const Icon(Icons.chevron_right, size: 18, color: Color(0xFF0EA5E9)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildItemsTotal() {
//     return Row(
//       children: [
//         Text(
//           '${widget.state.cartItemCount} tổng món hàng',
//           style: const TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w500,
//             color: Color(0xFF6B7280),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Text(
//           _formatVietnameseCurrency(widget.state.itemsTotal),
//           style: const TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.w700,
//             color: Color(0xFF1F2937),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildShippingFeeDetails() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         const Text(
//           'Phí vận chuyển',
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF1F2937),
//           ),
//         ),
//         Text(
//           _formatVietnameseCurrency(widget.state.pricing.shippingFee),
//           style: const TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w700,
//             color: Color(0xFF1F2937),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildProductDetailsList() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Chi tiết sản phẩm',
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF1F2937),
//           ),
//         ),
//         const SizedBox(height: 8),
//         ConstrainedBox(
//           constraints: const BoxConstraints(maxHeight: 300),
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 ProductDetailsCard(
//                   productName: 'Sa Tế Tôm Cholimex 5.99 oz',
//                   productImage: 'assets/images/product1.png',
//                   quantity: 2,
//                   pricePerUnit: 1.99,
//                   totalPrice: 3.98,
//                 ),
//                 const SizedBox(height: 8),
//                 ProductDetailsCard(
//                   productName: 'Chả Cá Thác Lác Vietkane, Đông Lạnh 1lb',
//                   productImage: 'assets/images/product2.png',
//                   quantity: 1,
//                   pricePerUnit: 15.99,
//                   totalPrice: 15.99,
//                 ),
//                 const SizedBox(height: 8),
//                 ProductDetailsCard(
//                   productName: 'Limited-edition tote bag 1 túi cải',
//                   productImage: 'assets/images/product3.png',
//                   quantity: 1,
//                   pricePerUnit: 0.00,
//                   totalPrice: 0.00,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
