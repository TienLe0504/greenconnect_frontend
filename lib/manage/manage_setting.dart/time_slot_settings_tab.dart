// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:green_connect/manage/common/admin_colors.dart';
// import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';

// class TimeSlotSettingsTab extends StatefulWidget {
//   final List<ShippingTimeSlot> timeSlots;
//   final VoidCallback onDataChanged;

//   const TimeSlotSettingsTab({
//     Key? key,
//     required this.timeSlots,
//     required this.onDataChanged,
//   }) : super(key: key);

//   @override
//   State<TimeSlotSettingsTab> createState() => _TimeSlotSettingsTabState();
// }

// class _TimeSlotSettingsTabState extends State<TimeSlotSettingsTab> {
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         _buildCard(
//           title: 'Khung giờ Giao hàng',
//           child: Column(
//             children: [
//               ...widget.timeSlots.map((slot) {
//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: AdminColors.border),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               slot.serviceName,
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w600,
//                                 color: AdminColors.textPrimary,
//                               ),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               '${slot.startTime.format(context)} - ${slot.endTime.format(context)}',
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 12,
//                                 color: AdminColors.textSecondary,
//                               ),
//                             ),
//                             const SizedBox(height: 1),
//                             Text(
//                               'Cutoff: ${slot.cutoffTime.format(context)}',
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 12,
//                                 color: Colors.orange,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Edit button
//                       SizedBox(
//                         width: 36,
//                         child: IconButton(
//                           icon: Icon(
//                             Icons.edit,
//                             size: 14,
//                             color: AdminColors.primary,
//                           ),
//                           onPressed: () {
//                             _showTimeSlotDialog(slot);
//                           },
//                           splashRadius: 16,
//                           padding: EdgeInsets.zero,
//                         ),
//                       ),
//                       // Toggle active
//                       Transform.scale(
//                         scale: 0.75,
//                         child: Switch(
//                           value: slot.isActive,
//                           onChanged: (value) {
//                             _toggleTimeSlotActive(slot);
//                           },
//                           activeColor: AdminColors.success,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }),
//               const SizedBox(height: 12),

//               // Nút thêm khung giờ mới - Center
//               Center(
//                 child: SizedBox(
//                   width: 200,
//                   child: OutlinedButton.icon(
//                     onPressed: () {
//                       _showTimeSlotDialog();
//                     },
//                     icon: Icon(Icons.add, size: 14),
//                     label: Text(
//                       'Thêm khung giờ mới',
//                       style: GoogleFonts.montserrat(fontSize: 11),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCard({required String title, required Widget child}) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 24),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AdminColors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AdminColors.border),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: GoogleFonts.montserrat(
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//               color: AdminColors.textPrimary,
//             ),
//           ),
//           const SizedBox(height: 16),
//           child,
//         ],
//       ),
//     );
//   }

//   /// Dialog thêm/sửa khung giờ giao hàng
//   /// Khi thêm: Tạo ShippingTimeSlot mới
//   /// Khi sửa: Load dữ liệu hiện tại và cho phép cập nhật
//   Future<void> _showTimeSlotDialog([ShippingTimeSlot? slotToEdit]) async {
//     final serviceNameController = TextEditingController(
//       text: slotToEdit?.serviceName ?? '',
//     );

//     TimeOfDay startTime = slotToEdit?.startTime ?? TimeOfDay.now();
//     TimeOfDay endTime = slotToEdit?.endTime ?? TimeOfDay.now();
//     TimeOfDay cutoffTime = slotToEdit?.cutoffTime ?? TimeOfDay.now();

//     await showDialog<bool>(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setStateDialog) => AlertDialog(
//           backgroundColor: Colors.white,
//           title: Text(
//             slotToEdit == null ? 'Thêm khung giờ mới' : 'Sửa khung giờ',
//             style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Tên dịch vụ
//                 TextField(
//                   controller: serviceNameController,
//                   decoration: InputDecoration(
//                     labelText: 'Tên dịch vụ',
//                     hintText: 'vd: Giao hàng sáng, Giao hàng chiều',
//                     labelStyle: GoogleFonts.montserrat(
//                       color: AdminColors.textSecondary,
//                       fontSize: 12,
//                     ),
//                     hintStyle: GoogleFonts.montserrat(
//                       color: AdminColors.textHint,
//                       fontSize: 12,
//                     ),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: const BorderSide(color: AdminColors.border),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: const BorderSide(color: AdminColors.border),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: const BorderSide(
//                         color: AdminColors.primary,
//                         width: 2,
//                       ),
//                     ),
//                   ),
//                   style: GoogleFonts.montserrat(fontSize: 12),
//                 ),
//                 const SizedBox(height: 12),

//                 // Giờ bắt đầu
//                 GestureDetector(
//                   onTap: () async {
//                     final picked = await showTimePicker(
//                       context: context,
//                       initialTime: startTime,
//                       builder: (context, child) {
//                         return Theme(
//                           data: Theme.of(
//                             context,
//                           ).copyWith(dialogBackgroundColor: Colors.white),
//                           child: child!,
//                         );
//                       },
//                     );
//                     if (picked != null) {
//                       setStateDialog(() {
//                         startTime = picked;
//                       });
//                     }
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: AdminColors.border),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Giờ bắt đầu',
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 11,
//                                 color: AdminColors.textSecondary,
//                               ),
//                             ),
//                             Text(
//                               startTime.format(context),
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                         Icon(
//                           Icons.schedule,
//                           size: 18,
//                           color: AdminColors.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),

//                 // Giờ kết thúc
//                 GestureDetector(
//                   onTap: () async {
//                     final picked = await showTimePicker(
//                       context: context,
//                       initialTime: endTime,
//                       builder: (context, child) {
//                         return Theme(
//                           data: Theme.of(
//                             context,
//                           ).copyWith(dialogBackgroundColor: Colors.white),
//                           child: child!,
//                         );
//                       },
//                     );
//                     if (picked != null) {
//                       setStateDialog(() {
//                         endTime = picked;
//                       });
//                     }
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: AdminColors.border),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Giờ kết thúc',
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 11,
//                                 color: AdminColors.textSecondary,
//                               ),
//                             ),
//                             Text(
//                               endTime.format(context),
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                         Icon(
//                           Icons.schedule,
//                           size: 18,
//                           color: AdminColors.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),

//                 // Giờ cutoff
//                 GestureDetector(
//                   onTap: () async {
//                     final picked = await showTimePicker(
//                       context: context,
//                       initialTime: cutoffTime,
//                       builder: (context, child) {
//                         return Theme(
//                           data: Theme.of(
//                             context,
//                           ).copyWith(dialogBackgroundColor: Colors.white),
//                           child: child!,
//                         );
//                       },
//                     );
//                     if (picked != null) {
//                       setStateDialog(() {
//                         cutoffTime = picked;
//                       });
//                     }
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: AdminColors.border),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Cutoff time',
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 11,
//                                 color: AdminColors.textSecondary,
//                               ),
//                             ),
//                             Text(
//                               cutoffTime.format(context),
//                               style: GoogleFonts.montserrat(
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                         Icon(
//                           Icons.schedule,
//                           size: 18,
//                           color: AdminColors.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Hủy', style: GoogleFonts.montserrat()),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 final serviceName = serviceNameController.text.trim();

//                 if (serviceName.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Vui lòng nhập tên dịch vụ')),
//                   );
//                   return;
//                 }

//                 if (slotToEdit == null) {
//                   // Thêm mới
//                   final newSlot = ShippingTimeSlot(
//                     id: DateTime.now().toString(),
//                     slug: serviceName.toLowerCase().replaceAll(' ', '-'),
//                     serviceName: serviceName,
//                     startTime: startTime,
//                     endTime: endTime,
//                     cutoffTime: cutoffTime,
//                     isActive: true,
//                   );
//                   widget.timeSlots.add(newSlot);
//                 } else {
//                   // Cập nhật
//                   slotToEdit.serviceName = serviceName;
//                   slotToEdit.startTime = startTime;
//                   slotToEdit.endTime = endTime;
//                   slotToEdit.cutoffTime = cutoffTime;
//                 }

//                 widget.onDataChanged();
//                 Navigator.pop(context, true);
//               },
//               child: Text(
//                 slotToEdit == null ? 'Thêm' : 'Lưu',
//                 style: GoogleFonts.montserrat(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );

//     serviceNameController.dispose();
//   }

//   /// Toggle Active/Inactive cho TimeSlot
//   void _toggleTimeSlotActive(ShippingTimeSlot timeSlot) {
//     timeSlot.isActive = !timeSlot.isActive;
//     widget.onDataChanged();
//     setState(() {});
//   }
// }
