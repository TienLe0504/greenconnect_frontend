// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:green_connect/manage/common/admin_colors.dart';

// /// Rich Text Editor đơn giản cho Flutter Web
// /// Hỗ trợ paste nội dung từ trang báo (giữ định dạng text)
// class SimpleRichTextEditor extends StatefulWidget {
//   final String initialContent;
//   final Function(String)? onContentChanged;
//   final double height;

//   const SimpleRichTextEditor({
//     Key? key,
//     this.initialContent = '',
//     this.onContentChanged,
//     this.height = 500,
//   }) : super(key: key);

//   @override
//   State<SimpleRichTextEditor> createState() => _SimpleRichTextEditorState();
// }

// class _SimpleRichTextEditorState extends State<SimpleRichTextEditor> {
//   late TextEditingController _controller;
//   final FocusNode _focusNode = FocusNode();

//   // Text formatting states
//   bool _isBold = false;
//   bool _isItalic = false;
//   bool _isUnderline = false;
//   TextAlign _textAlign = TextAlign.left;
//   double _fontSize = 14;

//   @override
//   void initState() {
//     super.initState();
//     _controller = TextEditingController(text: widget.initialContent);
//     _controller.addListener(_onTextChanged);
//   }

//   void _onTextChanged() {
//     widget.onContentChanged?.call(_controller.text);
//   }

//   @override
//   void dispose() {
//     _controller.removeListener(_onTextChanged);
//     _controller.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }

//   void _insertText(String prefix, String suffix) {
//     final text = _controller.text;
//     final selection = _controller.selection;

//     if (!selection.isValid) {
//       // Nếu không có selection, chỉ thêm vào cuối
//       _controller.text = text + prefix + suffix;
//       return;
//     }

//     final selectedText = text.substring(selection.start, selection.end);
//     final newText =
//         text.substring(0, selection.start) +
//         prefix +
//         selectedText +
//         suffix +
//         text.substring(selection.end);

//     _controller.value = TextEditingValue(
//       text: newText,
//       selection: TextSelection.collapsed(
//         offset: selection.start + prefix.length + selectedText.length,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: widget.height,
//       decoration: BoxDecoration(
//         border: Border.all(color: AdminColors.border),
//         borderRadius: BorderRadius.circular(8),
//         color: Colors.white,
//       ),
//       child: Column(
//         children: [
//           // Toolbar
//           _buildToolbar(),

//           const Divider(height: 1),

//           // Editor Area
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: TextField(
//                 controller: _controller,
//                 focusNode: _focusNode,
//                 maxLines: null,
//                 expands: true,
//                 textAlign: _textAlign,
//                 style: GoogleFonts.montserrat(
//                   fontSize: _fontSize,
//                   fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
//                   fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
//                   decoration: _isUnderline
//                       ? TextDecoration.underline
//                       : TextDecoration.none,
//                   color: AdminColors.textPrimary,
//                 ),
//                 decoration: InputDecoration(
//                   hintText:
//                       'Nhập hoặc paste nội dung tại đây...\n\n'
//                       'Bạn có thể paste nội dung từ trang báo trực tiếp!\n'
//                       'Văn bản sẽ được giữ nguyên.',
//                   hintStyle: GoogleFonts.montserrat(
//                     fontSize: 14,
//                     color: Colors.grey[400],
//                   ),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.zero,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildToolbar() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//       decoration: BoxDecoration(color: Colors.grey[100]),
//       child: Wrap(
//         spacing: 4,
//         runSpacing: 4,
//         children: [
//           // Bold
//           _buildToolButton(
//             icon: Icons.format_bold,
//             isActive: _isBold,
//             onPressed: () {
//               setState(() {
//                 _isBold = !_isBold;
//               });
//             },
//             tooltip: 'Bold',
//           ),

//           // Italic
//           _buildToolButton(
//             icon: Icons.format_italic,
//             isActive: _isItalic,
//             onPressed: () {
//               setState(() {
//                 _isItalic = !_isItalic;
//               });
//             },
//             tooltip: 'Italic',
//           ),

//           // Underline
//           _buildToolButton(
//             icon: Icons.format_underlined,
//             isActive: _isUnderline,
//             onPressed: () {
//               setState(() {
//                 _isUnderline = !_isUnderline;
//               });
//             },
//             tooltip: 'Underline',
//           ),

//           const SizedBox(width: 8),
//           Container(width: 1, height: 32, color: Colors.grey[300]),
//           const SizedBox(width: 8),

//           // Align Left
//           _buildToolButton(
//             icon: Icons.format_align_left,
//             isActive: _textAlign == TextAlign.left,
//             onPressed: () {
//               setState(() {
//                 _textAlign = TextAlign.left;
//               });
//             },
//             tooltip: 'Align Left',
//           ),

//           // Align Center
//           _buildToolButton(
//             icon: Icons.format_align_center,
//             isActive: _textAlign == TextAlign.center,
//             onPressed: () {
//               setState(() {
//                 _textAlign = TextAlign.center;
//               });
//             },
//             tooltip: 'Align Center',
//           ),

//           // Align Right
//           _buildToolButton(
//             icon: Icons.format_align_right,
//             isActive: _textAlign == TextAlign.right,
//             onPressed: () {
//               setState(() {
//                 _textAlign = TextAlign.right;
//               });
//             },
//             tooltip: 'Align Right',
//           ),

//           const SizedBox(width: 8),
//           Container(width: 1, height: 32, color: Colors.grey[300]),
//           const SizedBox(width: 8),

//           // Font Size Dropdown
//           _buildFontSizeDropdown(),

//           const SizedBox(width: 8),
//           Container(width: 1, height: 32, color: Colors.grey[300]),
//           const SizedBox(width: 8),

//           // Heading 1
//           _buildToolButton(
//             label: 'H1',
//             onPressed: () => _insertText('\n# ', '\n'),
//             tooltip: 'Heading 1',
//           ),

//           // Heading 2
//           _buildToolButton(
//             label: 'H2',
//             onPressed: () => _insertText('\n## ', '\n'),
//             tooltip: 'Heading 2',
//           ),

//           // Heading 3
//           _buildToolButton(
//             label: 'H3',
//             onPressed: () => _insertText('\n### ', '\n'),
//             tooltip: 'Heading 3',
//           ),

//           const SizedBox(width: 8),
//           Container(width: 1, height: 32, color: Colors.grey[300]),
//           const SizedBox(width: 8),

//           // Bullet List
//           _buildToolButton(
//             icon: Icons.format_list_bulleted,
//             onPressed: () => _insertText('\n• ', ''),
//             tooltip: 'Bullet List',
//           ),

//           // Numbered List
//           _buildToolButton(
//             icon: Icons.format_list_numbered,
//             onPressed: () => _insertText('\n1. ', ''),
//             tooltip: 'Numbered List',
//           ),

//           // Quote
//           _buildToolButton(
//             icon: Icons.format_quote,
//             onPressed: () => _insertText('\n> ', ''),
//             tooltip: 'Quote',
//           ),

//           const SizedBox(width: 8),
//           Container(width: 1, height: 32, color: Colors.grey[300]),
//           const SizedBox(width: 8),

//           // Link
//           _buildToolButton(
//             icon: Icons.link,
//             onPressed: () => _insertText('[', '](url)'),
//             tooltip: 'Insert Link',
//           ),

//           // Clear Format
//           _buildToolButton(
//             icon: Icons.format_clear,
//             onPressed: () {
//               setState(() {
//                 _isBold = false;
//                 _isItalic = false;
//                 _isUnderline = false;
//                 _textAlign = TextAlign.left;
//                 _fontSize = 14;
//               });
//             },
//             tooltip: 'Clear Format',
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildToolButton({
//     IconData? icon,
//     String? label,
//     required VoidCallback onPressed,
//     bool isActive = false,
//     required String tooltip,
//   }) {
//     return Tooltip(
//       message: tooltip,
//       child: Material(
//         color: isActive
//             ? AdminColors.primary.withOpacity(0.1)
//             : Colors.transparent,
//         borderRadius: BorderRadius.circular(4),
//         child: InkWell(
//           onTap: onPressed,
//           borderRadius: BorderRadius.circular(4),
//           child: Container(
//             width: 36,
//             height: 36,
//             alignment: Alignment.center,
//             child: icon != null
//                 ? Icon(
//                     icon,
//                     size: 20,
//                     color: isActive
//                         ? AdminColors.primary
//                         : AdminColors.textSecondary,
//                   )
//                 : Text(
//                     label!,
//                     style: GoogleFonts.montserrat(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: isActive
//                           ? AdminColors.primary
//                           : AdminColors.textSecondary,
//                     ),
//                   ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildFontSizeDropdown() {
//     return Container(
//       height: 36,
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey[300]!),
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<double>(
//           value: _fontSize,
//           isDense: true,
//           items: [10, 12, 14, 16, 18, 20, 24, 28, 32]
//               .map(
//                 (size) => DropdownMenuItem(
//                   value: size.toDouble(),
//                   child: Text(
//                     '$size',
//                     style: GoogleFonts.montserrat(fontSize: 12),
//                   ),
//                 ),
//               )
//               .toList(),
//           onChanged: (value) {
//             if (value != null) {
//               setState(() {
//                 _fontSize = value;
//               });
//             }
//           },
//         ),
//       ),
//     );
//   }

//   String getContent() {
//     return _controller.text;
//   }
// }
