// lib/features/10_Banner/widgets/discount_notification_banner.dart
import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/device_utils.dart';

class DiscountNotificationBanner extends StatelessWidget {
  const DiscountNotificationBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final deviceType = DeviceUtils.getDeviceType(context);

    if (deviceType != DeviceType.desktop) {
      return SizedBox.shrink();
    }

    return _DesktopDiscountBanner();
  }
}

class _DesktopDiscountBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4), // Khoảng cách với lề
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ), // Giảm padding dọc
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFCE4EC),
            Color(0xFFF8BBD0),
          ], // Gradient màu hồng nhạt
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon dấu tick giống Weee
          Container(
            width: 32, // Kích thước nhỏ hơn
            height: 32,
            decoration: BoxDecoration(
              color: Color(0xFFF06292), // Màu nền hồng đậm hơn
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              color: Colors.white,
              size: 20, // Kích thước icon nhỏ hơn
            ),
          ),

          SizedBox(width: 12), // Giảm khoảng cách
          // Text content - căn giữa theo chiều dọc
          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center, // Căn giữa theo chiều dọc
              crossAxisAlignment: CrossAxisAlignment.start, // Căn trái text
              children: [
                Text(
                  'Ưu đãi giảm giá \$10 đang chờ đợi bạn',
                  textAlign: TextAlign.left, // Căn trái
                  style: TextStyle(
                    fontSize: 15, // Kích thước chữ nhỏ hơn một chút
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD81B60), // Màu chữ hồng đậm
                  ),
                ),
                SizedBox(height: 2), // Giảm khoảng cách
                Text(
                  'Xác thực số điện thoại của bạn trước 11.18.2025',
                  textAlign: TextAlign.left, // Căn trái
                  style: TextStyle(
                    fontSize: 12, // Kích thước chữ nhỏ hơn
                    color: Color(0xFFD81B60).withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 12), // Giảm khoảng cách
          // Arrow icon
          Icon(
            Icons.chevron_right,
            color: Color(0xFFD81B60),
            size: 24,
          ), // Kích thước icon nhỏ hơn
        ],
      ),
    );
  }
}
