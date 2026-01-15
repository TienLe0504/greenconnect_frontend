// lib/features/15_ProductDetail/ListReviewProduct.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/utils/responsive_breakpoints.dart'
    as responsive;
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_state.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:green_connect/features/15_ProductDetail/LoadingReviewList.dart';
import 'package:intl/intl.dart';

class ListReviewProduct extends StatelessWidget {
  final GlobalKey reviewTitleKey; // ✅ Key để scroll đến tiêu đề
  final double?
  productAverageRating; // ✅ Rating từ Product Entity (source of truth)
  final int? productTotalReviews; // ✅ Total reviews từ Product Entity

  const ListReviewProduct({
    Key? key,
    required this.reviewTitleKey, // ✅ Nhận key từ parent
    this.productAverageRating, // ✅ Optional - nếu null thì dùng từ state
    this.productTotalReviews, // ✅ Optional - nếu null thì dùng từ state
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductReviewCubit, ProductReviewState>(
      builder: (context, state) {
        // ✅ Initial loading - hiển thị loading toàn bộ
        if (state is ProductReviewLoading) {
          return Container(
            color: Colors.white,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header cố định với key
                Text(
                  'Đánh giá sản phẩm',
                  key: reviewTitleKey, // ✅ Gắn key vào tiêu đề
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 24),
                // Loading skeleton
                const LoadingReviewList(),
              ],
            ),
          );
        }

        if (state is ProductReviewError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Text(
                'Lỗi: ${state.message}',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          );
        }

        if (state is ProductReviewLoaded) {
          // ✅ Sử dụng rating từ Product Entity nếu được truyền vào (đồng bộ với mobile)
          // Nếu không có thì tính từ reviews hiện tại (backward compatible)
          final averageRating =
              productAverageRating ?? _calculateAverageRating(state.reviews);
          final totalReviews = productTotalReviews ?? state.totalElements;

          return _ReviewContent(
            reviews: state.reviews,
            averageRating: averageRating,
            totalReviews: totalReviews,
            currentPage: state.currentPage + 1, // Backend trả về 0-indexed
            totalPages: state.totalPages,
            hasMoreData: state.hasMoreData,
            selectedRating: state.selectedRating,
            hasComment: state.hasComment,
            hasMedia: state.hasMedia,
            sortBy: state.sortBy,
            reviewTitleKey: reviewTitleKey,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  // Helper để tính average rating
  double _calculateAverageRating(List<ProductReviewResponse> reviews) {
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<int>(0, (acc, review) => acc + review.rating);
    return sum / reviews.length;
  }
}

class _ReviewContent extends StatefulWidget {
  final List<ProductReviewResponse> reviews;
  final double averageRating;
  final int totalReviews;
  final int currentPage;
  final int totalPages;
  final bool hasMoreData;
  final int? selectedRating;
  final bool? hasComment;
  final bool? hasMedia;
  final String? sortBy;
  final GlobalKey reviewTitleKey;

  const _ReviewContent({
    required this.reviews,
    required this.averageRating,
    required this.totalReviews,
    required this.currentPage,
    required this.totalPages,
    required this.hasMoreData,
    this.selectedRating,
    this.hasComment,
    this.hasMedia,
    this.sortBy,
    required this.reviewTitleKey,
  });

  @override
  State<_ReviewContent> createState() => _ReviewContentState();
}

class _ReviewContentState extends State<_ReviewContent> {
  // Track current filter state
  late int? _selectedRating;
  late bool? _hasComment;
  late bool? _hasMedia;
  late String? _sortBy;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.selectedRating;
    _hasComment = widget.hasComment;
    _hasMedia = widget.hasMedia;
    _sortBy = widget.sortBy;
  }

  @override
  void didUpdateWidget(_ReviewContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selectedRating = widget.selectedRating;
    _hasComment = widget.hasComment;
    _hasMedia = widget.hasMedia;
    _sortBy = widget.sortBy;
  }

  // Helper để xác định filter nào đang active
  String _getCurrentFilterKey() {
    if (_hasMedia == true) return 'with_media';
    if (_hasComment == true) return 'with_comment';
    if (_sortBy == 'rating_desc') return 'star_desc';
    if (_sortBy == 'rating_asc') return 'star_asc';
    return 'all';
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = widget.totalPages;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Tiêu đề - LUÔN HIỂN THỊ với key
          Text(
            'Đánh giá sản phẩm',
            key: widget.reviewTitleKey, // ✅ Gắn key
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontFamily: 'Montserrat',
            ),
          ),

          const SizedBox(height: 10),

          // ✅ Dòng số sao và bộ lọc - LUÔN HIỂN THỊ
          _buildRatingAndFilters(context),

          const SizedBox(height: 24),

          // ✅ Phần danh sách - THAY ĐỔI THEO TRẠNG THÁI
          BlocBuilder<ProductReviewCubit, ProductReviewState>(
            builder: (context, state) {
              // Nếu đang loading - hiển thị skeleton
              if (state is ProductReviewLoading) {
                return const LoadingReviewList();
              }

              // Hiển thị danh sách bình thường
              if (widget.reviews.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Text(
                      'Chưa có đánh giá nào',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: widget.reviews
                    .map((review) => _ReviewItem(review: review))
                    .toList(),
              );
            },
          ),

          const SizedBox(height: 24),

          // ✅ Phân trang - LUÔN HIỂN THỊ (nếu có nhiều trang)
          if (totalPages > 1) _buildPagination(context, totalPages),
        ],
      ),
    );
  }

  Widget _buildRatingAndFilters(BuildContext context) {
    final screenWidth = responsive.ResponsiveBreakpoints.getScreenWidth(
      context,
    );
    final isSmallTablet = screenWidth < 950; // Tablet nhỏ hoặc mobile
    final isExtraSmallMobile = screenWidth < 505; // Mobile rất nhỏ

    if (isSmallTablet) {
      // ✅ Mobile/Small Tablet layout: Vertical stack
      if (isExtraSmallMobile) {
        // ✅ EXTRA SMALL MOBILE (<505px): Đảm bảo scroll ngang hoạt động
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Rating row (luôn ở trên)
            Row(
              children: [
                Text(
                  widget.averageRating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFA500),
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(width: 8),
                ...List.generate(5, (index) {
                  return Icon(
                    index < widget.averageRating.floor()
                        ? Icons.star
                        : (index < widget.averageRating
                              ? Icons.star_half
                              : Icons.star_border),
                    color: const Color(0xFFFFA500),
                    size: 20,
                  );
                }),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '(${widget.totalReviews} đánh giá)',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // const SizedBox(height: 16),

            // ✅ Filter buttons - Wrap để xuống hàng bình thường
            Wrap(
              spacing: 6.0,
              runSpacing: 6.0,
              children: [
                _buildFilterButton(context, 'Tất cả', 'all'),
                _buildFilterButton(context, 'Sao tăng', 'star_asc'),
                _buildFilterButton(context, 'Sao giảm', 'star_desc'),
                _buildFilterButton(context, 'Có bình luận', 'with_comment'),
                _buildFilterButton(context, 'Có ảnh/video', 'with_media'),
              ],
            ),
          ],
        );
      } else {
        // ✅ NORMAL MOBILE (505-950px): Layout cũ
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Rating row (luôn ở trên)
            Row(
              children: [
                Text(
                  widget.averageRating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFA500),
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(width: 8),
                ...List.generate(5, (index) {
                  return Icon(
                    index < widget.averageRating.floor()
                        ? Icons.star
                        : (index < widget.averageRating
                              ? Icons.star_half
                              : Icons.star_border),
                    color: const Color(0xFFFFA500),
                    size: 20,
                  );
                }),
                const SizedBox(width: 8),
                Text(
                  '(${widget.totalReviews} đánh giá)',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            // const SizedBox(height: 16),

            // ✅ Filter buttons (xuống hàng dưới)
            Wrap(
              spacing: 6.0,
              runSpacing: 6.0,
              children: [
                _buildFilterButton(context, 'Tất cả', 'all'),
                _buildFilterButton(context, 'Sao tăng', 'star_asc'),
                _buildFilterButton(context, 'Sao giảm', 'star_desc'),
                _buildFilterButton(context, 'Có bình luận', 'with_comment'),
                _buildFilterButton(context, 'Có ảnh/video', 'with_media'),
              ],
            ),
          ],
        );
      }
    } else {
      // ✅ Desktop/Large Tablet layout: Horizontal
      return Row(
        children: [
          // ✅ Số sao và biểu tượng
          Row(
            children: [
              Text(
                widget.averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFFA500),
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(width: 8),
              ...List.generate(5, (index) {
                return Icon(
                  index < widget.averageRating.floor()
                      ? Icons.star
                      : (index < widget.averageRating
                            ? Icons.star_half
                            : Icons.star_border),
                  color: const Color(0xFFFFA500),
                  size: 20,
                );
              }),
              const SizedBox(width: 8),
              Text(
                '(${widget.totalReviews} đánh giá)',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(width: 24),
          // ✅ Các nút lọc
          Expanded(
            child: Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: [
                _buildFilterButton(context, 'Tất cả', 'all'),
                _buildFilterButton(context, 'Sao tăng', 'star_asc'),
                _buildFilterButton(context, 'Sao giảm', 'star_desc'),
                _buildFilterButton(context, 'Có bình luận', 'with_comment'),
                _buildFilterButton(context, 'Có ảnh/video', 'with_media'),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildFilterButton(
    BuildContext context,
    String label,
    String filterKey,
  ) {
    final isSelected = _getCurrentFilterKey() == filterKey;
    final screenWidth = responsive.ResponsiveBreakpoints.getScreenWidth(
      context,
    );

    // ✅ Scale xuống mạnh hơn khi màn hình < 600px để scroll ngang hoạt động tốt
    final double scale;
    final double horizontalPadding;
    final double verticalPadding;
    final double fontSize;

    if (screenWidth < 593) {
      // Rất nhỏ (ví dụ: mobile màn hình nhỏ)
      scale = 0.85;
      horizontalPadding = 13.0;
      verticalPadding = 11.0;
      fontSize = 12.0;
    } else if (screenWidth < 680) {
      // Nhỏ (ví dụ: mobile màn hình lớn)
      scale = 0.95;
      horizontalPadding = 14.0;
      verticalPadding = 7.0;
      fontSize = 12.5;
    } else {
      // Lớn (ví dụ: tablet/desktop)
      scale = 1.0;
      horizontalPadding = 16.0;
      verticalPadding = 8.0;
      fontSize = 14.0;
    }

    return InkWell(
      onTap: () {
        // Map filter key to API parameters
        int? rating;
        bool? hasComment;
        bool? hasMedia;
        String? sortBy;

        switch (filterKey) {
          case 'all':
            // Reset all filters
            break;
          case 'star_asc':
            sortBy = 'rating_asc';
            break;
          case 'star_desc':
            sortBy = 'rating_desc';
            break;
          case 'with_comment':
            hasComment = true;
            break;
          case 'with_media':
            hasMedia = true;
            break;
        }

        // Instant UI update
        setState(() {
          _selectedRating = rating;
          _hasComment = hasComment;
          _hasMedia = hasMedia;
          _sortBy = sortBy;
        });

        // Call cubit with filter
        context.read<ProductReviewCubit>().loadReviewsWithFilter(
          rating: rating,
          hasComment: hasComment,
          hasMedia: hasMedia,
          sortBy: sortBy,
        );
      },
      child: Transform.scale(
        scale: scale,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color.fromARGB(255, 0, 185, 242)
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? const Color.fromARGB(255, 0, 185, 242)
                  : Colors.grey[300]!,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black87,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPagination(BuildContext context, int totalPages) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ✅ Nút Previous
        IconButton(
          onPressed: widget.currentPage > 1
              ? () => _goToPageWithScroll(context, widget.currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
          color: widget.currentPage > 1
              ? const Color.fromARGB(255, 0, 185, 242)
              : Colors.grey,
        ),

        const SizedBox(width: 16),

        // ✅ Số trang
        ...List.generate(totalPages, (index) {
          final page = index + 1;
          final isCurrentPage = page == widget.currentPage;

          // Hiển thị tối đa 5 trang
          if (totalPages <= 5 ||
              page == 1 ||
              page == totalPages ||
              (page >= widget.currentPage - 1 &&
                  page <= widget.currentPage + 1)) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () => _goToPageWithScroll(context, page),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isCurrentPage
                        ? const Color.fromARGB(255, 0, 185, 242)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCurrentPage
                          ? const Color.fromARGB(255, 0, 185, 242)
                          : Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$page',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isCurrentPage ? Colors.white : Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ),
            );
          } else if (page == widget.currentPage - 2 ||
              page == widget.currentPage + 2) {
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text('...', style: TextStyle(fontSize: 16)),
            );
          }
          return const SizedBox.shrink();
        }),

        const SizedBox(width: 16),

        // ✅ Nút Next
        IconButton(
          onPressed: widget.currentPage < totalPages
              ? () => _goToPageWithScroll(context, widget.currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
          color: widget.currentPage < totalPages
              ? const Color.fromARGB(255, 0, 185, 242)
              : Colors.grey,
        ),
      ],
    );
  }

  // ✅ Helper function: Chuyển trang + scroll lên tiêu đề
  void _goToPageWithScroll(BuildContext context, int page) {
    // Check nếu trang khác với trang hiện tại
    if (page == widget.currentPage) return;

    // Gọi cubit để load trang mới với filter hiện tại
    final cubit = context.read<ProductReviewCubit>();
    final state = cubit.state;

    if (state is ProductReviewLoaded) {
      // Load với filter hiện tại
      cubit.loadReviewsWithFilter(
        rating: state.selectedRating,
        hasComment: state.hasComment,
        hasMedia: state.hasMedia,
        sortBy: state.sortBy,
      );
    }

    // Scroll lên tiêu đề "Đánh giá sản phẩm"
    Future.delayed(const Duration(milliseconds: 100), () {
      Scrollable.ensureVisible(
        widget.reviewTitleKey.currentContext!,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.1, // Đưa lên gần đầu màn hình (10% từ top)
      );
    });
  }
}

class _ReviewItem extends StatelessWidget {
  final ProductReviewResponse review;

  const _ReviewItem({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // color: Colors.grey[50],
        // borderRadius: BorderRadius.circular(12),
        // border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Avatar bên trái (hoặc default nếu null)
          CircleAvatar(
            radius: 24,
            backgroundColor: review.avatarUrl != null
                ? Colors.grey[300]
                : const Color.fromARGB(255, 0, 185, 242),
            backgroundImage: review.avatarUrl != null
                ? NetworkImage(review.avatarUrl!)
                : null,
            child: review.avatarUrl == null
                ? const Text(
                    'U',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 16),

          // ✅ Nội dung bên phải
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên người dùng
                Text(
                  review.fullName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                  ),
                ),

                const SizedBox(height: 4),

                // Số sao
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < review.rating ? Icons.star : Icons.star_border,
                      color: const Color(0xFFFFA500),
                      size: 16,
                    );
                  }),
                ),

                const SizedBox(height: 8),

                // Ngày tháng năm
                Text(
                  DateFormat('dd/MM/yyyy').format(review.reviewTime),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontFamily: 'Montserrat',
                  ),
                ),

                const SizedBox(height: 12),

                // Bình luận
                if (review.comment != null && review.comment!.isNotEmpty)
                  Text(
                    review.comment!,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      fontFamily: 'Montserrat',
                      height: 1.5,
                    ),
                  ),

                // Ảnh/video
                if (review.mediaList != null &&
                    review.mediaList!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildMediaGallery(review.mediaList!),
                ],

                // ✅ Shop reply
                if (review.hasShopReply) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[100]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.store,
                              size: 16,
                              color: Color.fromARGB(255, 0, 185, 242),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Phản hồi: ${review.replierName ?? "Shop"}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color.fromARGB(255, 0, 185, 242),
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat(
                                'dd/MM/yyyy',
                              ).format(review.shopReplyAt!),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          review.shopReplyContent ?? '',
                          softWrap: true,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            fontFamily: 'Montserrat',
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaGallery(List<MediaInfo> mediaList) {
    final displayMedia = mediaList.take(4).toList(); // Tối đa 4 items

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: displayMedia.map((media) {
          final isVideo = media.mediaType == 'VIDEO';

          return Container(
            margin: const EdgeInsets.only(right: 8),
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: isVideo
                  ? Stack(
                      children: [
                        Container(
                          color: Colors.black87,
                          child: const Center(
                            child: Icon(
                              Icons.play_circle_outline,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Image.network(
                      media.mediaUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
