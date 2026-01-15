import 'package:flutter/material.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';

/// 🖼️ Widget hiển thị ảnh với cache từ Cloudinary
///
/// Features:
/// - Tự động cache ảnh đã tải
/// - Hiển thị placeholder khi đang load
/// - Hiển thị error widget nếu load thất bại
/// - Fade-in animation khi ảnh load xong
class CachedImageWidget extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedImageWidget({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  @override
  State<CachedImageWidget> createState() => _CachedImageWidgetState();
}

class _CachedImageWidgetState extends State<CachedImageWidget> {
  final ImageCacheService _imageCacheService = ImageCacheService();
  bool _isLoading = true;
  bool _hasError = false;
  var _imageBytes;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(CachedImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload nếu URL thay đổi
    if (oldWidget.imageUrl != widget.imageUrl) {
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    if (!mounted) return;

    print('[CachedImageWidget] 🔄 Loading image: ${widget.imageUrl}');

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final bytes = await _imageCacheService.getImageBytes(widget.imageUrl);

      if (!mounted) return;

      if (bytes != null) {
        print(
          '[CachedImageWidget] ✅ Image loaded successfully (${bytes.length} bytes)',
        );
        setState(() {
          _imageBytes = bytes;
          _isLoading = false;
        });
      } else {
        print(
          '[CachedImageWidget] ❌ Image bytes null for URL: ${widget.imageUrl}',
        );
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('[CachedImageWidget] ❌ Error loading image: $e');
      print('[CachedImageWidget] ❌ Failed URL: ${widget.imageUrl}');
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (_isLoading) {
      // ✅ Hiển thị skeleton khi đang load (thay vì CircularProgressIndicator)
      child =
          widget.placeholder ??
          Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: widget.borderRadius ?? BorderRadius.zero,
            ),
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          );
    } else if (_hasError || _imageBytes == null) {
      // Hiển thị error widget nếu load thất bại
      child =
          widget.errorWidget ??
          Container(
            width: widget.width,
            height: widget.height,
            color: Colors.grey[200],
            child: const Center(
              child: Icon(Icons.broken_image, color: Colors.grey),
            ),
          );
    } else {
      // Hiển thị ảnh với fade-in animation
      child = Image.memory(
        _imageBytes,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;

          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        },
      );
    }

    // Wrap với ClipRRect nếu có borderRadius
    if (widget.borderRadius != null) {
      child = ClipRRect(borderRadius: widget.borderRadius!, child: child);
    }

    return SizedBox(width: widget.width, height: widget.height, child: child);
  }
}
