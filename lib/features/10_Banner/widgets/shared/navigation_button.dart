// lib/features/10_Banner/widgets/shared/navigation_button.dart
import 'package:flutter/material.dart';

/// Nút điều hướng (trái/phải) - dùng chung cho tất cả layouts
class NavigationButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const NavigationButton({
    Key? key,
    required this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 4,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 48,
          height: 48,
          child: Icon(icon, color: Color(0xFF5D4037), size: 28),
        ),
      ),
    );
  }
}
