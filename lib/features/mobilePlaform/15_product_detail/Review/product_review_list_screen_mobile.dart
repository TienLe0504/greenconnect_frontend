// lib/features/mobilePlaform/15_product_detail/Review/product_review_list_screen_mobile.dart

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_list_cubit.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_list_state.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart';
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/NavbarReviewMobile.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

/// 📱 Màn hình xem tất cả reviews cho mobile
///
/// Features:
/// - SWR Pattern: Load cache ngay, fetch server sau
/// - Scroll load more: 6 items/lần
/// - Filter: Tất cả, Có ảnh/video, Có bình luận, Sao tăng/giảm
/// - Skeleton loading khi chưa có data
/// - Shop reply với nền trắng chữ đen
/// - Media popup giống productDetailReviewMobile
class ProductReviewListScreenMobile extends StatelessWidget {
  final String productId;
  final int totalReviews;
  final double averageRating;

  const ProductReviewListScreenMobile({
    Key? key,
    required this.productId,
    required this.totalReviews,
    required this.averageRating,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MobileReviewListCubit(
        productId: productId,
        repository: context.read<ProductReviewRepository>(),
      )..loadInitialReviews(), // ✅ Load ngay khi mở
      child: _ProductReviewListScreenContent(
        totalReviews: totalReviews,
        averageRating: averageRating,
      ),
    );
  }
}

class _ProductReviewListScreenContent extends StatefulWidget {
  final int totalReviews;
  final double averageRating;

  const _ProductReviewListScreenContent({
    required this.totalReviews,
    required this.averageRating,
  });

  @override
  State<_ProductReviewListScreenContent> createState() =>
      _ProductReviewListScreenContentState();
}

class _ProductReviewListScreenContentState
    extends State<_ProductReviewListScreenContent> {
  final ScrollController _scrollController = ScrollController();
  String _currentFilter =
      'all'; // all, with_media, with_comment, star_asc, star_desc

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 📜 Scroll listener để load more
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more khi còn cách đáy 200px
      final cubit = context.read<MobileReviewListCubit>();
      cubit.loadMoreReviews();
    }
  }

  /// 🔍 Thay đổi filter
  void _onFilterChanged(String filterKey) {
    if (_currentFilter == filterKey) return;

    setState(() {
      _currentFilter = filterKey;
    });

    // Map filter key to API parameters (khớp với NavbarReviewMobile)
    int? rating;
    bool? hasComment;
    bool? hasMedia;
    String? sortBy;

    switch (filterKey) {
      case 'all':
        // Tất cả - không filter gì
        break;
      case 'rating_asc':
        sortBy = 'rating_asc';
        break;
      case 'rating_desc':
        sortBy = 'rating_desc';
        break;
      case 'with_comment':
        hasComment = true;
        break;
      case 'with_media':
        hasMedia = true;
        break;
    }

    // Apply filter
    context.read<MobileReviewListCubit>().applyFilter(
      rating: rating,
      hasComment: hasComment,
      hasMedia: hasMedia,
      sortBy: sortBy,
    );

    // Scroll to top
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MobileScaffold(
      appBar: NavbarReviewMobile(
        onBackPressed: () => Navigator.of(context).pop(),
        totalReviews: widget.totalReviews,
        selectedFilter: _currentFilter,
        onFilterChanged: _onFilterChanged,
      ),
      body: Column(
        children: [
          // Spacing cho navbar
          SizedBox(
            height:
                MediaQuery.of(context).padding.top +
                kToolbarHeight +
                40, // Navbar height + filter height
          ),

          // ✅ Review list với Pull-to-Refresh
          Expanded(
            child: BlocBuilder<MobileReviewListCubit, MobileReviewListState>(
              builder: (context, state) {
                // ⏳ Loading (chỉ khi chưa có data)
                if (state is MobileReviewListLoading) {
                  return _buildSkeletonList();
                }

                // ❌ Error
                if (state is MobileReviewListError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context
                                .read<MobileReviewListCubit>()
                                .loadInitialReviews();
                          },
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }

                // ✅ Loaded
                if (state is MobileReviewListLoaded) {
                  if (state.reviews.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.rate_review_outlined,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có đánh giá nào',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      // 🔄 Pull to refresh - Fetch lại tất cả pages đã load
                      await context
                          .read<MobileReviewListCubit>()
                          .forceRefreshAll();
                    },
                    color: const Color(0xFF263283),
                    backgroundColor: Colors.white,
                    child: Container(
                      color: Colors.white,
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        itemCount:
                            state.reviews.length + (state.hasMoreData ? 1 : 0),
                        itemBuilder: (context, index) {
                          // ✅ Load more indicator
                          if (index == state.reviews.length) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF263283),
                                ),
                              ),
                            );
                          }

                          // ✅ Review item
                          final review = state.reviews[index];
                          return _ReviewItemMobile(
                            review: review,
                            isLast: index == state.reviews.length - 1,
                          );
                        },
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 💀 Skeleton loading
  Widget _buildSkeletonList() {
    return Container(
      color: Colors.white,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: 6,
        itemBuilder: (context, index) {
          return _buildSkeletonItem();
        },
      ),
    );
  }

  Widget _buildSkeletonItem() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 150,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 100,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                // Media grid
                Row(
                  children: List.generate(
                    3,
                    (i) => Container(
                      width: 80,
                      height: 80,
                      margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 📝 Review Item Mobile (giống productDetailReviewMobile)
class _ReviewItemMobile extends StatelessWidget {
  final ProductReviewResponse review;
  final bool isLast;

  const _ReviewItemMobile({required this.review, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                          fontFamily: 'Montserrat',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
                    // Name + Rating
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.user.fullName,
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Stars
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < review.rating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber[700],
                          size: 16,
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Date
                    Text(
                      _formatDate(review.reviewTime.toIso8601String()),
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Comment
                    if (review.comment != null && review.comment!.isNotEmpty)
                      Text(
                        review.comment!,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),

                    // Media grid
                    if (review.mediaList != null &&
                        review.mediaList!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildMediaGrid(
                        context,
                        review.mediaList!.map((m) => m.mediaUrl).toList(),
                        review.user.fullName,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // ✅ Shop Reply (nền trắng chữ đen)
          if (review.shopReply != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              // decoration: BoxDecoration(
              //   color: Colors.white,
              //   borderRadius: BorderRadius.circular(8),
              //   border: Border.all(color: Colors.grey[300]!, width: 1),
              // ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.store, size: 16, color: Colors.grey[700]),
                      const SizedBox(width: 6),
                      const Text(
                        'Phản hồi từ Shop',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    review.shopReply!.content,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 13,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Divider
          if (!isLast) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.grey[200], height: 1),
          ],
        ],
      ),
    );
  }

  /// 📅 Format date
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  /// 🖼️ Media grid (giống productDetailReviewMobile)
  Widget _buildMediaGrid(
    BuildContext context,
    List<String> mediaUrls,
    String userName,
  ) {
    final displayCount = mediaUrls.length > 3 ? 3 : mediaUrls.length;
    final remainingCount = mediaUrls.length - 3;

    return SizedBox(
      height: 80,
      child: Row(
        children: [
          ...List.generate(displayCount, (index) {
            final url = mediaUrls[index];
            final isVideo = _isVideoUrl(url);

            return GestureDetector(
              onTap: () =>
                  _showMediaViewer(context, userName, mediaUrls, index),
              child: Container(
                width: 80,
                height: 80,
                margin: EdgeInsets.only(
                  right: index < displayCount - 1 ? 8 : 0,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!, width: 1),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Image or video thumbnail
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: isVideo
                          ? _buildVideoThumbnail(url)
                          : Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                    ),

                    // Video icon overlay
                    if (isVideo)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.play_circle_outline,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),

                    // Remaining count overlay (+N)
                    if (index == 2 && remainingCount > 0)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Center(
                          child: Text(
                            '+$remainingCount',
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 20,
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
          }),
        ],
      ),
    );
  }

  /// ✅ Check if URL is video
  bool _isVideoUrl(String url) {
    final videoExtensions = ['.mp4', '.mov', '.avi', '.mkv', '.webm'];
    return videoExtensions.any((ext) => url.toLowerCase().contains(ext));
  }

  /// ✅ Video thumbnail (giống productDetailReviewMobile)
  Widget _buildVideoThumbnail(String url) {
    if (kIsWeb) {
      return Container(
        width: 80,
        height: 80,
        color: Colors.black87,
        child: const Center(
          child: Icon(Icons.videocam, color: Colors.white, size: 32),
        ),
      );
    }
    return _VideoThumbnailWidget(url: url);
  }

  /// ✅ Show media viewer (giống productDetailReviewMobile)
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

// =====================================================
// ✅ Video Thumbnail Widget (Copy từ productDetailReviewMobile)
// =====================================================
class _VideoThumbnailWidget extends StatefulWidget {
  final String url;

  const _VideoThumbnailWidget({required this.url});

  @override
  State<_VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<_VideoThumbnailWidget> {
  // ✅ Static cache để lưu thumbnail controllers
  static final Map<String, VideoPlayerController> _thumbnailCache = {};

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
      // ✅ Kiểm tra cache trước
      if (_thumbnailCache.containsKey(widget.url)) {
        _controller = _thumbnailCache[widget.url]!;
        setState(() {
          _isInitialized = true;
        });
        debugPrint('🎬 Thumbnail loaded from cache: ${widget.url}');
      } else {
        // ✅ Chưa có trong cache, initialize mới
        _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
        await _controller.initialize();
        // Lưu vào cache
        _thumbnailCache[widget.url] = _controller;
        setState(() {
          _isInitialized = true;
        });
        debugPrint('🎬 Thumbnail initialized and cached: ${widget.url}');
      }
    } catch (e) {
      setState(() {
        _hasError = true;
      });
      debugPrint('❌ Thumbnail initialization error: $e');
    }
  }

  @override
  void dispose() {
    // ✅ KHÔNG dispose controller vì đang cache
    // Thumbnail sẽ được giữ lại để tái sử dụng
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

    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_controller),
          Container(
            color: Colors.black26,
            child: const Center(
              child: Icon(
                Icons.play_circle_outline,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// ✅ Media Viewer Dialog (Copy từ productDetailReviewMobile)
// =====================================================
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
              return _isVideoUrl(url)
                  ? _buildVideoPlayer(url)
                  : _buildImageViewer(url);
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 60,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black54, Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_currentIndex + 1}/${widget.mediaUrls.length}',
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          if (widget.mediaUrls.length > 1)
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.mediaUrls.length,
                  (index) => Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white38,
                    ),
                  ),
                ),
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
                SizedBox(height: 16),
                Text(
                  'Không thể tải ảnh',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoPlayer(String url) {
    if (kIsWeb) {
      return Center(
        child: Container(
          color: Colors.black87,
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.videocam, color: Colors.white54, size: 64),
                SizedBox(height: 16),
                Text(
                  'Video playback trên web\nđang được phát triển',
                  style: TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return _VideoPlayerWidget(url: url);
  }
}

// =====================================================
// ✅ Video Player Widget với Cache (Copy từ productDetailReviewMobile)
// =====================================================
class _VideoPlayerWidget extends StatefulWidget {
  final String url;

  const _VideoPlayerWidget({required this.url});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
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
      if (_videoCache.containsKey(widget.url)) {
        _controller = _videoCache[widget.url]!;
        await _controller.seekTo(Duration.zero);
        setState(() {
          _isInitialized = true;
        });
      } else {
        _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
        await _controller.initialize();
        _videoCache[widget.url] = _controller;
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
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
            const SizedBox(height: 16),
            const Text(
              'Không thể phát video',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isInitialized = false;
                });
                _initializeVideo();
              },
              child: const Text('Thử lại'),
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
          _controller.value.isPlaying
              ? _controller.pause()
              : _controller.play();
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            ),
          ),
          if (!_controller.value.isPlaying)
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.black38,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 50,
              ),
            ),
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
                backgroundColor: Colors.white24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
