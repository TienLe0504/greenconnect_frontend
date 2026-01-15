// lib/features/13_account/form_order/widgets_order/order_card_widgets/EditReviewDialog.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_cubit.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_review_request.dart';
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;

/// ✅ Enum để xác định loại media
enum MediaType { image, video }

/// ✅ Class để lưu thông tin media
class SelectedMedia {
  final XFile? file; // Nullable for existing media
  final MediaType type;
  final String? existingUrl; // URL của media đã tồn tại
  Uint8List? thumbnailBytes;

  SelectedMedia({
    this.file,
    required this.type,
    this.existingUrl,
    this.thumbnailBytes,
  });

  bool get isExisting => existingUrl != null;
}

/// 📝 Dialog sửa đánh giá sản phẩm
class EditReviewDialog extends StatefulWidget {
  final String orderId;
  final String reviewId;
  final Map<String, dynamic> product;
  final Map<String, dynamic> review;
  final VoidCallback onSubmitSuccess;

  const EditReviewDialog({
    Key? key,
    required this.orderId,
    required this.reviewId,
    required this.product,
    required this.review,
    required this.onSubmitSuccess,
  }) : super(key: key);

  @override
  State<EditReviewDialog> createState() => _EditReviewDialogState();
}

class _EditReviewDialogState extends State<EditReviewDialog> {
  final TextEditingController _commentController = TextEditingController();
  late int _rating;
  final List<SelectedMedia> _selectedMedia = [];
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    // Load existing review data
    _rating = widget.review['rating'] as int? ?? 5;
    _commentController.text = widget.review['comment'] as String? ?? '';

    // Load existing media
    final existingMediaList =
        widget.review['mediaList'] as List<dynamic>? ?? [];
    for (final media in existingMediaList) {
      final mediaUrl = media['mediaUrl'] as String? ?? '';
      final mediaTypeStr = (media['mediaType'] as String? ?? 'IMAGE')
          .toUpperCase();
      final mediaType = mediaTypeStr == 'VIDEO'
          ? MediaType.video
          : MediaType.image;

      if (mediaUrl.isNotEmpty) {
        _selectedMedia.add(
          SelectedMedia(type: mediaType, existingUrl: mediaUrl),
        );
      }
    }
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

  // Submit updated review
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
      final productId = widget.product['productId'] as String? ?? '';
      final List<MediaRequest> mediaList = [];

      // Process media list
      for (final selectedMedia in _selectedMedia) {
        if (selectedMedia.isExisting && selectedMedia.existingUrl != null) {
          // Keep existing media
          mediaList.add(
            MediaRequest(
              mediaType: selectedMedia.type == MediaType.video
                  ? 'VIDEO'
                  : 'IMAGE',
              mediaUrl: selectedMedia.existingUrl!,
            ),
          );
        } else if (selectedMedia.file != null) {
          // Upload new media
          try {
            final bytes = await selectedMedia.file!.readAsBytes();
            final isVideo = selectedMedia.type == MediaType.video;

            final cloudinaryService = CloudinaryService();
            final mediaUrl = isVideo
                ? await cloudinaryService.uploadVideoFromBytes(
                    bytes,
                    filename: selectedMedia.file!.name,
                    folder: 'product_reviews',
                  )
                : await cloudinaryService.uploadImageFromBytes(
                    bytes,
                    filename: selectedMedia.file!.name,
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
          }
        }
      }

      final request = CreateReviewRequest(
        rating: _rating,
        comment: _commentController.text.trim(),
        orderDetailId: widget.product['id'] as String? ?? '',
        mediaList: mediaList.isNotEmpty ? mediaList : null,
      );

      // Call API via ProductReviewCubit
      final cubit = ProductReviewCubit(productId: productId);
      await cubit.updateReview(reviewId: widget.reviewId, request: request);

      // ✅ Update local product data immediately for UI feedback
      final reviews = widget.product['reviews'] as List<dynamic>?;
      if (reviews != null && reviews.isNotEmpty) {
        // Find and update the review in the local product data
        final reviewIndex = reviews.indexWhere(
          (r) => (r as Map<String, dynamic>)['id'] == widget.reviewId,
        );

        if (reviewIndex != -1) {
          // Update existing review data
          (reviews[reviewIndex] as Map<String, dynamic>).addAll({
            'rating': _rating,
            'comment': _commentController.text.trim(),
            'reviewTime': DateTime.now().toIso8601String(),
            'mediaList': mediaList.map((m) => m.toJson()).toList(),
          });
        }
      }

      // ✅ CRITICAL: Refresh order cache to sync across all tabs
      final orderRepository = OrderRepositoryImpl();
      await orderRepository.refreshOrderDataAfterReview(widget.orderId);

      if (mounted) {
        Navigator.of(context).pop();
      }

      widget.onSubmitSuccess();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi cập nhật đánh giá: $e')),
        );

        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    'Sửa đánh giá sản phẩm',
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

              // Product info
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
                            widget.product['productImageUrl'] ?? '',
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
                            widget.product['productName'] ?? '',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Montserrat',
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.product['variant'] != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.product['variant'],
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

              // Media picker
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _selectedMedia.length < 3 ? _pickImage : null,
                    icon: const Icon(Icons.image, size: 18),
                    label: const Text('Thêm ảnh'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      foregroundColor: const Color.fromARGB(255, 25, 81, 210),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _selectedMedia.length < 3 ? _pickVideo : null,
                    icon: const Icon(Icons.videocam, size: 18),
                    label: const Text('Thêm video'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      foregroundColor: const Color.fromARGB(255, 25, 81, 210),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_selectedMedia.length}/3',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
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

                    return _MediaThumbnail(
                      key: ValueKey(
                        'media_$index',
                      ), // ✅ Use index as unique key
                      media: media,
                      onRemove: () => _removeMedia(index),
                      onThumbnailExtracted: (updatedMedia) {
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
                            'Cập nhật đánh giá',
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

// ✅ Widget riêng cho thumbnail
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
    if (widget.media.isExisting) {
      _loadExistingMedia();
    } else if (widget.media.type == MediaType.video) {
      _initializeVideo();
    } else {
      _loadImage();
    }
  }

  Future<void> _loadExistingMedia() async {
    // For existing media, just mark as loaded (will display from URL)
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _initializeVideo() async {
    if (widget.media.file == null) return;

    final videoFile = widget.media.file!;
    setState(() {
      _isLoading = true;
    });

    try {
      Uint8List? thumbnailData;

      if (kIsWeb) {
        final videoBytes = await videoFile.readAsBytes();
        setState(() {
          _cachedBytes = videoBytes;
          _isLoading = false;
        });
        return;
      } else {
        thumbnailData = await vt.VideoThumbnail.thumbnailData(
          video: videoFile.path,
          imageFormat: vt.ImageFormat.PNG,
          maxWidth: 200,
          quality: 75,
        );
      }

      if (mounted && thumbnailData != null) {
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
    } catch (e) {
      debugPrint('⚠️ Thumbnail extract failed: $e');
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadImage() async {
    if (widget.media.file == null) return;

    final bytes = await widget.media.file!.readAsBytes();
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
                // Loading or display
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
                else if (widget.media.isExisting &&
                    widget.media.existingUrl != null)
                  // Display existing media from URL
                  _buildExistingMediaImage(widget.media.existingUrl!)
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
                // Play icon for video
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

  Widget _buildExistingMediaImage(String mediaUrl) {
    // Generate thumbnail for video from Cloudinary
    String displayUrl = mediaUrl;
    if (widget.media.type == MediaType.video &&
        mediaUrl.contains('cloudinary.com') &&
        mediaUrl.contains('/video/upload/')) {
      String thumbnailUrl = mediaUrl.replaceFirst(
        '/video/upload/',
        '/video/upload/so_0,f_jpg/',
      );
      thumbnailUrl = thumbnailUrl.replaceAll(
        RegExp(r'\.(mp4|mov|avi|mkv|webm)$', caseSensitive: false),
        '.jpg',
      );
      displayUrl = thumbnailUrl;
    }

    return Image.network(
      displayUrl,
      fit: BoxFit.cover,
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
    );
  }
}
