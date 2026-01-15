import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';

/// VoucherCardMobile - Mobile-only version of VoucherCard
/// Increased height and bottom padding to prevent overflow on mobile devices
class VoucherCardMobile extends StatelessWidget {
  final VoucherWithUsageResponse voucher;
  final VoidCallback? onTap;

  const VoucherCardMobile({super.key, required this.voucher, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isExpired = voucher.endDate.isBefore(DateTime.now());
    final isFullyUsed = voucher.isFullyUsedByUser;
    final isDisabled = isExpired || isFullyUsed || !voucher.isActive;

    // Format discount text
    final discountText = voucher.voucherType == 'PERCENTAGE'
        ? '${voucher.discountValue.toStringAsFixed(0)}%'
        : _formatVietnameseCurrency(voucher.discountValue.toInt());

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        // Increased height for mobile to prevent overflow
        height: 135,
        margin: const EdgeInsets.only(bottom: 16),
        child: Stack(
          children: [
            // Thân voucher chính
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDisabled
                      ? [Colors.grey.shade300, Colors.grey.shade200]
                      : [const Color(0xFFFF6B35), const Color(0xFFFF8C42)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  children: [
                    // Phần trên
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                        child: Row(
                          children: [
                            // Giá trị giảm giá
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        discountText,
                                        style: TextStyle(
                                          fontSize: 40,
                                          fontWeight: FontWeight.bold,
                                          color: isDisabled
                                              ? Colors.grey.shade600
                                              : Colors.white,
                                          height: 1,
                                          fontFamily: 'Montserrat',
                                        ),
                                      ),
                                      if (voucher.voucherType == 'PERCENTAGE')
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 4,
                                            bottom: 4,
                                          ),
                                          child: Text(
                                            'OFF',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: isDisabled
                                                  ? Colors.grey.shade600
                                                  : Colors.white,
                                              fontFamily: 'Montserrat',
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    voucher.description ?? 'Voucher giảm giá',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDisabled
                                          ? Colors.grey.shade700
                                          : Colors.white.withOpacity(0.95),
                                      height: 1.2,
                                      fontFamily: 'Montserrat',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            // Badge trạng thái
                            if (isFullyUsed || isExpired)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isFullyUsed ? 'Đã dùng hết' : 'Hết hạn',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isDisabled
                                        ? Colors.grey.shade700
                                        : Colors.white,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Dải phân cách chấm
                    CustomPaint(
                      size: const Size(double.infinity, 1),
                      painter: DottedLinePainter(
                        color: isDisabled
                            ? Colors.grey.shade500
                            : Colors.white.withOpacity(0.6),
                      ),
                    ),

                    // Phần dưới
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                        color: isDisabled
                            ? Colors.grey.shade400
                            : const Color(0xFFFF8C42),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Ngày hết hạn
                            Row(
                              children: [
                                Text(
                                  'Hết hạn lúc: ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDisabled
                                        ? Colors.grey.shade700
                                        : Colors.white.withOpacity(0.9),
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                                Text(
                                  DateFormat(
                                    'dd/MM/yy HH:mm',
                                  ).format(voucher.endDate),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isDisabled
                                        ? Colors.grey.shade800
                                        : Colors.white,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ],
                            ),
                            // Mã voucher
                            Text(
                              'Mã: ${voucher.voucherCode}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isDisabled
                                    ? Colors.grey.shade800
                                    : Colors.white,
                                letterSpacing: 0.5,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Các nửa hình tròn ở hai bên
            Positioned(
              left: -8,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Positioned(
              right: -8,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Format tiền Việt Nam với dấu chấm (2.000.000đ)
  String _formatVietnameseCurrency(int amount) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return '${formatter.format(amount)}đ';
  }
}

// Painter cho đường chấm
class DottedLinePainter extends CustomPainter {
  final Color color;

  DottedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
