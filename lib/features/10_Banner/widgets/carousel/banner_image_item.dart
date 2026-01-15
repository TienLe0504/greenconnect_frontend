// lib/features/10_Banner/widgets/carousel/banner_image_item.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

/// Widget hiển thị một banner image đơn lẻ
/// Tự động scale và fit ảnh đúng kích thước + cache Cloudinary images
/// ✨ Skeleton loading với Shimmer effect
class BannerImageItem extends StatefulWidget {
  final String imageUrl;
  final double height;
  final BorderRadius? borderRadius;
  final String? title; // Số thứ tự hoặc title của banner
  final double
  hoverBorderOffset; // 🎨 Kích thước offset khung hover (responsive)
  final VoidCallback? onTap; // ✅ Callback khi click vào banner

  const BannerImageItem({
    Key? key,
    required this.imageUrl,
    required this.height,
    this.borderRadius,
    this.title,
    this.hoverBorderOffset = 4.2, // Giá trị mặc định
    this.onTap, // ✅ Optional tap callback
  }) : super(key: key);

  @override
  State<BannerImageItem> createState() => _BannerImageItemState();
}

class _BannerImageItemState extends State<BannerImageItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // ✅ Xác định loại thiết bị dựa trên ngưỡng màn hình
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 1024;
    final bool isTablet = screenWidth >= 580 && screenWidth < 1024;
    final bool isMobile = screenWidth < 580;

    // Chọn BoxFit phù hợp theo màn hình
    final BoxFit imageFit = isMobile ? BoxFit.cover : BoxFit.fill;

    return Stack(
      clipBehavior: Clip.none, // Cho phép vẽ ngoài giới hạn
      children: [
        // Ảnh banner với viền xám mỏng
        MouseRegion(
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onTap, // ✅ Handle tap
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 1.0),
                borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
                child: Container(
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius:
                        widget.borderRadius ?? BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      // ✅ Cached banner image - BoxFit thay đổi theo màn hình
                      // Mobile: cover (zoom để fill, giữ tỷ lệ)
                      // Tablet/Desktop: fill (giãn để fit chính xác)
                      // 🎯 CachedNetworkImage tự động cache Cloudinary URLs
                      CachedNetworkImage(
                        imageUrl: widget.imageUrl,
                        fit: imageFit, // Responsive theo màn hình
                        width: double.infinity,
                        height: widget.height,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            width: double.infinity,
                            height: widget.height,
                            color: Colors.white,
                          ),
                        ),
                        errorWidget: (context, url, error) {
                          return Container(
                            color: Colors.grey[300],
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.broken_image_outlined,
                                    size: 48,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Không thể tải ảnh',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Title overlay (số thứ tự banner)
                      if (widget.title != null)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.title!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Khung xám khi hover - ở ngoài ảnh
        // 🎨 Sử dụng hoverBorderOffset từ props để responsive theo màn hình
        if (_isHovering)
          Positioned(
            top: -widget.hoverBorderOffset,
            left: -widget.hoverBorderOffset,
            right: -widget.hoverBorderOffset,
            bottom: -widget.hoverBorderOffset,
            child: IgnorePointer(
              child: Opacity(
                opacity:
                    0.35, // 0.0 = trong suốt hoàn toàn, 1.0 = không trong suốt
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400, width: 2),
                    borderRadius:
                        widget.borderRadius ?? BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
