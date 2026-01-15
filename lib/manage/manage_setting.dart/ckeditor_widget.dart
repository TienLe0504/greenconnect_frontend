// // ignore_for_file: undefined_prefixed_name
// import 'dart:html' as html;
// import 'dart:ui_web' as ui;
// import 'package:flutter/material.dart';

// class CKEditorWidget extends StatefulWidget {
//   final String? initialData;
//   final Function(String data)? onChanged;
//   final double? height;

//   const CKEditorWidget({
//     super.key,
//     this.initialData,
//     this.onChanged,
//     this.height = 500,
//   });

//   @override
//   State<CKEditorWidget> createState() => _CKEditorWidgetState();
// }

// class _CKEditorWidgetState extends State<CKEditorWidget> {
//   late html.IFrameElement _iframe;
//   static int _viewCounter = 0;

//   @override
//   void initState() {
//     super.initState();

//     _iframe = html.IFrameElement()
//       ..src = 'ckeditor.html'
//       ..style.border = 'none'
//       ..style.width = '100%'
//       ..style.height = '${widget.height}px'
//       ..style.display = 'block';

//     // ✅ Tạo view ID unique để tránh lỗi khi có nhiều editor
//     _viewCounter++;
//     final viewId = 'ckeditor-view-$_viewCounter';

//     ui.platformViewRegistry.registerViewFactory(viewId, (viewId) => _iframe);

//     // ✅ Lắng nghe message từ iframe
//     html.window.onMessage.listen((event) {
//       if (mounted && event.data is String) {
//         widget.onChanged?.call(event.data as String);
//       }
//     });

//     // ✅ Delay để chắc iframe load xong rồi set data
//     _iframe.onLoad.listen((_) {
//       Future.delayed(const Duration(milliseconds: 500), () {
//         if (widget.initialData != null && widget.initialData!.isNotEmpty) {
//           _setEditorData(widget.initialData!);
//         }
//       });
//     });
//   }

//   void _setEditorData(String value) {
//     try {
//       _iframe.contentWindow?.postMessage({
//         "type": "setData",
//         "value": value,
//       }, "*");
//     } catch (e) {
//       print('❌ Error setting editor data: $e');
//     }
//   }

//   void requestData() {
//     try {
//       _iframe.contentWindow?.postMessage("getData", "*");
//     } catch (e) {
//       print('❌ Error requesting data: $e');
//     }
//   }

//   void clearData() {
//     try {
//       _iframe.contentWindow?.postMessage({"type": "clearData"}, "*");
//     } catch (e) {
//       print('❌ Error clearing data: $e');
//     }
//   }

//   void focusEditor() {
//     try {
//       _iframe.contentWindow?.postMessage({"type": "focus"}, "*");
//     } catch (e) {
//       print('❌ Error focusing editor: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return HtmlElementView(viewType: 'ckeditor-view-$_viewCounter');
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }
// }
