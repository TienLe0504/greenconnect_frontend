// lib/manage/requests/screens/order_request_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_media_model.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

class OrderRequestDetailScreen extends StatefulWidget {
  final String requestId;
  final String returnTab; // 'all', 'DANG_XU_LY', 'HOAN_THANH'
  final int returnPage; // 0-indexed

  const OrderRequestDetailScreen({
    Key? key,
    required this.requestId,
    this.returnTab = 'all',
    this.returnPage = 0,
  }) : super(key: key);

  @override
  State<OrderRequestDetailScreen> createState() =>
      _OrderRequestDetailScreenState();
}

class _OrderRequestDetailScreenState extends State<OrderRequestDetailScreen> {
  final _replyController = TextEditingController();
  String? _selectedStatus;

  // ✅ Cache data để UI không bị trắng khi state reset
  OrderRequestModel? _cachedRequest;

  @override
  void initState() {
    super.initState();
    // ✅ Load request detail với WSR pattern
    context.read<OrderRequestCubit>().getOrderRequestById(widget.requestId);
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  /// Lưu cập nhật (Không dùng dialog, dùng Stack overlay)
  void _handleSave(OrderRequestModel request) {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn trạng thái'),
          backgroundColor: AdminColors.error,
        ),
      );
      return;
    }

    final updateRequest = UpdateRequestRequest(
      status: _selectedStatus,
      reply: _replyController.text.trim().isNotEmpty
          ? _replyController.text.trim()
          : null,
    );

    // ✅ Gọi update (Cubit sẽ emit Updating với data cũ)
    context.read<OrderRequestCubit>().updateOrderRequest(
      widget.requestId,
      updateRequest,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderRequestCubit, OrderRequestState>(
      listener: (context, state) {
        if (state is OrderRequestOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Cập nhật thành công'),
              backgroundColor: AdminColors.success,
            ),
          );
        } else if (state is OrderRequestError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AdminColors.error,
            ),
          );
        }
      },
      child: BlocBuilder<OrderRequestCubit, OrderRequestState>(
        builder: (context, state) {
          // ✅ Xác định data để hiển thị
          OrderRequestModel? displayData;
          bool isUpdating = false;

          if (state is OrderRequestLoaded) {
            displayData = state.request;
            _cachedRequest = state.request;
          } else if (state is OrderRequestUpdated) {
            displayData = state.request;
            _cachedRequest = state.request;
          } else if (state is OrderRequestUpdating) {
            displayData = state.currentRequest; // ✅ Lấy data cũ
            isUpdating = true;
          } else {
            displayData = _cachedRequest; // Fallback
          }

          return AdminLayout(
            pageTitle: 'Chi tiết Yêu cầu',
            currentRoute: '/manage/requests',
            child: displayData != null
                ? _buildContentWithOverlay(displayData, isUpdating)
                : _buildSkeleton(),
          );
        },
      ),
    );
  }

  // ✅ Stack: Nội dung chính + Overlay khi updating
  Widget _buildContentWithOverlay(OrderRequestModel request, bool isUpdating) {
    // Sync form với data
    if (_selectedStatus == null) _selectedStatus = request.status;
    if (_replyController.text.isEmpty && request.reply != null) {
      _replyController.text = request.reply!;
    }

    return Stack(
      children: [
        // 1. Nội dung chính
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(request, isUpdating),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 960) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildLeftColumn(request)),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 1,
                          child: _buildRightColumn(request, isUpdating),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _buildLeftColumn(request),
                      const SizedBox(height: 24),
                      _buildRightColumn(request, isUpdating),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        // 2. Loading Overlay (khi isUpdating = true)
        if (isUpdating)
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.6),
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ),
          ),
      ],
    );
  }

  // ✅ Skeleton Loading (thay CircularProgressIndicator)
  Widget _buildSkeleton() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Skeleton
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSkeletonBox(width: 200, height: 28, radius: 4),
                  const SizedBox(height: 8),
                  _buildSkeletonBox(width: 150, height: 14, radius: 4),
                ],
              ),
              _buildSkeletonBox(width: 120, height: 40, radius: 4),
            ],
          ),
          const SizedBox(height: 24),
          // Content Skeleton
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildSkeletonCard(height: 180),
                    const SizedBox(height: 16),
                    _buildSkeletonCard(height: 120),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    _buildSkeletonCard(height: 200),
                    const SizedBox(height: 16),
                    _buildSkeletonCard(height: 150),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard({required double height}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkeletonBox(width: 150, height: 16, radius: 4),
          const SizedBox(height: 16),
          Expanded(child: Container(color: AdminColors.background)),
        ],
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _buildHeader(OrderRequestModel request, bool isUpdating) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chi tiết Yêu cầu #${request.requestId?.toString() ?? request.id}',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ngày tạo: ${request.createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(request.createdAt!) : 'N/A'}',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: isUpdating
                  ? null
                  : () => context.go(
                      '/manage/requests/${widget.returnTab}/${widget.returnPage}',
                    ),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: Text(
                'Quay lại',
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: isUpdating ? null : () => _handleSave(request),
              icon: const Icon(Icons.save, size: 16),
              label: Text(
                isUpdating ? 'Đang lưu...' : 'Lưu thay đổi',
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeftColumn(OrderRequestModel request) {
    return Column(
      children: [
        _buildRequestInfoCard(request),
        const SizedBox(height: 16),
        _buildCustomerInfoCard(request),
        const SizedBox(height: 16),
        if (request.requestType == RequestType.hoanTien)
          _buildRefundInfoCard(request),
        if (request.requestType == RequestType.hoanTien)
          const SizedBox(height: 16),
        if (request.requestMedias != null && request.requestMedias!.isNotEmpty)
          _buildMediaGallery(request),
      ],
    );
  }

  Widget _buildRightColumn(OrderRequestModel request, bool isUpdating) {
    return Column(
      children: [
        _buildStatusCard(request, isUpdating),
        const SizedBox(height: 16),
        _buildReplyCard(request, isUpdating),
      ],
    );
  }

  Widget _buildRequestInfoCard(OrderRequestModel request) {
    return _buildCard(
      title: 'Thông tin Yêu cầu',
      child: Column(
        children: [
          _buildInfoRow(
            'Loại yêu cầu',
            _getRequestTypeVietnamese(request.requestType),
          ),
          const Divider(),
          _buildInfoRow('Mã đơn hàng', request.orderCode ?? 'N/A'),
          const Divider(),
          _buildInfoRow('Lý do', request.reason),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoCard(OrderRequestModel request) {
    return _buildCard(
      title: 'Thông tin Khách hàng',
      child: Column(
        children: [
          _buildInfoRow('Email', request.email ?? 'N/A'),
          const Divider(),
          _buildInfoRow('Số điện thoại', request.phoneNumber ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildRefundInfoCard(OrderRequestModel request) {
    // ✅ Check nếu có bank info hay không (COD vs VNPAY)
    final hasBankInfo =
        request.customerBankAccountName != null &&
        request.customerBankName != null &&
        request.customerBankAccountNumber != null;

    return _buildCard(
      title: 'Thông tin Hoàn tiền',
      child: Column(
        children: [
          _buildInfoRow(
            'Số tiền hoàn',
            request.refundAmount != null
                ? '${NumberFormat('#,###').format(request.refundAmount)} đ'
                : 'N/A',
          ),
          const Divider(),
          // ✅ Nếu có bank info → Hiển thị chi tiết (COD)
          if (hasBankInfo) ...[
            _buildInfoRow('Tên tài khoản', request.customerBankAccountName!),
            const Divider(),
            _buildInfoRow(
              'Số tài khoản',
              request.customerBankAccountNumber!.toString(),
            ),
            const Divider(),
            _buildInfoRow('Ngân hàng', request.customerBankName!),
            const Divider(),
            _buildInfoRow('Mã ngân hàng', request.customerBankCode ?? 'N/A'),
          ],
          // ✅ Nếu không có bank info → Hiển thị text VNPAY
          if (!hasBankInfo) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.payment,
                    size: 18,
                    color: AdminColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Phương thức thanh toán: VNPAY',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.primary,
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

  Widget _buildMediaGallery(OrderRequestModel request) {
    return _buildCard(
      title: 'Media đính kèm',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: request.requestMedias!.map((media) {
          // ✅ Phân biệt IMAGE vs VIDEO
          if (media.mediaType == MediaType.image) {
            return _buildImageThumbnail(media.mediaUrl);
          } else if (media.mediaType == MediaType.video) {
            return _buildVideoThumbnail(media.mediaUrl);
          }
          return const SizedBox.shrink();
        }).toList(),
      ),
    );
  }

  /// ✅ Hiển thị thumbnail ảnh với click để fullscreen
  Widget _buildImageThumbnail(String imageUrl) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: Colors.black,
            insetPadding: EdgeInsets.zero,
            child: Stack(
              children: [
                Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AdminColors.background,
                        child: const Icon(
                          Icons.broken_image,
                          size: 64,
                          color: AdminColors.textHint,
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 100,
              height: 100,
              color: AdminColors.background,
              child: const Icon(Icons.broken_image),
            );
          },
        ),
      ),
    );
  }

  /// ✅ Hiển thị thumbnail video với play icon và click để xem video
  Widget _buildVideoThumbnail(String videoUrl) {
    // ✅ Tạo thumbnail URL cho video từ Cloudinary
    String thumbnailUrl = videoUrl;
    if (videoUrl.contains('cloudinary.com') &&
        videoUrl.contains('/video/upload/')) {
      thumbnailUrl = videoUrl.replaceFirst(
        '/video/upload/',
        '/video/upload/so_0,f_jpg/',
      );
      thumbnailUrl = thumbnailUrl.replaceAll(
        RegExp(r'\.(mp4|mov|avi|mkv|webm)\$', caseSensitive: false),
        '.jpg',
      );
    }

    return GestureDetector(
      onTap: () {
        // Show video player dialog with auto-play
        showDialog(
          context: context,
          builder: (context) => _VideoPlayerDialog(videoUrl: videoUrl),
        );
      },
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              Image.network(
                thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue[50]!, Colors.blue[100]!],
                      ),
                    ),
                  );
                },
              ),
              Container(color: Colors.black.withOpacity(0.2)),
              const Center(
                child: Icon(
                  Icons.play_circle_filled,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'VIDEO',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(OrderRequestModel request, bool isUpdating) {
    return _buildCard(
      title: 'Trạng thái',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trạng thái hiện tại',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          _buildStatusBadge(request.status),
          const SizedBox(height: 16),
          Text(
            'Cập nhật trạng thái',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedStatus,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.border),
              ),
            ),
            items: [
              DropdownMenuItem(
                value: RequestStatus.dangXuLy,
                child: Text(
                  'Đang xử lý',
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              ),
              DropdownMenuItem(
                value: RequestStatus.hoanThanh,
                child: Text(
                  'Hoàn thành',
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              ),
            ],
            onChanged: isUpdating
                ? null
                : (value) {
                    setState(() => _selectedStatus = value);
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildReplyCard(OrderRequestModel request, bool isUpdating) {
    return _buildCard(
      title: 'Phản hồi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nội dung phản hồi cho khách hàng',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _replyController,
            maxLines: 5,
            enabled: !isUpdating,
            decoration: InputDecoration(
              hintText: 'Nhập nội dung phản hồi...',
              hintStyle: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textHint,
              ),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.border),
              ),
            ),
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AdminColors.background.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AdminColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case RequestStatus.dangXuLy:
        color = AdminColors.warning;
        text = 'Đang xử lý';
        break;
      case RequestStatus.hoanThanh:
        color = AdminColors.success;
        text = 'Hoàn thành';
        break;
      default:
        color = AdminColors.textHint;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _getRequestTypeVietnamese(String type) {
    switch (type) {
      case RequestType.hoTro:
        return 'Hỗ trợ';
      case RequestType.hoanTien:
        return 'Hoàn tiền';
      case RequestType.tuVan:
        return 'Tư vấn';
      case RequestType.loi:
        return 'Báo lỗi';
      case RequestType.gopY:
        return 'Góp ý';
      default:
        return type;
    }
  }
}

/// ✅ Video Player Dialog Widget with Auto-Play
class _VideoPlayerDialog extends StatefulWidget {
  final String videoUrl;

  const _VideoPlayerDialog({required this.videoUrl});

  @override
  State<_VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<_VideoPlayerDialog> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String? _errorMessage;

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

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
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
    return Dialog(
      backgroundColor: Colors.black,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              color: Colors.black87,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Video',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Video Player
            Expanded(
              child: Container(
                color: Colors.black,
                child: _hasError
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Không thể tải video',
                                style: GoogleFonts.montserrat(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _errorMessage ?? 'Unknown error',
                                style: GoogleFonts.montserrat(
                                  color: Colors.grey[400],
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : _isInitialized
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: VideoPlayer(_controller),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _controller.value.isPlaying
                                    ? _controller.pause()
                                    : _controller.play();
                              });
                            },
                            child: Container(
                              color: Colors.transparent,
                              child: Center(
                                child: Icon(
                                  _controller.value.isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_filled,
                                  size: 64,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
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
                                playedColor: AdminColors.primary,
                                bufferedColor: Colors.grey,
                                backgroundColor: Colors.black26,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AdminColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Đang tải video...',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            // Info
            if (_isInitialized && !_hasError)
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_formatDuration(_controller.value.position)} / ${_formatDuration(_controller.value.duration)}',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          _controller.value.volume > 0
                              ? Icons.volume_up
                              : Icons.volume_off,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _controller.value.isPlaying
                              ? Icons.play_arrow
                              : Icons.pause,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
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
