import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/product_review_list_screen_mobile.dart';

/// Widget hiển thị review sản phẩm cho mobile với dữ liệu thật
/// - Tối đa 3 reviews từ ProductReviewResponse (backend)
/// - Mỗi review: avatar, tên, rating, date, comment, images/videos (max 3 + số dư)
/// - Hỗ trợ hiển thị Shop Reply (nền trắng, chữ đen)
/// - Tiêu đề + rating + "Xem tất cả"
class ProductDetailReviewMobile extends StatelessWidget {
  final String? productId; // ✅ Optional - để backward compatible
  final double averageRating;
  final int totalReviews;
  final List<ProductReviewResponse> reviews; // ✅ Dùng ProductReviewResponse
  final VoidCallback onViewAllPressed; // ✅ Bắt buộc như cũ

  const ProductDetailReviewMobile({
    super.key,
    this.productId, // Optional
    required this.averageRating,
    required this.totalReviews,
    required this.reviews,
    required this.onViewAllPressed, // Required như cũ
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Header: Rating + Tiêu đề + "Xem tất cả"
          Row(
            children: [
              // Rating với số sao đầy đủ (đồng bộ với productDetialNameMobile)
              Row(
                children: [
                  Text(
                    averageRating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star, color: Colors.amber[700], size: 18),
                  // const SizedBox(width: 4),
                  // // ✅ Hiển thị 5 sao với fill theo rating
                  // ...List.generate(5, (index) {
                  //   return Icon(
                  //     index < averageRating.floor()
                  //         ? Icons.star
                  //         : Icons.star_border,
                  //     color: Colors.amber[700],
                  //     size: 16,
                  //   );
                  // }),
                ],
              ),

              const SizedBox(width: 12),

              // Tiêu đề
              Expanded(
                child: Text(
                  'Đánh giá sản phẩm ($totalReviews)',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),

              // Xem tất cả
              GestureDetector(
                onTap: () {
                  // Nếu có productId, tự động navigate
                  if (productId != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProductReviewListScreenMobile(
                          productId: productId!,
                          totalReviews: totalReviews,
                          averageRating: averageRating,
                        ),
                      ),
                    );
                  } else {
                    // Nếu không có productId, dùng callback
                    onViewAllPressed();
                  }
                },
                child: const Text(
                  'Xem tất cả',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00B9F2),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ✅ Danh sách reviews (tối đa 3)
          if (reviews.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Chưa có đánh giá nào',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 15,
                    color: Colors.grey,
                  ),
                ),
              ),
            )
          else ...[
            ...reviews.take(3).toList().asMap().entries.map((entry) {
              final index = entry.key;
              final review = entry.value;
              final isLast = index == reviews.take(3).length - 1;
              return _ReviewItemMobile(
                review: review,
                isLast: isLast, // ✅ Truyền thông tin có phải review cuối không
              );
            }),

            // ✅ Nút "Xem tất cả đánh giá" ở cuối
            const SizedBox(height: 8),
            Center(
              child: GestureDetector(
                onTap: () {
                  // Nếu có productId, tự động navigate
                  if (productId != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProductReviewListScreenMobile(
                          productId: productId!,
                          totalReviews: totalReviews,
                          averageRating: averageRating,
                        ),
                      ),
                    );
                  } else {
                    // Nếu không có productId, dùng callback
                    onViewAllPressed();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF00B9F2),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Xem tất cả đánh giá',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00B9F2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Item review mobile với dữ liệu thật và Shop Reply
class _ReviewItemMobile extends StatelessWidget {
  final ProductReviewResponse review;
  final bool isLast; // ✅ Có phải review cuối không

  const _ReviewItemMobile({required this.review, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Avatar
          CircleAvatar(
            radius: 20,
            backgroundImage: review.user.avatarUrl != null
                ? NetworkImage(review.user.avatarUrl!)
                : null,
            backgroundColor: Colors.grey[300],
            child: review.user.avatarUrl == null
                ? Text(
                    review.user.fullName.isNotEmpty
                        ? review.user.fullName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 12),

          // ✅ Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên
                Text(
                  review.user.fullName,
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 4),

                // Rating stars
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < review.rating ? Icons.star : Icons.star_border,
                      color: const Color(0xFFFFA500),
                      size: 14,
                    );
                  }),
                ),

                const SizedBox(height: 6),

                // Date
                Text(
                  DateFormat('dd/MM/yyyy').format(review.reviewTime),
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 10),

                // Comment
                if (review.comment != null && review.comment!.isNotEmpty)
                  Text(
                    review.comment!,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),

                // ✅ Images/Videos (tối đa 3, hiển thị số dư nếu có)
                if (review.mediaList != null &&
                    review.mediaList!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildMediaGrid(
                    context,
                    review.mediaList!.map((m) => m.mediaUrl).toList(),
                  ),
                ],

                // ✅ Shop Reply (nền trắng, chữ đen)
                if (review.shopReply != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    // decoration: BoxDecoration(
                    //   color: Colors.white,
                    //   border: Border.all(color: Colors.grey[300]!),
                    //   borderRadius: BorderRadius.circular(8),
                    // ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header: Icon + "Phản hồi từ Shop"
                        Row(
                          children: [
                            Icon(
                              Icons.store,
                              size: 16,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Phản hồi từ Shop',
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Shop reply content
                        Text(
                          review.shopReply!.content,
                          style: const TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Reply date
                        Text(
                          DateFormat(
                            'dd/MM/yyyy',
                          ).format(review.shopReply!.repliedAt),
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // ✅ Divider - chỉ hiện nếu không phải review cuối
                if (!isLast) ...[
                  const SizedBox(height: 8),
                  Divider(color: Colors.grey[200], thickness: 1),
                ] else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaGrid(BuildContext context, List<String> mediaUrls) {
    final displayCount = mediaUrls.length > 3 ? 3 : mediaUrls.length;
    final remainingCount = mediaUrls.length - 3;

    return SizedBox(
      height: 80,
      child: Row(
        children: [
          ...List.generate(displayCount, (index) {
            final isLast = index == 2 && remainingCount > 0;
            final url = mediaUrls[index];
            final isVideo = _isVideoUrl(url);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  // ✅ Mở popup xem media
                  _showMediaViewer(
                    context,
                    review.user.fullName,
                    mediaUrls,
                    index,
                  );
                },
                child: Stack(
                  children: [
                    // ✅ Ảnh/Video thumbnail
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: isVideo
                          ? _buildVideoThumbnail(url)
                          : Image.network(
                              url,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                    ),

                    // ✅ Play icon cho video
                    if (isVideo && !isLast)
                      const Positioned.fill(
                        child: Center(
                          child: Icon(
                            Icons.play_circle_filled,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),

                    // ✅ Overlay số lượng còn lại (nếu là ảnh thứ 3 và còn nhiều hơn)
                    if (isLast)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_photo_alternate,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '+$remainingCount',
                                  style: const TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ✅ Kiểm tra URL có phải video không
  bool _isVideoUrl(String url) {
    final videoExtensions = ['.mp4', '.mov', '.avi', '.mkv', '.webm'];
    return videoExtensions.any((ext) => url.toLowerCase().contains(ext));
  }

  // ✅ Widget thumbnail cho video (chỉ dùng cho mobile, không ảnh hưởng web)
  Widget _buildVideoThumbnail(String url) {
    if (kIsWeb) {
      // Web: hiển thị placeholder đơn giản
      return Container(
        width: 80,
        height: 80,
        color: Colors.black87,
        child: const Center(
          child: Icon(Icons.videocam, color: Colors.white, size: 32),
        ),
      );
    }

    // Mobile: sử dụng VideoThumbnailWidget
    return _VideoThumbnailWidget(url: url);
  }

  /// ✅ Hiển thị popup xem media (ảnh/video)
  void _showMediaViewer(
    BuildContext context,
    String userName,
    List<String> mediaUrls,
    int initialIndex,
  ) {
    showDialog(
      context: context,
      builder: (context) => _MediaViewerDialog(
        userName: userName,
        mediaUrls: mediaUrls,
        initialIndex: initialIndex,
      ),
    );
  }
}

/// ✅ Dialog xem media với PageView và video player
class _MediaViewerDialog extends StatefulWidget {
  final String userName;
  final List<String> mediaUrls;
  final int initialIndex;

  const _MediaViewerDialog({
    required this.userName,
    required this.mediaUrls,
    required this.initialIndex,
  });

  @override
  State<_MediaViewerDialog> createState() => _MediaViewerDialogState();
}

class _MediaViewerDialogState extends State<_MediaViewerDialog> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _isVideoUrl(String url) {
    final videoExtensions = ['.mp4', '.mov', '.avi', '.mkv', '.webm'];
    return videoExtensions.any((ext) => url.toLowerCase().contains(ext));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(0),
      child: Stack(
        children: [
          // ✅ PageView hiển thị media
          PageView.builder(
            controller: _pageController,
            itemCount: widget.mediaUrls.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final url = widget.mediaUrls[index];
              final isVideo = _isVideoUrl(url);

              return Center(
                child: isVideo
                    ? _buildVideoPlayer(url)
                    : _buildImageViewer(url),
              );
            },
          ),

          // ✅ Header: Tên user + số thứ tự
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.userName,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      '${_currentIndex + 1}/${widget.mediaUrls.length}',
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ✅ Nút đóng
          Positioned(
            top: 8,
            right: 8,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
              ),
            ),
          ),

          // ✅ Indicator dots ở dưới (nếu có nhiều ảnh)
          if (widget.mediaUrls.length > 1)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.mediaUrls.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageViewer(String url) {
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4.0,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, color: Colors.white54, size: 64),
                SizedBox(height: 12),
                Text(
                  'Không thể tải ảnh',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoPlayer(String url) {
    // ✅ Web: hiển thị placeholder (không support video_player trên web review)
    if (kIsWeb) {
      return Center(
        child: Container(
          color: Colors.black87,
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_circle_outline, color: Colors.white, size: 80),
                SizedBox(height: 16),
                Text(
                  'Video Player',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Video playback trên web đang được phát triển',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 12,
                      color: Colors.white54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ✅ Mobile: sử dụng VideoPlayerWidget
    return _VideoPlayerWidget(url: url);
  }
}

/// ✅ Widget thumbnail cho video - hiển thị frame đầu + play button
class _VideoThumbnailWidget extends StatefulWidget {
  final String url;

  const _VideoThumbnailWidget({required this.url});

  @override
  State<_VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<_VideoThumbnailWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeThumbnail();
  }

  Future<void> _initializeThumbnail() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await _controller.initialize();
      // Không auto play, chỉ load frame đầu
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        width: 80,
        height: 80,
        color: Colors.black87,
        child: const Center(
          child: Icon(Icons.error_outline, color: Colors.white54, size: 24),
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        width: 80,
        height: 80,
        color: Colors.black87,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    // Hiển thị frame đầu của video với play button
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video frame
          VideoPlayer(_controller),
          // Semi-transparent overlay
          Container(color: Colors.black.withOpacity(0.2)),
          // Play button ở giữa
          const Center(
            child: Icon(
              Icons.play_circle_filled,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ Widget phát video cho mobile (không ảnh hưởng web)
class _VideoPlayerWidget extends StatefulWidget {
  final String url;

  const _VideoPlayerWidget({required this.url});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  // ✅ Static cache để lưu video controllers đã initialize
  static final Map<String, VideoPlayerController> _videoCache = {};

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
      // ✅ Kiểm tra cache trước
      if (_videoCache.containsKey(widget.url)) {
        _controller = _videoCache[widget.url]!;
        // Controller đã có sẵn, chỉ cần reset vị trí
        await _controller.seekTo(Duration.zero);
        setState(() {
          _isInitialized = true;
        });
        debugPrint('🎬 Video loaded from cache: ${widget.url}');
      } else {
        // ✅ Chưa có trong cache, initialize mới
        _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
        await _controller.initialize();
        // Lưu vào cache
        _videoCache[widget.url] = _controller;
        setState(() {
          _isInitialized = true;
        });
        debugPrint('🎬 Video initialized and cached: ${widget.url}');
      }
    } catch (e) {
      setState(() {
        _hasError = true;
      });
      debugPrint('❌ Video initialization error: $e');
    }
  }

  @override
  void dispose() {
    // ✅ KHÔNG dispose controller vì đang cache
    // Chỉ pause nếu đang play
    if (_controller.value.isPlaying) {
      _controller.pause();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white54, size: 64),
            const SizedBox(height: 12),
            const Text(
              'Không thể tải video',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.url,
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 10,
                color: Colors.white38,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }

    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_controller.value.isPlaying) {
            _controller.pause();
          } else {
            _controller.play();
          }
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          // Play/Pause overlay
          if (!_controller.value.isPlaying)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Icon(
                  Icons.play_circle_filled,
                  color: Colors.white,
                  size: 80,
                ),
              ),
            ),
          // Progress indicator
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Color(0xFF00B9F2),
                bufferedColor: Colors.white38,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
