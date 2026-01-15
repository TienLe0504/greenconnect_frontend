// lib/features/13_account/form_order/widgets_order/order_card_widgets/ReviewDisplay.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

class ReviewDisplay extends StatelessWidget {
  final List<dynamic> reviews;

  const ReviewDisplay({Key? key, required this.reviews}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(left: 96, top: 16, bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Đánh giá của bạn',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 12),
          ...reviews.map((review) {
            return _buildReviewItem(context, review);
          }),
        ],
      ),
    );
  }

  Widget _buildReviewItem(BuildContext context, Map<String, dynamic> review) {
    final rating = review['rating'] as int? ?? 0;
    final comment = review['comment'] as String? ?? '';
    final reviewTime = review['reviewTime'] as String? ?? '';
    final mediaList = review['mediaList'] as List<dynamic>? ?? [];
    final shopReply = review['shopReply'] as Map<String, dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rating stars
        Row(
          children: [
            ...List.generate(5, (index) {
              return Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 20,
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
          ],
        ),
        const SizedBox(height: 8),

        // Comment
        if (comment.isNotEmpty)
          Text(
            comment,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Montserrat',
              height: 1.4,
            ),
          ),

        // Media (images/videos)
        if (mediaList.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: mediaList.map((media) {
              final mediaUrl = media['mediaUrl'] as String? ?? '';
              final mediaType = (media['mediaType'] as String? ?? 'IMAGE')
                  .toUpperCase();

              // ✅ Tạo thumbnail URL cho video từ Cloudinary
              String displayUrl = mediaUrl;
              if (mediaType == 'VIDEO' &&
                  mediaUrl.contains('cloudinary.com') &&
                  mediaUrl.contains('/video/upload/')) {
                // Cloudinary video thumbnail: /video/upload/ → /video/upload/so_0,f_jpg/
                // Đổi đuôi .mp4/.mov... thành .jpg
                String thumbnailUrl = mediaUrl.replaceFirst(
                  '/video/upload/',
                  '/video/upload/so_0,f_jpg/',
                );
                // Thay thế extension video bằng .jpg
                thumbnailUrl = thumbnailUrl.replaceAll(
                  RegExp(r'\.(mp4|mov|avi|mkv|webm)$', caseSensitive: false),
                  '.jpg',
                );
                displayUrl = thumbnailUrl;
              }

              return GestureDetector(
                onTap: () {
                  _showMediaViewer(context, mediaUrl, mediaType);
                },
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // ✅ Hiển thị thumbnail (cho cả ảnh và video)
                        Image.network(
                          displayUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey[300],
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[700],
                              child: Center(
                                child: Icon(
                                  mediaType == 'VIDEO'
                                      ? Icons.videocam
                                      : Icons.broken_image,
                                  color: Colors.white.withOpacity(0.8),
                                  size: 32,
                                ),
                              ),
                            );
                          },
                        ),
                        // ✅ Play icon overlay cho video
                        if (mediaType == 'VIDEO')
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
              );
            }).toList(),
          ),
        ],

        // Shop reply
        if (shopReply != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.store, size: 16, color: Colors.grey.shade700),
                    const SizedBox(width: 6),
                    Text(
                      'Phản hồi từ shop',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  shopReply['content'] as String? ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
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

  void _showMediaViewer(
    BuildContext context,
    String mediaUrl,
    String mediaType,
  ) {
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
}

// 🎬 Video Player Dialog (Copy from message_bubble.dart)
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
