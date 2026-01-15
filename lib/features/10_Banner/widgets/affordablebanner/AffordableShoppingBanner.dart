import 'package:flutter/material.dart';

/// Widget hiển thị banner shopping với viền xám
/// Đảm bảo có cùng chiều rộng với các widget khác (DiscountBanner, _buildTestSection)
class AffordableShoppingBanner extends StatelessWidget {
  final String imageUrl;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap; // ✅ Thêm callback onTap

  const AffordableShoppingBanner({
    Key? key,
    this.imageUrl =
        'https://img06.weeecdn.com/mkt/banner/898/509/5FED335D4AF7CE1E.png!c0x680_q80.auto',
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
    this.onTap, // ✅ Optional onTap callback
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap:
              onTap ??
              () {
                // Fallback nếu không có onTap
                print('Affordable Shopping Banner tapped!');
              },
          child: Container(
            width: double.infinity,
            height: 110, // 🎯 Chiều cao cố định cho banner
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7.0), // 8.0 - 1.0 border
              child: Image.network(
                imageUrl,
                fit: BoxFit.fill, // 🎨 Cover để ảnh luôn đầy khung
                width: double.infinity,
                height: 110,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 110,
                    color: Colors.grey.shade100,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 110,
                    color: Colors.grey.shade200,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Không thể tải ảnh',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
