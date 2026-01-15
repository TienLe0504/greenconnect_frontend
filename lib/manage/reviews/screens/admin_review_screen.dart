// lib/manage/reviews/screens/admin_review_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_state.dart';
import 'package:green_connect/BLoCPattern/core/requests/admin_review/admin_review_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_shop_reply_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

// Bảng màu
class _AdminColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color background = Color(0xFFFAFAFA);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
}

class AdminReviewScreen extends StatefulWidget {
  const AdminReviewScreen({Key? key}) : super(key: key);

  @override
  State<AdminReviewScreen> createState() => _AdminReviewScreenState();
}

class _AdminReviewScreenState extends State<AdminReviewScreen> {
  late ProductReviewCubit _reviewCubit;
  final TextEditingController _searchController = TextEditingController();

  // Trạng thái bộ lọc tạm (chưa áp dụng)
  String _tempKeyword = '';
  String? _tempReplyStatus;
  String? _tempRating;
  bool _tempWithMediaFilter = false;

  @override
  void initState() {
    super.initState();
    final repository = context.read<ProductReviewRepository>();
    _reviewCubit = ProductReviewCubit(productId: '', repository: repository);

    // ✅ SWR Pattern: Kiểm tra nếu đã có dữ liệu, dùng lại page/filter hiện tại
    final currentState = _reviewCubit.state;
    if (currentState is AdminReviewLoaded) {
      // Đã có dữ liệu -> restore page và filter hiện tại
      final filterState = currentState.filterState;
      _reviewCubit.adminSearchReviews(
        keyword: filterState.keyword,
        replyStatus: filterState.replyStatus,
        rating: filterState.rating,
        hasMedia: filterState.hasMedia,
        page: currentState.currentPage,
        pageSize: currentState.pageSize,
      );

      // Đồng bộ temp filters với state hiện tại
      _tempKeyword = filterState.keyword ?? '';
      _tempReplyStatus = filterState.replyStatus;
      _tempRating = filterState.rating;
      _tempWithMediaFilter = filterState.hasMedia ?? false;
      if (_tempKeyword.isNotEmpty) {
        _searchController.text = _tempKeyword;
      }
    } else {
      // Chưa có dữ liệu -> load trang đầu tiên
      _reviewCubit.adminSearchReviews(page: 0, pageSize: 10);
    }
  }

  @override
  void dispose() {
    _reviewCubit.close();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    _reviewCubit.adminSearchReviews(
      keyword: _tempKeyword.isEmpty ? null : _tempKeyword,
      replyStatus: _tempReplyStatus,
      rating: _tempRating,
      hasMedia: _tempWithMediaFilter ? true : null,
      page: 0,
      pageSize: 10,
    );
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _tempKeyword = '';
      _tempReplyStatus = null;
      _tempRating = null;
      _tempWithMediaFilter = false;
    });
    _reviewCubit.adminSearchReviews(page: 0, pageSize: 10);
  }

  void _showReplyDialog(AdminReviewResponse review) {
    final replyController = TextEditingController(
      text: review.shopReply?.content ?? '',
    );
    final bool hasExistingReply = review.shopReply != null;
    String? errorMessage; // Biến lưu thông báo lỗi

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          // Hàm xử lý gửi phản hồi - tách ra để có thể gọi từ nhiều nơi
          Future<void> handleSubmitReply() async {
            final content = replyController.text.trim();
            if (content.isEmpty) {
              setDialogState(() {
                errorMessage = 'Vui lòng nhập nội dung phản hồi';
              });
              return;
            }

            // Xóa lỗi nếu có
            setDialogState(() {
              errorMessage = null;
            });

            final request = CreateShopReplyRequest(content: content);

            try {
              if (hasExistingReply) {
                // Update existing reply - Cubit tự động Optimistic Update và reload
                await _reviewCubit.updateShopReply(
                  reviewId: review.review.reviewId,
                  request: request,
                );
              } else {
                // Create new reply - Cubit tự động Optimistic Update và reload
                await _reviewCubit.createShopReply(
                  reviewId: review.review.reviewId,
                  request: request,
                );
              }

              // ✅ Không cần gọi adminRefresh() vì Cubit đã tự xử lý Optimistic Update + reload

              if (mounted) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(
                    content: Text(
                      hasExistingReply
                          ? 'Cập nhật phản hồi thành công'
                          : 'Tạo phản hồi thành công',
                    ),
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                setDialogState(() {
                  errorMessage = 'Lỗi: $e';
                });
              }
            }
          }

          return AlertDialog(
            title: Text(
              hasExistingReply ? 'Sửa phản hồi đánh giá' : 'Phản hồi đánh giá',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: 400, // Giới hạn chiều rộng popup
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đánh giá của ${review.user.userName}:',
                    style: GoogleFonts.montserrat(
                      color: _AdminColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '"${review.review.comment ?? 'Không có bình luận'}"',
                    style: GoogleFonts.montserrat(fontStyle: FontStyle.italic),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: replyController,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: 'Nội dung phản hồi',
                      hintText: 'Nhập nội dung phản hồi (Enter để gửi)',
                      errorText: errorMessage,
                      errorStyle: GoogleFonts.montserrat(
                        color: _AdminColors.error,
                        fontSize: 12,
                      ),
                    ),
                    maxLines:
                        3, // Tự động wrap text khi quá dài, tối đa 3 dòng hiển thị
                    minLines: 1,
                    keyboardType: TextInputType.text, // Không dùng multiline
                    textInputAction: TextInputAction.done,
                    // Chặn Enter xuống hàng, thay vào đó gọi hàm gửi
                    onSubmitted: (_) => handleSubmitReply(),
                    onChanged: (_) {
                      // Xóa lỗi khi người dùng bắt đầu nhập
                      if (errorMessage != null) {
                        setDialogState(() {
                          errorMessage = null;
                        });
                      }
                    },
                    inputFormatters: [
                      // Chặn ký tự xuống hàng (newline)
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        // Loại bỏ tất cả ký tự xuống hàng
                        final newText = newValue.text.replaceAll(
                          RegExp(r'[\n\r]'),
                          ' ',
                        );
                        if (newText == newValue.text) {
                          return newValue;
                        }
                        return TextEditingValue(
                          text: newText,
                          selection: TextSelection.collapsed(
                            offset: newText.length < newValue.selection.end
                                ? newText.length
                                : newValue.selection.end,
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => handleSubmitReply(),
                child: const Text('Gửi'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteReview(AdminReviewResponse review) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Xác nhận xóa',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Bạn có chắc chắn muốn xóa đánh giá này không?',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Cubit tự động Optimistic Update và reload đúng page hiện tại
                await _reviewCubit.deleteReview(
                  reviewId: review.review.reviewId,
                );

                // ✅ Không cần gọi adminRefresh() vì Cubit đã tự xử lý Optimistic Update + reload

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Xóa đánh giá thành công')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _AdminColors.error,
              foregroundColor: _AdminColors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị danh sách ảnh/video thumbnail
  Widget _buildMediaThumbnails(AdminReviewResponse review) {
    if (review.review.mediaList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: SizedBox(
        height: 60,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: review.review.mediaList.length,
          itemBuilder: (context, index) {
            final media = review.review.mediaList[index];
            final mediaType = media.mediaType.toUpperCase();
            final mediaUrl = media.mediaUrl;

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
                RegExp(r'\.(mp4|mov|avi|mkv|webm)\$', caseSensitive: false),
                '.jpg',
              );
              displayUrl = thumbnailUrl;
            }

            return GestureDetector(
              onTap: () => _showMediaViewer(mediaUrl, mediaType),
              child: Container(
                width: 60,
                height: 60,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _AdminColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        displayUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey,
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
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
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
                      child: Image.network(
                        mediaUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.broken_image,
                                  color: Colors.white,
                                  size: 64,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Không thể tải ảnh',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _reviewCubit,
      child: AdminLayout(
        pageTitle: 'Quản lý Đánh giá',
        currentRoute: '/manage/reviews',
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildSearchAndFilters(),
              const SizedBox(height: 20),
              _buildResponsiveBody(),
              const SizedBox(height: 20),
              _buildPagination(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<ProductReviewCubit, ProductReviewState>(
      builder: (context, state) {
        int totalReviews = 0;
        if (state is AdminReviewLoaded) {
          totalReviews = state.totalElements;
        }

        return Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quản lý Đánh giá sản phẩm',
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tổng: $totalReviews đánh giá',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm theo tên sản phẩm, khách hàng',
              // prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: _applyFilters,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (value) {
              _tempKeyword = value;
            },
            onSubmitted: (value) {
              _applyFilters();
            },
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 768;

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 8),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: _AdminColors.border),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Loại lọc:',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _AdminColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildDropdownFilter<String>(
                            hintText: 'Trạng thái phản hồi',
                            value: _tempReplyStatus,
                            items: const [
                              DropdownMenuItem(
                                value: 'not_replied',
                                child: Text('Chưa trả lời'),
                              ),
                              DropdownMenuItem(
                                value: 'replied',
                                child: Text('Đã trả lời'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _tempReplyStatus = value;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          _buildDropdownFilter<String>(
                            hintText: 'Số sao',
                            value: _tempRating,
                            items: List.generate(
                              5,
                              (index) => DropdownMenuItem(
                                value: '${5 - index}',
                                child: Text('${5 - index} sao'),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _tempRating = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        TextButton.icon(
                          icon: const Icon(
                            Icons.clear_all,
                            size: 16,
                            color: _AdminColors.error,
                          ),
                          label: const Text(
                            'Xóa tất cả',
                            style: TextStyle(color: _AdminColors.error),
                          ),
                          onPressed: _clearAllFilters,
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Áp dụng'),
                          onPressed: _applyFilters,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _AdminColors.primary,
                            foregroundColor: _AdminColors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildDropdownFilter<String>(
                              hintText: 'Trạng thái phản hồi',
                              value: _tempReplyStatus,
                              items: const [
                                DropdownMenuItem(
                                  value: 'not_replied',
                                  child: Text('Chưa trả lời'),
                                ),
                                DropdownMenuItem(
                                  value: 'replied',
                                  child: Text('Đã trả lời'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _tempReplyStatus = value;
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildDropdownFilter<String>(
                              hintText: 'Số sao',
                              value: _tempRating,
                              items: List.generate(
                                5,
                                (index) => DropdownMenuItem(
                                  value: '${5 - index}',
                                  child: Text('${5 - index} sao'),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _tempRating = value;
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              icon: const Icon(
                                Icons.clear_all,
                                size: 16,
                                color: _AdminColors.error,
                              ),
                              label: const Text(
                                'Xóa tất cả',
                                style: TextStyle(color: _AdminColors.error),
                              ),
                              onPressed: _clearAllFilters,
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Áp dụng'),
                              onPressed: _applyFilters,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _AdminColors.primary,
                                foregroundColor: _AdminColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            title: Text(
              'Chỉ hiển thị đánh giá có hình ảnh/video',
              style: GoogleFonts.montserrat(fontSize: 13),
            ),
            value: _tempWithMediaFilter,
            onChanged: (value) {
              setState(() {
                _tempWithMediaFilter = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            activeColor: _AdminColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter<T>({
    required String hintText,
    T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return SizedBox(
      width: 180,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: hintText,
          labelStyle: GoogleFonts.montserrat(fontSize: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            hint: Text('Tất cả', style: GoogleFonts.montserrat(fontSize: 12)),
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: _AdminColors.textPrimary,
            ),
            isDense: true,
            isExpanded: true,
            items: [
              DropdownMenuItem<T>(value: null, child: const Text('Tất cả')),
              ...items,
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveBody() {
    return BlocBuilder<ProductReviewCubit, ProductReviewState>(
      builder: (context, state) {
        if (state is AdminReviewLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is AdminReviewError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                children: [
                  Text(
                    'Lỗi: ${state.message}',
                    style: GoogleFonts.montserrat(color: _AdminColors.error),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _reviewCubit.adminRefresh(),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is AdminReviewLoaded || state is AdminReviewRefreshing) {
          final reviews = state is AdminReviewLoaded
              ? state.reviews
              : (state as AdminReviewRefreshing).currentReviews;

          if (reviews.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Text(
                  'Không có dữ liệu phù hợp.',
                  style: GoogleFonts.montserrat(
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 1100) {
                return _buildReviewListView(reviews);
              } else {
                return _buildReviewTable(reviews);
              }
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildReviewTable(List<AdminReviewResponse> reviews) {
    return Container(
      decoration: BoxDecoration(
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          ...reviews.map((review) => _buildReviewTableRow(review)),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    final columns = [
      {'label': 'Sản phẩm', 'flex': 3},
      {'label': 'Đánh giá & Bình luận', 'flex': 4},
      {'label': 'Phản hồi của shop', 'flex': 3},
      {'label': 'Hành động', 'flex': 2},
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: _AdminColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
        border: Border(bottom: BorderSide(color: _AdminColors.border)),
      ),
      child: Row(
        children: columns
            .map(
              (col) => Expanded(
                flex: col['flex'] as int,
                child: Text(
                  col['label'] as String,
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildReviewTableRow(AdminReviewResponse review) {
    final hasReply = review.shopReply != null;

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _AdminColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cột Sản phẩm
          Expanded(
            flex: 3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  review.product.productImageUrl ??
                      'https://via.placeholder.com/80',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      color: _AdminColors.border,
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.product.productName,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${review.product.price.toStringAsFixed(0)} đ/${review.product.unit}',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: _AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Cột Đánh giá
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRatingStars(review.review.rating),
                if (review.review.comment != null)
                  Text(
                    '"${review.review.comment!}"',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                _buildMediaThumbnails(review),
                const SizedBox(height: 8),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: review.user.avatarUrl != null
                          ? NetworkImage(review.user.avatarUrl!)
                          : null,
                      radius: 12,
                      child: review.user.avatarUrl == null
                          ? const Icon(Icons.person, size: 16)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      review.user.userName,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  DateFormat(
                    'dd/MM/yyyy HH:mm',
                  ).format(review.review.reviewTime),
                  style: GoogleFonts.montserrat(
                    fontSize: 10,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Cột Phản hồi
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasReply) ...[
                  Text(
                    review.shopReply!.content,
                    style: GoogleFonts.montserrat(fontSize: 12),
                  ),
                  Text(
                    DateFormat(
                      'dd/MM/yyyy HH:mm',
                    ).format(review.shopReply!.repliedAt),
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      color: _AdminColors.textSecondary,
                    ),
                  ),
                ] else
                  Text(
                    'Chưa có phản hồi',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: _AdminColors.warning,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          // Cột Hành động
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showReplyDialog(review),
                  icon: Icon(
                    hasReply ? Icons.edit_outlined : Icons.chat_bubble_outline,
                    size: 16,
                  ),
                  label: Text(hasReply ? 'Sửa' : 'Trả lời'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _AdminColors.primary,
                    foregroundColor: _AdminColors.white,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _confirmDeleteReview(review),
                  icon: const Icon(Icons.delete_outline),
                  color: _AdminColors.error,
                  tooltip: 'Xóa đánh giá',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewListView(List<AdminReviewResponse> reviews) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        final hasReply = review.shopReply != null;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: _AdminColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _AdminColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      review.product.productImageUrl ??
                          'https://via.placeholder.com/60',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 60,
                          height: 60,
                          color: _AdminColors.border,
                          child: const Icon(Icons.image_not_supported),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review.product.productName,
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _buildRatingStars(review.review.rating),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(),
                Text(
                  review.review.comment ?? 'Khách hàng không để lại bình luận.',
                  style: GoogleFonts.montserrat(
                    fontStyle: review.review.comment == null
                        ? FontStyle.italic
                        : FontStyle.normal,
                    color: review.review.comment == null
                        ? _AdminColors.textSecondary
                        : _AdminColors.textPrimary,
                  ),
                ),
                _buildMediaThumbnails(review),
                const SizedBox(height: 8),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: review.user.avatarUrl != null
                          ? NetworkImage(review.user.avatarUrl!)
                          : null,
                      radius: 12,
                      child: review.user.avatarUrl == null
                          ? const Icon(Icons.person, size: 16)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${review.user.userName} - ${DateFormat('dd/MM/yyyy').format(review.review.reviewTime)}',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: _AdminColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (hasReply) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _AdminColors.background,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phản hồi từ shop:',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          review.shopReply!.content,
                          style: GoogleFonts.montserrat(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    child: Text(
                      'Chưa có phản hồi',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: _AdminColors.warning,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showReplyDialog(review),
                      icon: Icon(
                        hasReply
                            ? Icons.edit_outlined
                            : Icons.chat_bubble_outline,
                        size: 16,
                      ),
                      label: Text(hasReply ? 'Sửa' : 'Trả lời'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _AdminColors.primary,
                        foregroundColor: _AdminColors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _confirmDeleteReview(review),
                      icon: const Icon(Icons.delete_outline),
                      color: _AdminColors.error,
                      tooltip: 'Xóa đánh giá',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRatingStars(int rating) {
    return Row(
      children: List.generate(
        5,
        (index) => Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: _AdminColors.warning,
          size: 16,
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return BlocBuilder<ProductReviewCubit, ProductReviewState>(
      builder: (context, state) {
        if (state is! AdminReviewLoaded && state is! AdminReviewRefreshing) {
          return const SizedBox.shrink();
        }

        final currentPage = state is AdminReviewLoaded
            ? state.currentPage
            : (state as AdminReviewRefreshing).currentPage;
        final totalPages = state is AdminReviewLoaded
            ? state.totalPages
            : (state as AdminReviewRefreshing).totalPages;
        final totalElements = state is AdminReviewLoaded
            ? state.totalElements
            : (state as AdminReviewRefreshing).totalElements;
        final reviewsCount = state is AdminReviewLoaded
            ? state.reviews.length
            : (state as AdminReviewRefreshing).currentReviews.length;

        if (totalPages <= 1) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Hiển thị tổng số bên trái
              Text(
                'Hiển thị $reviewsCount / $totalElements đánh giá',
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  color: _AdminColors.textSecondary,
                ),
              ),
              // Nút phân trang bên phải
              Row(
                children: [
                  // Previous button
                  IconButton(
                    onPressed: currentPage > 0
                        ? () => _reviewCubit.adminGoToPage(currentPage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  // Page numbers
                  ...List.generate(totalPages > 5 ? 5 : totalPages, (index) {
                    int pageNum;
                    if (totalPages <= 5) {
                      pageNum = index;
                    } else if (currentPage <= 2) {
                      pageNum = index;
                    } else if (currentPage >= totalPages - 3) {
                      pageNum = totalPages - 5 + index;
                    } else {
                      pageNum = currentPage - 2 + index;
                    }

                    final isActive = pageNum == currentPage;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: TextButton(
                        onPressed: () => _reviewCubit.adminGoToPage(pageNum),
                        style: TextButton.styleFrom(
                          backgroundColor: isActive
                              ? Color(0xFF27AE60)
                              : Colors.transparent,
                          foregroundColor: isActive
                              ? Colors.white
                              : _AdminColors.textPrimary,
                          minimumSize: const Size(36, 36),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                            side: BorderSide(
                              color: isActive
                                  ? Color(0xFF27AE60)
                                  : _AdminColors.border,
                            ),
                          ),
                        ),
                        child: Text(
                          '${pageNum + 1}',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }),
                  // Next button
                  IconButton(
                    onPressed: currentPage < totalPages - 1
                        ? () => _reviewCubit.adminGoToPage(currentPage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// 🎬 Video Player Dialog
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
    // Lấy kích thước màn hình để tính toán maxHeight
    final screenSize = MediaQuery.of(context).size;
    final maxDialogHeight = screenSize.height * 0.8; // 80% chiều cao màn hình
    final maxDialogWidth = screenSize.width * 0.9; // 90% chiều rộng màn hình

    return SingleChildScrollView(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: maxDialogWidth > 600 ? 600 : maxDialogWidth,
          maxHeight: maxDialogHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Giới hạn chiều cao video để không bị tràn
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxDialogHeight - 100, // Trừ đi phần control
              ),
              child: AspectRatio(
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
                              size: 64,
                            ),
                            const SizedBox(height: 8),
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
            ),
            if (_isInitialized && !_hasError)
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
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
                    Expanded(
                      child: VideoProgressIndicator(
                        _controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: Colors.white,
                          bufferedColor: Colors.white38,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
