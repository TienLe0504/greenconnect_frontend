// lib/features/10_Banner/widgets/affordable_shopping_banner.dart
import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/device_utils.dart';

class AffordableShoppingBanner extends StatelessWidget {
  const AffordableShoppingBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final deviceType = DeviceUtils.getDeviceType(context);

    if (deviceType != DeviceType.desktop) {
      return SizedBox.shrink();
    }

    return _DesktopAffordableBanner();
  }
}

class _DesktopAffordableBanner extends StatelessWidget {
  // Thay thế bằng ảnh thực tế của Weee nếu có, hoặc dùng ảnh tương tự
  final String bannerImageUrl =
      'https://img06.weeecdn.com/mkt/banner/882/002/1E5114DF1EEBAECC.png!c0x1120_q80.auto'; // Ảnh Weee

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4),
      height: 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE0F7FA),
            Color(0xFFB2EBF2),
          ], // Gradient màu xanh nhạt
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Phần text và icon - chiếm 1/3
          Expanded(
            flex: 1, // Chiếm 1/3
            child: Padding(
              padding: EdgeInsets.only(
                left: 24,
                top: 20,
                bottom: 20,
                right: 12,
              ), // Điều chỉnh padding
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon lá cây hoặc icon giỏ hàng giống Weee
                  Image.network(
                    'https://img06.weeecdn.com/mkt/banner/882/002/98F34005273C2C67.png', // Icon giỏ hàng hoặc lá cây của Weee
                    width: 40,
                    height: 40,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.shopping_bag_outlined, // Fallback icon
                        size: 40,
                        color: Color(0xFF006064),
                      );
                    },
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Mua gì cũng rẻ',
                    style: TextStyle(
                      fontSize: 26, // Kích thước chữ to hơn
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF006064),
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 4), // Giảm khoảng cách
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Đi chợ thả ga,\nkhông lo về giá!',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF006064).withOpacity(0.9),
                            height: 1.3,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      // Icon mũi tên nhỏ hơn và sát hơn
                      Container(
                        width: 32, // Kích thước nhỏ hơn
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(0xFF006064),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 16, // Kích thước icon nhỏ hơn
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Phần hình ảnh - chiếm 2/3
          Expanded(
            flex: 2, // Chiếm 2/3
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              child: Image.network(
                bannerImageUrl,
                fit: BoxFit.cover, // Đảm bảo ảnh cover toàn bộ không gian
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200], // Màu nền khi ảnh lỗi
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_not_supported,
                          size: 50,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Không thể tải ảnh',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
