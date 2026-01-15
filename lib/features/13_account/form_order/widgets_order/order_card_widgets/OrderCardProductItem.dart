// lib/features/13_account/form_order/widgets_order/order_card_widgets/OrderCardProductItem.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'EditReviewDialog.dart';
import 'ReviewProductDialog.dart';

class OrderCardProductItem extends StatefulWidget {
  final Map<String, dynamic> product;
  final String? orderId;
  final String?
  currentTab; // ✅ Add currentTab to control edit button visibility
  final VoidCallback? onReviewSuccess; // ✅ Callback sau khi đánh giá xong

  const OrderCardProductItem({
    Key? key,
    required this.product,
    this.orderId,
    this.currentTab,
    this.onReviewSuccess,
  }) : super(key: key);

  @override
  State<OrderCardProductItem> createState() => _OrderCardProductItemState();
}

class _OrderCardProductItemState extends State<OrderCardProductItem> {
  // Format số với dấu phân cách
  String _formatPrice(double price) {
    return price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  @override
  Widget build(BuildContext context) {
    // ⭐ Get review info
    final reviews = widget.product['reviews'] as List<dynamic>? ?? [];

    // ✅ Tính hasReviewed từ reviews array (empty = chưa đánh giá)
    final hasUserReview = reviews.isNotEmpty;

    // ✅ CRITICAL: Ở tab "Đã đánh giá", chỉ hiển thị sản phẩm ĐÃ có đánh giá
    if (widget.currentTab == 'DA_DANH_GIA' && !hasUserReview) {
      return const SizedBox.shrink(); // Ẩn sản phẩm chưa đánh giá
    }

    // ✅ Kiểm tra xem có nên hiển thị review không
    // Chỉ hiện review ở tab CHUA_DANH_GIA và DA_DANH_GIA
    final shouldShowReview =
        hasUserReview &&
        (widget.currentTab == 'CHUA_DANH_GIA' ||
            widget.currentTab == 'DA_DANH_GIA');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product image - cải thiện với border nhạt hơn
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
            image: DecorationImage(
              image: NetworkImage(widget.product['productImageUrl'] ?? ''),
              fit: BoxFit.cover,
              onError: (e, s) => {},
            ),
            color: Colors.grey.shade100,
          ),
        ),
        const SizedBox(width: 16), // Tăng khoảng cách
        // Product info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row: Tên sản phẩm + Số lượng
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      widget.product['productName'] ?? 'Tên sản phẩm',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        height: 1.3,
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontFamily: 'Montserrat',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // ✅ Ẩn số lượng ở tab CHUA_DANH_GIA và DA_DANH_GIA
                  if (widget.currentTab != 'CHUA_DANH_GIA' &&
                      widget.currentTab != 'DA_DANH_GIA')
                    const SizedBox(width: 12),
                  if (widget.currentTab != 'CHUA_DANH_GIA' &&
                      widget.currentTab != 'DA_DANH_GIA')
                    // Số lượng - nằm ngang với tên sản phẩm
                    Text(
                      'x${widget.product['quantity'] ?? 1}',
                      style: TextStyle(
                        color: Colors.grey.shade800,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // Phân loại - làm đậm hơn
              if (widget.product['variant'] != null)
                Text(
                  'Phân loại: ${widget.product['variant']}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                    fontFamily: 'Montserrat',
                  ),
                ),
              const SizedBox(height: 10),

              // Row chứa giá
              _buildPrice(widget.product),

              // ✅ Chỉ hiện review ở tab CHUA_DANH_GIA và DA_DANH_GIA
              if (shouldShowReview) _buildReviewSection(reviews),

              // ⭐ Nút đánh giá cho tab CHUA_DANH_GIA
              if (widget.currentTab == 'CHUA_DANH_GIA' && !hasUserReview)
                const SizedBox(height: 12),
              if (widget.currentTab == 'CHUA_DANH_GIA' && !hasUserReview)
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () => _showReviewDialog(),
                    icon: const Icon(Icons.star_border, size: 18),
                    label: const Text(
                      'Đánh giá',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color.fromARGB(255, 255, 152, 0),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 255, 152, 0),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ✅ Widget hiển thị đánh giá đầy đủ cho từng sản phẩm
  Widget _buildReviewSection(List<dynamic> reviews) {
    // Lấy review đầu tiên (thường là của user)
    final review = reviews.first as Map<String, dynamic>;
    final rating = review['rating'] as int? ?? 0;
    final comment = review['comment'] as String? ?? '';
    final reviewTime = review['reviewTime'] as String? ?? '';
    final mediaList = review['mediaList'] as List<dynamic>? ?? [];
    final shopReply = review['shopReply'] as Map<String, dynamic>?;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sao và thời gian + Nút sửa
          Row(
            children: [
              ...List.generate(5, (index) {
                return Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 18,
                );
              }),
              const SizedBox(width: 8),
              Text(
                _formatReviewTime(reviewTime),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontFamily: 'Montserrat',
                ),
              ),
              const Spacer(),
              // ✅ Nút sửa đánh giá (chỉ hiện ở tab "Đã đánh giá" và trong 3 ngày)
              if (widget.currentTab == 'DA_DANH_GIA' &&
                  _canEditReview(reviewTime))
                TextButton.icon(
                  onPressed: () => _showEditReviewDialog(review),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text(
                    'Sửa',
                    style: TextStyle(fontSize: 13, fontFamily: 'Montserrat'),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color.fromARGB(255, 255, 152, 0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),

          // Comment
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              comment,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'Montserrat',
                height: 1.4,
              ),
            ),
          ],

          // Media (ảnh/video)
          if (mediaList.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: mediaList.map((media) {
                final mediaUrl = media['mediaUrl'] as String? ?? '';
                final mediaType = (media['mediaType'] as String? ?? 'IMAGE')
                    .toUpperCase();

                return _buildMediaThumbnail(mediaUrl, mediaType);
              }).toList(),
            ),
          ],

          // Shop reply
          if (shopReply != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              // decoration: BoxDecoration(
              //   color: Colors.blue.shade50,
              //   borderRadius: BorderRadius.circular(6),
              //   border: Border.all(color: Colors.blue.shade100),
              // ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.store,
                        size: 14,
                        color: const Color.fromARGB(255, 0, 0, 0),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Phản hồi từ Shop',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color.fromARGB(255, 0, 0, 0),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    shopReply['content'] as String? ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'Montserrat',
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatReviewTime(shopReply['repliedAt'] as String? ?? ''),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ✅ Widget hiển thị thumbnail media
  Widget _buildMediaThumbnail(String mediaUrl, String mediaType) {
    // Tạo thumbnail URL cho video từ Cloudinary
    String displayUrl = mediaUrl;
    if (mediaType == 'VIDEO' &&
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

    return GestureDetector(
      onTap: () {
        _showMediaViewer(mediaUrl, mediaType);
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                displayUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[700],
                    child: Center(
                      child: Icon(
                        mediaType == 'VIDEO'
                            ? Icons.videocam
                            : Icons.broken_image,
                        color: Colors.white.withOpacity(0.8),
                        size: 24,
                      ),
                    ),
                  );
                },
              ),
              if (mediaType == 'VIDEO')
                Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.6),
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatReviewTime(String isoTime) {
    if (isoTime.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(isoTime);
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      if (diff.inDays > 7) {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      } else if (diff.inDays > 0) {
        return '${diff.inDays} ngày trước';
      } else if (diff.inHours > 0) {
        return '${diff.inHours} giờ trước';
      } else if (diff.inMinutes > 0) {
        return '${diff.inMinutes} phút trước';
      } else {
        return 'Vừa xong';
      }
    } catch (e) {
      return isoTime;
    }
  }

  // ✅ Check if review can be edited (within 3 days)
  bool _canEditReview(String reviewTime) {
    if (reviewTime.isEmpty) return false;
    try {
      final reviewDate = DateTime.parse(reviewTime);
      final now = DateTime.now();
      final diff = now.difference(reviewDate);
      return diff.inDays < 3; // Can edit within 3 days
    } catch (e) {
      return false;
    }
  }

  // ✅ Show edit review dialog
  void _showEditReviewDialog(Map<String, dynamic> review) {
    if (widget.orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy thông tin đơn hàng')),
      );
      return;
    }

    final reviewId = review['id'] as String? ?? '';
    if (reviewId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy ID đánh giá')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => EditReviewDialog(
        orderId: widget.orderId!,
        reviewId: reviewId,
        product: widget.product,
        review: review,
        onSubmitSuccess: () {
          // Refresh UI after successful edit
          if (mounted) {
            setState(() {});
          }
        },
      ),
    );
  }

  // ⭐ Hiển thị dialog đánh giá (cho tab CHUA_DANH_GIA)
  void _showReviewDialog() {
    if (widget.orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy thông tin đơn hàng')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => ReviewProductDialog(
        orderId: widget.orderId!,
        products: [widget.product], // Chỉ truyền sản phẩm hiện tại
        onSubmitSuccess: () {
          // Gọi callback để OrderCard rebuild
          if (widget.onReviewSuccess != null) {
            widget.onReviewSuccess!();
          }
          // Rebuild cục bộ
          if (mounted) {
            setState(() {});
          }
        },
      ),
    );
  }

  // ✅ Hiển thị ảnh/video viewer
  void _showMediaViewer(String mediaUrl, String mediaType) {
    final String normalizedType = mediaType.toUpperCase();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: normalizedType == 'VIDEO'
                  ? _VideoPlayerDialog(
                      videoSource: mediaUrl,
                      isLocalFile: false,
                    )
                  : InteractiveViewer(
                      child: Image.network(mediaUrl, fit: BoxFit.contain),
                    ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrice(Map<String, dynamic> product) {
    final double? originalPrice = product['totalOriginalPrice']?.toDouble();
    final double price = product['sellingPricePerUnit']?.toDouble() ?? 0.0;

    if (originalPrice != null && originalPrice > price) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Giá cũ - xám nhạt
          Text(
            '${_formatPrice(originalPrice)}đ',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.lineThrough,
              height: 1,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(width: 10),
          // Giá mới - đỏ đậm
          Text(
            '${_formatPrice(price)}đ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: Color.fromARGB(255, 204, 0, 0), // Đỏ đậm
              height: 1,
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      );
    } else {
      return Text(
        '${_formatPrice(price)}đ',
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: Color.fromARGB(255, 204, 0, 0),
          fontFamily: 'Montserrat',
        ),
      );
    }
  }
}

// 🎬 Video Player Dialog (Copy từ ReviewDisplay.dart)
class _VideoPlayerDialog extends StatefulWidget {
  final String videoSource;
  final bool isLocalFile;

  const _VideoPlayerDialog({
    required this.videoSource,
    required this.isLocalFile,
  });

  @override
  State<_VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<_VideoPlayerDialog> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // Khởi tạo controller dựa trên nguồn video
      if (widget.isLocalFile) {
        _controller = VideoPlayerController.file(File(widget.videoSource));
      } else {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoSource),
        );
      }

      await _controller.initialize();
      await _controller.setLooping(true);
      await _controller.play();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('❌ Video player error: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Video player
          AspectRatio(
            aspectRatio: _isInitialized
                ? _controller.value.aspectRatio
                : 16 / 9,
            child: _hasError
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.white,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Không thể phát video',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  )
                : _isInitialized
                ? VideoPlayer(_controller)
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
          // Controls
          if (_isInitialized && !_hasError)
            Container(
              color: Colors.black87,
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  // Play/Pause button
                  IconButton(
                    icon: Icon(
                      _controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _controller.value.isPlaying
                            ? _controller.pause()
                            : _controller.play();
                      });
                    },
                  ),
                  // Progress bar
                  Expanded(
                    child: VideoProgressIndicator(
                      _controller,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Colors.green,
                        bufferedColor: Colors.grey,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  // Time display
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${_formatDuration(_controller.value.position)} / ${_formatDuration(_controller.value.duration)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
