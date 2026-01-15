import 'package:flutter/material.dart';

/// Image slider cho Product Detail Mobile
/// - Scroll ngang xem các ảnh
/// - Dots indicator (đen/trắng) hiển thị vị trí
/// - Bấm vào ảnh mở DetailImage fullscreen viewer
class ProductDetailImageMobile extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final Function(int) onImageTap; // ✅ Callback khi bấm vào ảnh

  const ProductDetailImageMobile({
    super.key,
    required this.images,
    this.initialIndex = 0,
    required this.onImageTap,
  });

  @override
  State<ProductDetailImageMobile> createState() =>
      _ProductDetailImageMobileState();
}

class _ProductDetailImageMobileState extends State<ProductDetailImageMobile> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      color: Colors.white,
      child: Stack(
        children: [
          // ✅ PageView cho slider ảnh
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => widget.onImageTap(index),
                child: Container(
                  color: Colors.white,
                  child: Image.network(
                    widget.images[index],
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          color: const Color(0xFF263283),
                          strokeWidth: 2.5,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                          size: 48,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),

          // ✅ Dots indicator (dưới cùng)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.images.length,
                (index) => _buildDot(index),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    final isActive = index == _currentIndex;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? Colors.black87 : Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isActive ? Colors.black87 : Colors.grey[400]!,
          width: 1,
        ),
      ),
    );
  }
}
