// lib/features/13_account/form_order/widgets_order/order_card_widgets/ReviewProductDialog.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_cubit.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_review_request.dart';
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
import 'dart:typed_data';
import 'dart:async';

// ✅ Conditional import: web vs mobile/desktop
import 'package:green_connect/features/13_account/Profile/form_support/screens/html_web.dart'
    if (dart.library.io) 'package:green_connect/features/13_account/Profile/form_support/screens/html_stub.dart'
    as html;

/// ✅ Enum để xác định loại media (giống chat_input_field.dart)
enum MediaType { image, video }

/// ✅ Class để lưu thông tin media đã chọn
class SelectedMedia {
  final XFile file;
  final MediaType type;
  Uint8List? thumbnailBytes; // Thumbnail cho video

  SelectedMedia({required this.file, required this.type, this.thumbnailBytes});
}

/// 📝 Dialog đánh giá sản phẩm
///
/// Tự động chọn sản phẩm chưa đánh giá đầu tiên
/// User có thể chuyển đổi giữa các sản phẩm
class ReviewProductDialog extends StatefulWidget {
  final String orderId;
  final List<Map<String, dynamic>> products; // All products in order
  final VoidCallback onSubmitSuccess;

  const ReviewProductDialog({
    Key? key,
    required this.orderId,
    required this.products,
    required this.onSubmitSuccess,
  }) : super(key: key);

  @override
  State<ReviewProductDialog> createState() => _ReviewProductDialogState();
}

class _ReviewProductDialogState extends State<ReviewProductDialog> {
  late int _selectedProductIndex;
  final TextEditingController _commentController = TextEditingController();
  int _rating = 5;
  final List<SelectedMedia> _selectedMedia =
      []; // ✅ Đổi từ List<XFile> thành List<SelectedMedia>
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;
  List<Map<String, dynamic>> _unreviewedProducts = [];

  @override
  void initState() {
    super.initState();
    // ✅ Filter only unreviewed products (check reviews array)
    _unreviewedProducts = widget.products.where((product) {
      final reviews = product['reviews'] as List<dynamic>? ?? [];

      // ✅ Check if product has any reviews (means it's reviewed)
      // Empty reviews array = chưa đánh giá
      return reviews.isEmpty;
    }).toList();

    // Start with first unreviewed product
    _selectedProductIndex = 0;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // Chọn ảnh
  Future<void> _pickImage() async {
    if (_selectedMedia.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chỉ được chọn tối đa 3 file')),
      );
      return;
    }

    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);

      if (file != null) {
        // Check file size (max 15MB)
        final bytes = await file.readAsBytes();
        final sizeInMB = bytes.length / (1024 * 1024);

        if (sizeInMB > 15) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Kích thước file tối đa 15MB')),
            );
          }
          return;
        }

        // ✅ Tạo SelectedMedia với type = image
        setState(() {
          _selectedMedia.add(SelectedMedia(file: file, type: MediaType.image));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi khi chọn ảnh: $e')));
      }
    }
  }

  // Chọn video
  Future<void> _pickVideo() async {
    if (_selectedMedia.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chỉ được chọn tối đa 3 file')),
      );
      return;
    }

    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);

      if (file != null) {
        // Check file size (max 50MB)
        final bytes = await file.readAsBytes();
        final sizeInMB = bytes.length / (1024 * 1024);

        if (sizeInMB > 50) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Kích thước file tối đa 50MB')),
            );
          }
          return;
        }

        // ✅ Tạo SelectedMedia với type = video (KHÔNG đoán đuôi file)
        setState(() {
          _selectedMedia.add(SelectedMedia(file: file, type: MediaType.video));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi khi chọn video: $e')));
      }
    }
  }

  // Remove media
  void _removeMedia(int index) {
    setState(() {
      _selectedMedia.removeAt(index);
    });
  }

  // Submit review
  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập nội dung đánh giá')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_unreviewedProducts.isEmpty) return;

      final selectedProduct = _unreviewedProducts[_selectedProductIndex];
      final productId = selectedProduct['productId'] as String? ?? '';
      // ✅ Use 'id' field which is the orderDetailId from backend
      final orderDetailId = selectedProduct['id'] as String? ?? '';

      if (orderDetailId.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không tìm thấy thông tin đơn hàng')),
          );
        }
        return;
      }

      // TODO: Upload media files and get URLs
      final List<MediaRequest> mediaList = [];

      if (_selectedMedia.isNotEmpty) {
        // Upload từng file lên Cloudinary
        for (final selectedMedia in _selectedMedia) {
          try {
            final bytes = await selectedMedia.file.readAsBytes();
            // ✅ Dùng type từ SelectedMedia thay vì đoán đuôi file
            final isVideo = selectedMedia.type == MediaType.video;

            // Upload lên Cloudinary
            final cloudinaryService = CloudinaryService();

            // ✅ Gọi đúng hàm upload theo loại media
            final mediaUrl = isVideo
                ? await cloudinaryService.uploadVideoFromBytes(
                    bytes,
                    filename: selectedMedia.file.name,
                    folder: 'product_reviews',
                  )
                : await cloudinaryService.uploadImageFromBytes(
                    bytes,
                    filename: selectedMedia.file.name,
                    folder: 'product_reviews',
                  );

            mediaList.add(
              MediaRequest(
                mediaType: isVideo ? 'VIDEO' : 'IMAGE',
                mediaUrl: mediaUrl,
              ),
            );

            debugPrint('✅ Uploaded ${isVideo ? "video" : "image"}: $mediaUrl');
          } catch (e) {
            debugPrint('❌ Error uploading media: $e');
            // Continue with other files even if one fails
          }
        }
      }

      final request = CreateReviewRequest(
        rating: _rating,
        comment: _commentController.text.trim(),
        orderDetailId: orderDetailId,
        mediaList: mediaList.isNotEmpty ? mediaList : null,
      );

      // Call API via ProductReviewCubit
      final cubit = ProductReviewCubit(productId: productId);
      await cubit.createReview(request: request);

      // ✅ Update local product data immediately for UI feedback
      selectedProduct['hasReviewed'] = true;
      if (selectedProduct['reviews'] == null) {
        selectedProduct['reviews'] = [];
      }
      (selectedProduct['reviews'] as List).add({
        'rating': _rating,
        'comment': _commentController.text.trim(),
        'reviewTime': DateTime.now().toIso8601String(),
        'mediaList': mediaList.map((m) => m.toJson()).toList(),
      });

      // ✅ CRITICAL: Refresh order cache to sync across all tabs
      final orderRepository = OrderRepositoryImpl();
      await orderRepository.refreshOrderDataAfterReview(widget.orderId);

      // Remove reviewed product from list
      _unreviewedProducts.removeAt(_selectedProductIndex);

      // ✅ If no more products to review, close dialog IMMEDIATELY
      if (_unreviewedProducts.isEmpty) {
        // ✅ Đóng dialog TRƯỚC, không gọi setState nữa
        if (mounted) {
          Navigator.of(context).pop();
        }
        // ✅ Gọi callback sau khi đã pop (không await)
        widget.onSubmitSuccess();
        return; // ⚠️ Return ngay để tránh chạy vào finally block
      }

      // Reset to first product if current index is out of bounds
      if (_selectedProductIndex >= _unreviewedProducts.length) {
        _selectedProductIndex = 0;
      }

      // Reset form (chỉ khi còn sản phẩm để đánh giá)
      if (mounted) {
        setState(() {
          _commentController.clear();
          _rating = 5;
          _selectedMedia.clear();
          _isSubmitting = false; // ✅ Reset trạng thái ở đây
        });

        widget.onSubmitSuccess();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi khi gửi đánh giá: $e')));

        // Reset trạng thái khi có lỗi
        setState(() {
          _isSubmitting = false;
        });
      }
    }
    // ✅ Xóa finally block để tránh setState sau khi pop dialog
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Check moved to _submitReview for immediate close
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Text(
                    'Đánh giá sản phẩm',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Product info - always show (even with 1 product)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    // Product image
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                        image: DecorationImage(
                          image: NetworkImage(
                            _unreviewedProducts[_selectedProductIndex]['productImageUrl'] ??
                                '',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Product name
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _unreviewedProducts[_selectedProductIndex]['productName'] ??
                                '',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Montserrat',
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (_unreviewedProducts[_selectedProductIndex]['variant'] !=
                              null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _unreviewedProducts[_selectedProductIndex]['variant'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Product selector if multiple products
                    if (_unreviewedProducts.length > 1)
                      PopupMenuButton<int>(
                        icon: Icon(
                          Icons.swap_horiz,
                          color: Colors.blue.shade700,
                        ),
                        tooltip: 'Chọn sản phẩm khác',
                        onSelected: (index) {
                          setState(() {
                            _selectedProductIndex = index;
                            _commentController.clear();
                            _rating = 5;
                            _selectedMedia.clear();
                          });
                        },
                        itemBuilder: (context) {
                          return _unreviewedProducts.asMap().entries.map((
                            entry,
                          ) {
                            final index = entry.key;
                            final product = entry.value;
                            final isSelected = index == _selectedProductIndex;

                            return PopupMenuItem<int>(
                              value: index,
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.blue
                                            : Colors.grey.shade200,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      image: DecorationImage(
                                        image: NetworkImage(
                                          product['productImageUrl'] ?? '',
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      product['productName'] ?? '',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        fontFamily: 'Montserrat',
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                ],
                              ),
                            );
                          }).toList();
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Rating stars
              const Text(
                'Đánh giá của bạn',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _rating = index + 1;
                      });
                    },
                    child: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              // Comment input
              TextField(
                controller: _commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Chia sẻ trải nghiệm của bạn về sản phẩm...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Media picker - separate buttons
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: OutlinedButton.icon(
                          onPressed: _selectedMedia.length < 3
                              ? _pickImage
                              : null,
                          icon: const Icon(Icons.image, size: 18),
                          label: const Text('Thêm ảnh'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              25,
                              81,
                              210,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: OutlinedButton.icon(
                          onPressed: _selectedMedia.length < 3
                              ? _pickVideo
                              : null,
                          icon: const Icon(Icons.videocam, size: 18),
                          label: const Text('Thêm video'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              25,
                              81,
                              210,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_selectedMedia.length}/3',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                ],
              ),

              // Display selected media
              if (_selectedMedia.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedMedia.asMap().entries.map((entry) {
                    final index = entry.key;
                    final media = entry.value;

                    // ✅ Dùng widget riêng để hiển thị thumbnail (giống chat_input_field.dart)
                    return _MediaThumbnail(
                      key: ValueKey(media.file.path),
                      media: media,
                      onRemove: () => _removeMedia(index),
                      onThumbnailExtracted: (updatedMedia) {
                        // Cập nhật thumbnail khi video extract xong
                        if (mounted) {
                          setState(() {
                            _selectedMedia[index] = updatedMedia;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 24),

              // Submit button
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Hủy'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 255, 152, 0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Gửi đánh giá',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ✅ Widget riêng cho thumbnail (Copy từ chat_input_field.dart)
class _MediaThumbnail extends StatefulWidget {
  final SelectedMedia media;
  final VoidCallback onRemove;
  final Function(SelectedMedia) onThumbnailExtracted;

  const _MediaThumbnail({
    Key? key,
    required this.media,
    required this.onRemove,
    required this.onThumbnailExtracted,
  }) : super(key: key);

  @override
  State<_MediaThumbnail> createState() => _MediaThumbnailState();
}

class _MediaThumbnailState extends State<_MediaThumbnail> {
  Uint8List? _cachedBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.media.type == MediaType.video) {
      _initializeVideo();
    } else {
      _loadImage();
    }
  }

  /// 🌐 Generate video thumbnail on Web using HTML5 video + canvas
  Future<Uint8List?> _generateWebVideoThumbnail(XFile video) async {
    if (!kIsWeb) return null;

    try {
      debugPrint('🌐 [Web] Generating video thumbnail from local file');

      // Step 1: Read video bytes
      final bytes = await video.readAsBytes();

      // Step 2: Create Blob from bytes
      final blob = html.Blob([bytes], 'video/mp4');
      final url = html.Url.createObjectUrlFromBlob(blob);

      debugPrint('🌐 [Web] Blob URL created: $url');

      // Step 3: Create video element
      final videoElement = html.VideoElement()
        ..src = url
        ..crossOrigin = 'anonymous'
        ..muted = true;

      // Step 4: Wait for metadata to load
      await videoElement.onLoadedMetadata.first.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('⚠️ [Web] Video metadata load timeout');
          throw TimeoutException('Video metadata load timeout');
        },
      );

      debugPrint(
        '🌐 [Web] Video metadata loaded: \${videoElement.videoWidth}x\${videoElement.videoHeight}',
      );

      // Step 5: Seek to first frame
      videoElement.currentTime = 0.1;
      await videoElement.onSeeked.first.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('⚠️ [Web] Video seek timeout');
          throw TimeoutException('Video seek timeout');
        },
      );

      // Step 6: Draw video frame to canvas
      final canvas = html.CanvasElement(
        width: videoElement.videoWidth,
        height: videoElement.videoHeight,
      );
      final ctx = canvas.context2D;
      ctx.drawImage(videoElement, 0, 0);

      // Step 7: Convert canvas to PNG data URL
      final dataUrl = canvas.toDataUrl('image/png');

      // Step 8: Convert data URL to Uint8List
      final base64Data = dataUrl.split(',').last;
      final thumbnailBytes = Uint8List.fromList(
        html.window.atob(base64Data).codeUnits,
      );

      // Step 9: Cleanup - revoke object URL
      html.Url.revokeObjectUrl(url);

      debugPrint(
        '✅ [Web] Thumbnail generated: \${thumbnailBytes.length} bytes',
      );
      return thumbnailBytes;
    } catch (e, stackTrace) {
      debugPrint('❌ [Web] Error generating thumbnail: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  Future<void> _initializeVideo() async {
    final videoFile = widget.media.file;
    debugPrint('🎬 Input preview - Video path: ${videoFile.path}');

    setState(() {
      _isLoading = true;
    });

    try {
      Uint8List? thumbnailData;

      if (kIsWeb) {
        // 🌐 WEB: Generate thumbnail using HTML5 video + canvas
        debugPrint('🌐 Web platform: Generating video thumbnail');

        thumbnailData = await _generateWebVideoThumbnail(videoFile);

        if (thumbnailData != null && thumbnailData.isNotEmpty) {
          debugPrint(
            '✅ Web thumbnail generated: ${thumbnailData.length} bytes',
          );

          // Cập nhật media với thumbnail
          final updatedMedia = SelectedMedia(
            file: widget.media.file,
            type: widget.media.type,
            thumbnailBytes: thumbnailData,
          );
          widget.onThumbnailExtracted(updatedMedia);

          if (mounted) {
            setState(() {
              _cachedBytes = thumbnailData;
              _isLoading = false;
            });
          }
          return;
        }

        // Fallback nếu generation failed
        debugPrint('⚠️ Web thumbnail generation failed, using placeholder');
      } else {
        // 📱 MOBILE/DESKTOP: Extract thumbnail from video
        debugPrint('📱 Mobile mode - Extracting thumbnail');
        thumbnailData = await vt.VideoThumbnail.thumbnailData(
          video: videoFile.path,
          imageFormat: vt.ImageFormat.PNG,
          maxWidth: 200,
          quality: 75,
        );

        if (mounted && thumbnailData != null) {
          debugPrint('✅ Thumbnail extracted successfully');

          // Cập nhật media với thumbnail
          final updatedMedia = SelectedMedia(
            file: widget.media.file,
            type: widget.media.type,
            thumbnailBytes: thumbnailData,
          );
          widget.onThumbnailExtracted(updatedMedia);

          setState(() {
            _cachedBytes = thumbnailData;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('⚠️ Thumbnail extract failed: $e');
    }

    // Fallback: hiển thị placeholder
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadImage() async {
    final bytes = await widget.media.file.readAsBytes();
    if (mounted) {
      setState(() {
        _cachedBytes = bytes;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Thumbnail
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.grey.shade100,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Loading hoặc hiển thị image
                if (_isLoading)
                  Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                else if (_cachedBytes != null)
                  Image.memory(
                    _cachedBytes!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[700],
                      child: Center(
                        child: Icon(
                          widget.media.type == MediaType.video
                              ? Icons.videocam
                              : Icons.broken_image,
                          color: Colors.white.withOpacity(0.8),
                          size: 32,
                        ),
                      ),
                    ),
                  )
                else
                  // Fallback icon
                  Container(
                    color: Colors.grey[700],
                    child: Center(
                      child: Icon(
                        widget.media.type == MediaType.video
                            ? Icons.videocam
                            : Icons.image,
                        color: Colors.white.withOpacity(0.8),
                        size: 32,
                      ),
                    ),
                  ),
                // Play icon overlay cho video
                if (widget.media.type == MediaType.video && !_isLoading)
                  Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.6),
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Close button
        Positioned(
          top: -8,
          right: -8,
          child: GestureDetector(
            onTap: widget.onRemove,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.7),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }
}
