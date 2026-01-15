import 'package:flutter/material.dart';

/// Fullscreen image viewer cho Product Detail Mobile
/// - Nền đen trên/dưới, ảnh trắng giữa
/// - Nút X (trái), cart + search (phải)
/// - Số thứ tự ảnh dưới phải (ví dụ: "2/8")
/// - PageView cho phép swipe giữa các ảnh
class DetailImage extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final VoidCallback onClose;
  final VoidCallback onCartPressed;
  final VoidCallback onSearchPressed;

  const DetailImage({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.onClose,
    required this.onCartPressed,
    required this.onSearchPressed,
  });

  @override
  State<DetailImage> createState() => _DetailImageState();
}

class _DetailImageState extends State<DetailImage> {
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // ✅ PageView cho ảnh (giữa màn hình)
            Center(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemCount: widget.images.length,
                itemBuilder: (context, index) {
                  return InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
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
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.white,
                              size: 48,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            // ✅ Top bar (nền đen mờ)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  ),
                ),
                child: Row(
                  children: [
                    // ✅ Nút X (trái)
                    IconButton(
                      onPressed: widget.onClose,
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),

                    const Spacer(),

                    // ✅ Icon search (đã comment - không dùng trong fullscreen)
                    // IconButton(
                    //   onPressed: widget.onSearchPressed,
                    //   icon: const Icon(
                    //     Icons.search,
                    //     color: Colors.white,
                    //     size: 26,
                    //   ),
                    // ),

                    // const SizedBox(width: 8),

                    // ✅ Icon cart (đã comment - không dùng trong fullscreen)
                    // IconButton(
                    //   onPressed: widget.onCartPressed,
                    //   icon: const Icon(
                    //     Icons.shopping_cart_outlined,
                    //     color: Colors.white,
                    //     size: 26,
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),

            // ✅ Số thứ tự ảnh (dưới phải)
            Positioned(
              bottom: 24,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.images.length}',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
