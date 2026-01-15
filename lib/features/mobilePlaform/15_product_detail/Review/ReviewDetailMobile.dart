import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/domain/entities/review_entity.dart';

/// Widget hiển thị chi tiết từng review item
class ReviewDetailMobile extends StatelessWidget {
  final Review review;

  const ReviewDetailMobile({Key? key, required this.review}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(review.userAvatar),
            backgroundColor: Colors.grey[300],
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên người dùng
                Text(
                  review.userName,
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 6),

                // Rating stars
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < review.rating.floor()
                          ? Icons.star
                          : Icons.star_border,
                      color: const Color(0xFFFFA500),
                      size: 16,
                    );
                  }),
                ),
                const SizedBox(height: 10),

                // Comment (không giới hạn số dòng)
                Text(
                  review.comment,
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF424242),
                    height: 1.5,
                  ),
                ),

                // Media (ảnh và video)
                if (review.mediaUrls.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildMediaGrid(review.mediaUrls),
                ],

                const SizedBox(height: 12),

                // Thời gian đánh giá
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(review.createdAt),
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build media grid (tối đa 4: 3 ảnh + 1 video hoặc 4 ảnh)
  Widget _buildMediaGrid(List<String> mediaUrls) {
    // Phân loại media
    final images = <String>[];
    final videos = <String>[];

    for (var url in mediaUrls) {
      if (url.toLowerCase().endsWith('.mp4') ||
          url.toLowerCase().endsWith('.mov') ||
          url.toLowerCase().endsWith('.avi') ||
          url.toLowerCase().contains('video')) {
        videos.add(url);
      } else {
        images.add(url);
      }
    }

    // Chọn tối đa 3 ảnh và 1 video
    final displayImages = images.take(3).toList();
    final displayVideo = videos.isNotEmpty ? videos.first : null;

    final List<Widget> mediaWidgets = [];

    // Thêm ảnh
    for (var imageUrl in displayImages) {
      mediaWidgets.add(_buildImageItem(imageUrl));
    }

    // Thêm video nếu có và còn chỗ
    if (displayVideo != null && mediaWidgets.length < 4) {
      mediaWidgets.add(_buildVideoItem(displayVideo));
    }

    // Hiển thị grid 2 cột nếu nhiều hơn 2 item
    if (mediaWidgets.length > 2) {
      return Wrap(spacing: 8, runSpacing: 8, children: mediaWidgets);
    }

    // Hiển thị row nếu 1-2 items
    return Row(
      children: mediaWidgets
          .map(
            (widget) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: widget,
            ),
          )
          .toList(),
    );
  }

  Widget _buildImageItem(String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Icon(Icons.image, color: Colors.grey),
            );
          },
        ),
      ),
    );
  }

  Widget _buildVideoItem(String videoUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Thumbnail (có thể dùng video_thumbnail package)
            Container(
              color: Colors.grey[300],
              child: const Icon(Icons.videocam, color: Colors.grey, size: 32),
            ),
            // Play icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
