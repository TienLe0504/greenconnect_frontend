import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' as math;

const Color lightTan = Color.fromARGB(255, 174, 110, 7);
const Color darkTan = Color.fromARGB(255, 217, 155, 100);
const Color letterColor = Color(0xFF6d4c41);
const Color borderColor = Color(0xFFDDE6ED);

class QuarterCirclePainter extends CustomPainter {
  final Color topLeftColor;
  final Color bottomRightColor;
  final Color topRightColor;
  final Color bottomLeftColor;

  QuarterCirclePainter({
    required this.topLeftColor,
    required this.bottomRightColor,
    required this.topRightColor,
    required this.bottomLeftColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Offset center = Offset(radius, radius);

    // Path cho phần trên bên trái (Top-Left)
    final Path topLeftPath = Path();
    topLeftPath.moveTo(center.dx, center.dy);
    topLeftPath.lineTo(center.dx, 0); // Đến điểm giữa cạnh trên
    topLeftPath.arcTo(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Bắt đầu từ 12 giờ
      -math.pi / 2, // Quét 90 độ ngược chiều kim đồng hồ
      false,
    );
    topLeftPath.close();
    canvas.drawPath(topLeftPath, Paint()..color = topLeftColor);

    // Path cho phần dưới bên phải (Bottom-Right)
    final Path bottomRightPath = Path();
    bottomRightPath.moveTo(center.dx, center.dy);
    bottomRightPath.lineTo(size.width, center.dy); // Đến điểm giữa cạnh phải
    bottomRightPath.arcTo(
      Rect.fromCircle(center: center, radius: radius),
      0, // Bắt đầu từ 3 giờ
      -math.pi / 2, // Quét 90 độ ngược chiều kim đồng hồ
      false,
    );
    bottomRightPath.close();
    canvas.drawPath(bottomRightPath, Paint()..color = bottomRightColor);

    // Path cho phần trên bên phải (Top-Right)
    final Path topRightPath = Path();
    topRightPath.moveTo(center.dx, center.dy);
    topRightPath.lineTo(size.width, center.dy); // Đến điểm giữa cạnh phải
    topRightPath.arcTo(
      Rect.fromCircle(center: center, radius: radius),
      0, // Bắt đầu từ 3 giờ
      math.pi / 2, // Quét 90 độ thuận chiều kim đồng hồ
      false,
    );
    topRightPath.close();
    canvas.drawPath(topRightPath, Paint()..color = topRightColor);

    // Path cho phần dưới bên trái (Bottom-Left)
    final Path bottomLeftPath = Path();
    bottomLeftPath.moveTo(center.dx, center.dy);
    bottomLeftPath.lineTo(center.dx, size.height); // Đến điểm giữa cạnh dưới
    bottomLeftPath.arcTo(
      Rect.fromCircle(center: center, radius: radius),
      math.pi / 2, // Bắt đầu từ 6 giờ
      math.pi / 2, // Quét 90 độ thuận chiều kim đồng hồ
      false,
    );
    bottomLeftPath.close();
    canvas.drawPath(bottomLeftPath, Paint()..color = bottomLeftColor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false; // Không cần vẽ lại nếu không có gì thay đổi
  }
}
