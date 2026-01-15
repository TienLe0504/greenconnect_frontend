// lib/features/13_account/Profile/widgets/setting_section_card.dart
import 'package:flutter/material.dart';

class SettingSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String actionText;
  final VoidCallback? onTap;

  const SettingSectionCard({
    Key? key,
    required this.icon,
    required this.title,
    this.actionText = 'Xem thêm',
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Icon với background
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F3FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 24, color: const Color(0xFF5B73C4)),
            ),

            const SizedBox(width: 16),

            // Title
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),

            // Action text + icon
            Text(
              actionText,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1976D2),
                fontWeight: FontWeight.w500,
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Color(0xFF1976D2), size: 20),
          ],
        ),
      ),
    );
  }
}
