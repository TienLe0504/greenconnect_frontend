// lib/features/2_products/widgets/ProductCardReview.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/presentation/utils/formatters.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/core/widgets/cart_quantity_button.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

/// ProductCardReview - Card hiển thị review sản phẩm theo layout ảnh
/// Layout:
/// - Hàng 1: Avatar + Tên + Ngày bình luận (từ product.topReview)
/// - Hàng 2: Ảnh review căn tràn (từ product.topReview.reviewMedias)
/// - Hàng 3: Ảnh sản phẩm nhỏ + Tên + Giá (format Việt Nam: 1.000.000đ)
/// - Nút + góc phải dưới (như ProductCard)
/// - Icon yêu thích góc phải trên khi hover (như ProductCard)
/// ✅ Sử dụng dữ liệu mock nếu topReview null (graceful degradation)
class ProductCardReview extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;

  const ProductCardReview({
    super.key,
    required this.product,
    this.onTap,
    this.onWishlistTap,
  });

  @override
  State<ProductCardReview> createState() => _ProductCardReviewState();
}

class _ProductCardReviewState extends State<ProductCardReview> {
  bool _isHovered = false;

  // 💖 Handle favorite toggle with Optimistic UI
  Future<void> _handleFavoriteToggle(BuildContext context) async {
    // ✅ Kiểm tra đăng nhập và role customer
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      // Chưa đăng nhập → không làm gì
      return;
    }

    // ✅ Kiểm tra role - chỉ CUSTOMER mới được thêm yêu thích
    if (authState.user.primaryRole != 'CUSTOMER') {
      // Không phải customer → không làm gì
      return;
    }

    final favoritesCubit = context.read<FavoritesCubit>();
    try {
      await favoritesCubit.toggleFavorite(widget.product.id);
    } catch (e) {
      if (mounted) {
        final errorMessage = ErrorMessageExtractor.extractMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Giới hạn 20 sản phẩm yêu thích'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight:
                420, // ✅ Tổng: ~60px (reviewer) + 280px (ảnh) + 80px (product) = 420px
            maxHeight: 420, // ✅ Cố định chiều cao để đồng nhất
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade300, // ✅ Viền xám mỏng
              width: 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Stack(
              children: [
                // Content chính
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildReviewerInfoSection(),
                    _buildReviewImageSection(),
                    _buildProductInfoSection(),
                  ],
                ),

                // Icon yêu thích góc phải trên (BlocBuilder tự quản lý hiển/ẩn)
                _buildWishlistIcon(),

                // Nút + góc phải dưới của card
                _buildAddToCartButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Hàng 1: Avatar + Tên người bình luận + Ngày tháng (luôn hiển thị, dùng mock data nếu null)
  Widget _buildReviewerInfoSection() {
    // ✅ Sử dụng dữ liệu thật từ product.topReview hoặc mock data
    final topReview = widget.product.topReview;
    final displayName = topReview?.user.fullName ?? 'Khách hàng ẩn danh';
    final displayDate =
        topReview?.createdAt ??
        DateTime.now().subtract(const Duration(days: 3));
    final displayComment =
        topReview?.comment ?? 'Sản phẩm tuyệt vời! Rất đáng mua 👍';

    // We'll create a 2-row layout:
    // Row 1: avatar (left) + name (right)
    // Row 2: date on the left under the name, comment as its own row aligned under the name
    // To align the date and comment under the name, we use a Row with a fixed-width spacer equal to avatar+gap.
    const avatarSize = 32.0; // 2 * radius (16)
    const gap = 10.0;

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(
        12,
        12,
        8,
        8,
      ), // ✅ Giảm padding phải xuống 8px
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: avatar + name
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ Avatar với ảnh thật hoặc initial
              (topReview != null && topReview.user.avatarUrl != null)
                  ? CircleAvatar(
                      radius: avatarSize / 2,
                      backgroundImage: NetworkImage(topReview.user.avatarUrl!),
                      backgroundColor: Colors.grey.shade200,
                    )
                  : CircleAvatar(
                      radius: avatarSize / 2,
                      backgroundColor: Colors.yellow.shade700,
                      child: Text(
                        displayName.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              const SizedBox(width: gap),
              Expanded(
                child: Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          // ✅ Giảm khoảng cách giữa tên và ngày
          const SizedBox(height: 2),
          // Row 2: date then comment under the name (aligned by leading spacer)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // spacer to leave space for avatar
              SizedBox(width: avatarSize + gap),
              // date + comment column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatDate(displayDate),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4), // ✅ Giảm từ 8 → 4
                    Text(
                      displayComment,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade800,
                        fontFamily: 'Montserrat',
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ Hàng 2: Ảnh hoặc Video review căn tràn (phân biệt IMAGE/VIDEO từ topReview.reviewMedias)
  Widget _buildReviewImageSection() {
    // ✅ Sử dụng media thật từ topReview hoặc ảnh giả
    final topReview = widget.product.topReview;
    final hasReviewMedias =
        topReview?.reviewMedias != null && topReview!.reviewMedias.isNotEmpty;

    // ✅ Lấy media đầu tiên nếu có
    final firstMedia = hasReviewMedias ? topReview.reviewMedias.first : null;
    final isVideo = firstMedia?.mediaType == 'VIDEO';
    final mediaUrl =
        firstMedia?.mediaUrl ??
        'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80'; // ảnh trái cây đẹp fallback

    return Container(
      height: 260, // ✅ Fixed height cho review media section
      width: double.infinity,
      clipBehavior: Clip.hardEdge, // ✅ Đảm bảo video không overflow
      decoration: const BoxDecoration(),
      child: isVideo && firstMedia != null
          ? _ReviewVideoPlayer(videoUrl: mediaUrl)
          : Image.network(
              mediaUrl,
              fit: BoxFit.cover, // ✅ Cover để lấp đầy không gian, crop nếu cần
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey.shade100,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                      color: const Color.fromARGB(255, 39, 29, 146),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey.shade400,
                      size: 60,
                    ),
                  ),
                );
              },
            ),
    );
  }

  // ✅ Hàng 3: Ảnh sản phẩm nhỏ bên trái + Tên + Giá (giá đã giảm)
  Widget _buildProductInfoSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        12,
        12,
        12,
        12,
      ), // ✅ Giảm padding phải xuống 12px để text có nhiều không gian hơn
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center, // ✅ Center để căn giữa
        children: [
          // Ảnh sản phẩm nhỏ
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 246, 253, 255),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                widget.product.mainImageUrl ??
                    'https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.image_not_supported,
                    color: Colors.grey.shade400,
                    size: 30,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Tên sản phẩm và giá
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tên sản phẩm
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    height: 1.3,
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Giá (chỉ hiển thị giá đã giảm) - ✅ Format tiền Việt Nam
                Text(
                  formatVietnameseCurrency(widget.product.discountedPrice),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 194, 37, 37),
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Icon yêu thích: hiện luôn nếu đã yêu thích, ẩn nếu chưa (chỉ hiện khi hover)
  Widget _buildWishlistIcon() {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, favState) {
        final isFavorited = favState is FavoritesLoaded
            ? favState.isFavorite(widget.product.id)
            : false;

        // Hiện luôn nếu đã yêu thích, hoặc hiện khi hover (chưa yêu thích)
        final shouldShow = isFavorited || _isHovered;

        if (!shouldShow) return const SizedBox.shrink();

        return Positioned(
          top: 12,
          right: 12,
          child: GestureDetector(
            onTap: () => _handleFavoriteToggle(context),
            child: AnimatedScale(
              scale: _isHovered ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFE0F2F7),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  isFavorited ? Icons.favorite : Icons.favorite_border,
                  color: isFavorited
                      ? const Color.fromARGB(
                          255,
                          33,
                          51,
                          243,
                        ) // 💙 Màu xanh dương khi đã yêu thích
                      : const Color.fromARGB(
                          255,
                          33,
                          61,
                          243,
                        ).withOpacity(0.6), // Xanh nhạt khi chưa yêu thích
                  size: 22,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ✅ Nút + góc phải dưới - sử dụng CartQuantityButton để đồng bộ
  Widget _buildAddToCartButton() {
    return Positioned(
      bottom: 8,
      right: 8,
      child: CartQuantityButton(
        variantId: widget.product.variantId,
        productId: widget.product.id,
        stockQuantity: widget.product.stockQuantity,
        size: CartButtonSize.medium,
        showHoverText: true,
        isHovered: _isHovered,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Hôm nay';
    } else if (difference.inDays == 1) {
      return 'Hôm qua';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }
}

/// ✅ Widget hiển thị video review với auto-play (muted) và play/pause on tap
class _ReviewVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const _ReviewVideoPlayer({required this.videoUrl});

  @override
  State<_ReviewVideoPlayer> createState() => _ReviewVideoPlayerState();
}

class _ReviewVideoPlayerState extends State<_ReviewVideoPlayer> {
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
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _controller.initialize();
      await _controller.setLooping(true);
      await _controller.setVolume(0); // ✅ Mute by default
      await _controller.play(); // ✅ Auto-play
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _hasError = true);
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
    if (_hasError) {
      return Container(
        color: Colors.grey.shade200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.videocam_off, color: Colors.grey.shade400, size: 48),
              const SizedBox(height: 8),
              Text(
                'Không thể tải video',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        color: Colors.grey.shade100,
        child: const Center(
          child: CircularProgressIndicator(
            color: Color.fromARGB(255, 39, 29, 146),
          ),
        ),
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
        fit: StackFit.expand,
        children: [
          // ✅ Video player - Full width & height with cover fit (giống Image.network)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller.value.size.width,
              height: _controller.value.size.height,
              child: VideoPlayer(_controller),
            ),
          ),
          // ✅ Play/Pause icon overlay (show on pause)
          if (!_controller.value.isPlaying)
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          // ✅ Video indicator icon (góc trái trên)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Video',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
