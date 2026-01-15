// lib/features/10_Banner/widgets/flash_sale_countdown.dart

import 'dart:async';
import 'package:flutter/material.dart';

/// Widget hiển thị đếm ngược thời gian Flash Sale
/// Hiển thị giờ : phút : giây với background đỏ
class FlashSaleCountdown extends StatefulWidget {
  final Duration duration; // Thời gian đếm ngược (ví dụ: Duration(hours: 2))
  final VoidCallback? onFinished; // Callback khi hết giờ

  const FlashSaleCountdown({Key? key, required this.duration, this.onFinished})
    : super(key: key);

  @override
  State<FlashSaleCountdown> createState() => _FlashSaleCountdownState();
}

class _FlashSaleCountdownState extends State<FlashSaleCountdown> {
  late Timer _timer;
  late Duration _remainingTime;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.duration;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        setState(() {
          _remainingTime = Duration(seconds: _remainingTime.inSeconds - 1);
        });
      } else {
        _timer.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hours = _remainingTime.inHours.toString().padLeft(2, '0');
    final minutes = (_remainingTime.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remainingTime.inSeconds % 60).toString().padLeft(2, '0');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TimeBox(value: hours),
        const _TimeSeparator(),
        _TimeBox(value: minutes),
        const _TimeSeparator(),
        _TimeBox(value: seconds),
      ],
    );
  }
}

/// Widget hiển thị một ô thời gian (giờ/phút/giây)
class _TimeBox extends StatelessWidget {
  final String value;

  const _TimeBox({required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFF4444), // Màu đỏ
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace', // Font số đẹp hơn
        ),
      ),
    );
  }
}

/// Widget dấu hai chấm giữa các ô thời gian
class _TimeSeparator extends StatelessWidget {
  const _TimeSeparator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFFFF4444),
        ),
      ),
    );
  }
}
