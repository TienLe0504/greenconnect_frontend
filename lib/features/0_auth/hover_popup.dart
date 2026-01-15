// lib/widgets/header/hover_popup.dart
import 'dart:async';
import 'package:flutter/material.dart';

class HoverPopup extends StatefulWidget {
  final Widget child;
  final Widget popup;
  final double offsetX; // Dời sang phải
  final double offsetY; // Dời xuống

  const HoverPopup({
    super.key,
    required this.child,
    required this.popup,
    this.offsetX = 0,
    this.offsetY = 8,
  });

  @override
  State<HoverPopup> createState() => _HoverPopupState();
}

class _HoverPopupState extends State<HoverPopup> {
  final GlobalKey _key = GlobalKey();
  OverlayEntry? _overlayEntry;
  Timer? _hideTimer;

  // Hủy timer khi widget bị hủy
  @override
  void dispose() {
    _hideTimer?.cancel();
    _overlayEntry?.remove();
    super.dispose();
  }

  void _showPopup() {
    // Hủy bất kỳ timer ẩn nào đang chờ
    _hideTimer?.cancel();

    // Nếu popup đã hiện, không làm gì cả
    if (_overlayEntry != null) return;

    final overlay = Overlay.of(context);
    final renderBox = _key.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: offset.dx - 150 + (size.width / 2) + widget.offsetX,
          top: offset.dy + size.height + widget.offsetY,
          child: MouseRegion(
            // KHI CHUỘT DI VÀO POPUP
            onEnter: (_) {
              // Hủy timer ẩn đi, để popup tiếp tục hiện
              _hideTimer?.cancel();
            },
            // KHI CHUỘT RỜI KHỎI POPUP
            onExit: (_) {
              // Bắt đầu đếm ngược để ẩn popup
              _startHideTimer();
            },
            child: widget.popup,
          ),
        );
      },
    );

    overlay.insert(_overlayEntry!);
  }

  // Bắt đầu đếm ngược để ẩn popup
  void _startHideTimer() {
    // Hủy timer cũ nếu có
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 200), () {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _showPopup(),
      onExit: (_) => _startHideTimer(), // Khi rời khỏi nút, bắt đầu đếm ngược
      child: Container(key: _key, child: widget.child),
    );
  }
}
