import 'package:flutter/material.dart';

class ImageProductDetail extends StatefulWidget {
  final List<String> images;
  final int selectedIndex;
  final Function(int) onImageSelected;
  final bool isMobile;
  final bool isTablet;
  final bool isDesktop;
  final ScrollController? thumbnailScrollController;

  const ImageProductDetail({
    Key? key,
    required this.images,
    required this.selectedIndex,
    required this.onImageSelected,
    this.isMobile = false,
    this.isTablet = false,
    this.isDesktop = true,
    this.thumbnailScrollController,
  }) : super(key: key);

  @override
  State<ImageProductDetail> createState() => _ImageProductDetailState();
}

class _ImageProductDetailState extends State<ImageProductDetail> {
  late final ScrollController _thumbnailScrollController;
  bool _isZooming = false;
  Offset _zoomPosition = Offset.zero;
  bool _isHoveringThumbnails = false; // ✅ Track hover state của thumbnail
  bool _isHoveringMainImage = false; // ✅ Track if actually hovering main image
  DateTime? _lastMouseEnterTime; // ✅ Track time of last mouse enter

  @override
  void initState() {
    super.initState();
    // ✅ Sử dụng controller từ parent nếu có, nếu không tạo mới
    _thumbnailScrollController =
        widget.thumbnailScrollController ?? ScrollController();
  }

  @override
  void dispose() {
    // ✅ Chỉ dispose nếu controller được tạo ở đây (không từ parent)
    if (widget.thumbnailScrollController == null) {
      _thumbnailScrollController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // ✅ Kích thước ảnh chính dựa trên thiết bị
    final mainImageHeight = widget.isDesktop
        ? 450.0
        : (widget.isTablet ? 450.0 : 300.0);

    // ✅ Thumbnail chỉ scale nhỏ khi màn hình < 505px, còn lại giữ kích thước desktop
    final thumbnailSize = screenWidth < 505 ? 65.0 : 80.0;
    final thumbnailContainerHeight = widget.isDesktop
        ? 450.0
        : (widget.isTablet ? 450.0 : 300.0);

    // ✅ Mobile: thêm margin 10px trái/phải
    final mainImageMargin = widget.isMobile
        ? const EdgeInsets.symmetric(horizontal: 10.0)
        : EdgeInsets.zero;

    // ✅ Cả 3 màn hình (Mobile, Tablet, Desktop): Row - thumbnail trái, ảnh chính phải
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ Thumbnail section với nút scroll (cả 3 màn hình)
        _buildThumbnailSectionWithButtons(
          thumbnailSize,
          thumbnailContainerHeight,
        ),
        if (screenWidth >= 505) const SizedBox(width: 24),

        // ✅ Main image bên phải (Expanded để chiếm chỗ còn lại)
        Expanded(
          child: Padding(
            padding: mainImageMargin,
            child: _buildMainImage(mainImageHeight),
          ),
        ),
      ],
    );
  }

  // ✅ Thumbnail section với nút scroll (cả 3 màn hình)
  // ✅ Thumbnail section với nút scroll - hiện khi hover (dùng Stack + Positioned)
  Widget _buildThumbnailSectionWithButtons(
    double size,
    double containerHeight,
  ) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHoveringThumbnails = true),
      onExit: (_) => setState(() => _isHoveringThumbnails = false),
      child: SizedBox(
        width: size,
        height: containerHeight,
        child: Stack(
          children: [
            // ✅ Thumbnail list (chính)
            _buildThumbnailList(size, containerHeight),

            // ✅ Nút scroll UP - hiện khi hover (Positioned top - ra xa hơn)
            if (_isHoveringThumbnails)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: _buildScrollButton(Icons.expand_less, () {
                    _scrollThumbnail(-50);
                  }),
                ),
              ),

            // ✅ Nút scroll DOWN - hiện khi hover (Positioned bottom - ra xa hơn)
            if (_isHoveringThumbnails)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: _buildScrollButton(Icons.expand_more, () {
                    _scrollThumbnail(50);
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ✅ Nút scroll lên/xuống (background xám đen bán trong suốt, kích thước nhỏ hơn)
  Widget _buildScrollButton(IconData icon, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }

  // ✅ Scroll thumbnail
  void _scrollThumbnail(double offset) {
    _thumbnailScrollController.animateTo(
      _thumbnailScrollController.offset + offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildThumbnailList(double size, double containerHeight) {
    return SizedBox(
      width: size,
      height: containerHeight,
      child: ListView.builder(
        controller: _thumbnailScrollController,
        padding: const EdgeInsets.all(8),
        itemCount: widget.images.length,
        itemBuilder: (context, index) {
          final isSelected = index == widget.selectedIndex;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => widget.onImageSelected(index),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AnimatedScale(
                  scale: isSelected ? 1.05 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: size * 0.8,
                    height: size * 0.8,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? Color.fromARGB(
                                255,
                                226,
                                226,
                                226,
                              ) // Viền xanh khi được chọn
                            : const Color.fromARGB(0, 255, 255, 255),
                        width: 0.8,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      color: const Color.fromARGB(255, 246, 253, 255),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        widget.images[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 24,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ), // ✅ Đóng AnimatedScale
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainImage(double imageHeight) {
    return MouseRegion(
      onEnter: (event) {
        final now = DateTime.now();
        _lastMouseEnterTime = now;
        _isHoveringMainImage = true;

        // ✅ Chỉ kích hoạt zoom nếu chuột thực sự đang hover (không phải do resize)
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_isHoveringMainImage && _lastMouseEnterTime == now && mounted) {
            setState(() => _isZooming = true);
          }
        });
      },
      onExit: (_) {
        setState(() {
          _isZooming = false;
          _zoomPosition = Offset.zero;
          _isHoveringMainImage = false;
          _lastMouseEnterTime = null;
        });
      },
      onHover: (event) {
        if (_isZooming && _isHoveringMainImage) {
          setState(() {
            _zoomPosition = event.localPosition;
          });
        }
      },
      child: Container(
        height: imageHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          // color: const Color.fromARGB(255, 246, 253, 255),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            children: [
              // ✅ Ảnh chính
              if (!_isZooming) // ✅ Chỉ hiện khi không zoom
                Center(
                  child: Image.network(
                    widget.images[widget.selectedIndex],
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(Icons.image_not_supported, size: 64),
                        ),
                      );
                    },
                  ),
                ),

              // ✅ Zoom overlay khi hover
              if (_isZooming)
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      // color: Colors.black.withOpacity(0.1),
                    ),
                    child: ClipRect(
                      child: Transform.scale(
                        scale: 2.0,
                        alignment: Alignment(
                          (_zoomPosition.dx / imageHeight) * 2 - 1,
                          (_zoomPosition.dy / imageHeight) * 2 - 1,
                        ),
                        child: Image.network(
                          widget.images[widget.selectedIndex],
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
