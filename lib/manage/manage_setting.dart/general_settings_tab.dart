// // lib/manage/settings/tabs/general_settings_tab.dart

// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:green_connect/manage/common/admin_colors.dart';
// import 'package:flutter_quill/flutter_quill.dart'; // Import Quill
// import 'package:image_picker/image_picker.dart';
// import 'dart:convert'; // Để xử lý JSON (Delta)

// class GeneralSettingsTab extends StatefulWidget {
//   final VoidCallback? onDataChanged;

//   const GeneralSettingsTab({Key? key, this.onDataChanged}) : super(key: key);

//   @override
//   State<GeneralSettingsTab> createState() => _GeneralSettingsTabState();
// }

// class _GeneralSettingsTabState extends State<GeneralSettingsTab> {
//   // *** SỬ DỤNG CONTROLLER CỦA QUILL ***
//   late QuillController _controller;
//   bool _isLoading = true;
//   bool _isSaving = false;
//   final ImagePicker _picker = ImagePicker();

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialContent();
//   }

//   // Tải nội dung ban đầu (từ BLoC/API)
//   void _loadInitialContent() {
//     setState(() => _isLoading = true);

//     // ---- GIẢ LẬP TẢI DỮ LIỆU TỪ DATABASE ----
//     final String jsonDeltaFromDB = jsonEncode([
//       {
//         'insert': 'Chào mừng bạn đến với Green Connect\n',
//         'attributes': {'header': 2},
//       },
//       {'insert': 'Đây là phần nội dung chính của cửa hàng.\n'},
//       {'insert': 'Bạn có thể chỉnh sửa '},
//       {
//         'insert': 'màu sắc',
//         'attributes': {'color': '#e03131'},
//       },
//       {'insert': ', '},
//       {
//         'insert': 'font chữ',
//         'attributes': {'bold': true},
//       },
//       {'insert': ', và '},
//       {
//         'insert': 'căn lề',
//         'attributes': {'italic': true},
//       },
//       {'insert': ' tại đây!\n'},
//       {
//         'insert': '\n',
//         'attributes': {'align': 'center'},
//       },
//       {
//         'insert': {
//           'image': 'https://via.placeholder.com/600x300.png?text=Ảnh+mẫu',
//         },
//       },
//       {'insert': '\n'},
//     ]);
//     // ----------------------------------------

//     // Giải mã JSON (Delta) và khởi tạo controller
//     try {
//       final doc = Document.fromJson(jsonDecode(jsonDeltaFromDB));
//       _controller = QuillController(
//         document: doc,
//         selection: const TextSelection.collapsed(offset: 0),
//       );
//     } catch (e) {
//       // Nếu JSON lỗi, tạo document rỗng
//       _controller = QuillController.basic();
//     }

//     setState(() {
//       _isLoading = false;
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _saveSettings() async {
//     setState(() => _isSaving = true);

//     try {
//       // *** LẤY DỮ LIỆU DELTA (JSON) TỪ QUILL ***
//       final jsonDelta = jsonEncode(_controller.document.toDelta().toJson());

//       // (Đây là nơi bạn gọi BLoC/Cubit để lưu chuỗi JSON này)
//       print('--- SAVING DELTA (JSON) CONTENT ---');
//       print(jsonDelta); // Bạn sẽ lưu chuỗi này vào CSDL
//       print('-----------------------------------');

//       widget.onDataChanged?.call();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ Lưu cài đặt thành công!'),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error saving: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('❌ Lỗi khi lưu: $e'),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isSaving = false);
//       }
//     }
//   }

//   // === XỬ LÝ UPLOAD ẢNH ===
//   Future<void> _insertImage() async {
//     try {
//       final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
//       if (image == null) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('Đang tải ảnh lên...'),
//           backgroundColor: AdminColors.info,
//         ),
//       );

//       // Giả lập upload và lấy URL
//       final String imageUrl =
//           'https://picsum.photos/seed/${image.name}/400/300';

//       final int index = _controller.selection.baseOffset;
//       _controller.document.insert(index, BlockEmbed.image(imageUrl));

//       if (mounted) {
//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ Chèn ảnh thành công!'),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error inserting image: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     // File này là 1 Tab, nên nó đã nằm trong SingleChildScrollView của settings_screen.dart
//     // Chúng ta chỉ cần trả về Column
//     return Column(
//       children: [
//         _buildCard(
//           title: 'Thông Tin Cửa Hàng (Trang "Về Chúng Tôi")',
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Thông báo hướng dẫn
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.blue.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.blue.shade200),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.info_outline, color: Colors.blue.shade700),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Sử dụng thanh công cụ bên dưới để định dạng văn bản. '
//                             'Để chèn ảnh, hãy nhấn nút hình ảnh và chọn ảnh từ máy của bạn.',
//                             style: GoogleFonts.montserrat(
//                               fontSize: 11,
//                               color: Colors.blue.shade700,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // *** QUILL EDITOR WIDGET ***
//               Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(color: AdminColors.border),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   children: [
//                     // 1. Thanh công cụ (Toolbar)
//                     Container(
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: const BorderRadius.only(
//                           topLeft: Radius.circular(8),
//                           topRight: Radius.circular(8),
//                         ),
//                       ),
//                       child: SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: Row(
//                           children: [
//                             QuillSimpleToolbar(
//                               controller: _controller,
//                               config: const QuillSimpleToolbarConfig(
//                                 showAlignmentButtons: true,
//                                 showColorButton: true,
//                                 showBackgroundColorButton: true,
//                                 showFontFamily: true,
//                                 showFontSize: true,
//                               ),
//                             ),
//                             // Nút chèn ảnh custom
//                             Container(
//                               margin: const EdgeInsets.symmetric(horizontal: 4),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(4),
//                               ),
//                               child: Tooltip(
//                                 message: 'Chèn ảnh',
//                                 child: Material(
//                                   color: Colors.transparent,
//                                   child: InkWell(
//                                     onTap: _insertImage,
//                                     child: Padding(
//                                       padding: const EdgeInsets.all(8.0),
//                                       child: Icon(
//                                         Icons.image,
//                                         size: 18,
//                                         color: Colors.grey[700],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const Divider(height: 1, thickness: 1),

//                     // 2. Vùng soạn thảo (Editor)
//                     SizedBox(
//                       height: 400,
//                       child: Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: const BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.only(
//                             bottomLeft: Radius.circular(8),
//                             bottomRight: Radius.circular(8),
//                           ),
//                         ),
//                         child: QuillEditor.basic(
//                           controller: _controller,
//                           config: const QuillEditorConfig(),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // *** KẾT THÚC QUILL WIDGET ***
//               const SizedBox(height: 24),

//               // Nút Lưu
//               Center(
//                 child: ElevatedButton.icon(
//                   onPressed: _isSaving ? null : _saveSettings,
//                   icon: _isSaving
//                       ? const SizedBox(
//                           width: 16,
//                           height: 16,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               Colors.white,
//                             ),
//                           ),
//                         )
//                       : const Icon(Icons.save),
//                   label: Text(
//                     _isSaving ? 'Đang lưu...' : 'Lưu Cài Đặt',
//                     style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AdminColors.success,
//                     disabledBackgroundColor: AdminColors.success.withOpacity(
//                       0.6,
//                     ),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 48,
//                       vertical: 16,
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
// }
