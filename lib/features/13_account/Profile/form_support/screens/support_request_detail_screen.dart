import 'package:flutter/material.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_media_model.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

// --- Widget chính ---
class SupportRequestDetailScreen extends StatefulWidget {
  final OrderRequestModel request;

  const SupportRequestDetailScreen({Key? key, required this.request})
    : super(key: key);

  @override
  State<SupportRequestDetailScreen> createState() =>
      _SupportRequestDetailScreenState();
}

class _SupportRequestDetailScreenState
    extends State<SupportRequestDetailScreen> {
  // --- Helper Functions ---

  String _getRequestTypeVietnamese(String type) {
    switch (type) {
      case 'HO_TRO':
        return 'Hỗ trợ';
      case 'HOAN_TIEN':
        return 'Hoàn tiền';
      case 'TU_VAN':
        return 'Tư vấn';
      case 'LOI':
        return 'Báo lỗi';
      case 'GOP_Y':
        return 'Góp ý';
      default:
        return 'Khác';
    }
  }

  Color _getRefundStatusColor(String status) {
    switch (status) {
      case RefundStatus.hoanThanh:
        return Colors.green;
      case RefundStatus.dangXuLy:
        return Colors.orange;
      case RefundStatus.dangCho:
        return Colors.blue;
      case RefundStatus.huyBo:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getRefundStatusText(String status) {
    switch (status) {
      case RefundStatus.hoanThanh:
        return 'Đã hoàn tiền';
      case RefundStatus.dangXuLy:
        return 'Đang xử lý';
      case RefundStatus.dangCho:
        return 'Đang chờ';
      case RefundStatus.huyBo:
        return 'Đã hủy';
      default:
        return status;
    }
  }

  // --- Helper Widgets ---

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    String? subValue1,
    String? subValue2,
    Color? valueColor,
    FontWeight valueFontWeight = FontWeight.normal,
  }) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: valueColor ?? Colors.black87,
                      fontWeight: valueFontWeight,
                    ),
                  ),
                  if (subValue1 != null)
                    Text(
                      subValue1,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  if (subValue2 != null)
                    Text(
                      subValue2,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildRefundStatusRow(String status) {
    return _buildInfoRow(
      icon: Icons.info_outline,
      label: 'Trạng thái hoàn tiền',
      value: '', // Trống để dùng Badge
      valueColor: _getRefundStatusColor(status),
      subValue1: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getRefundStatusColor(status).withOpacity(0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          _getRefundStatusText(status),
          style: TextStyle(
            fontSize: 12,
            color: _getRefundStatusColor(status),
            fontWeight: FontWeight.w600,
          ),
        ),
      ).toString(), // Dùng toString() để truyền widget qua String (Chỉ dùng tạm)
      // Tái cấu trúc lại để không cần dùng hack này:
      // Ở đây tôi sẽ dùng Column/Row trực tiếp trong build thay vì InfoRow helper.
    );
  }

  Widget _buildMediaGallery(List<RequestMediaModel> medias) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: medias.map((media) {
        if (media.mediaType == MediaType.image) {
          return _buildImageThumbnail(media.mediaUrl);
        } else if (media.mediaType == MediaType.video) {
          return _buildVideoThumbnail(media.mediaUrl);
        }
        return const SizedBox.shrink();
      }).toList(),
    );
  }

  Widget _buildImageThumbnail(String imageUrl) {
    return GestureDetector(
      onTap: () {
        // Show fullscreen image
        showDialog(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: Colors.black,
            insetPadding: EdgeInsets.zero,
            child: Stack(
              children: [
                Center(
                  child: CachedImageWidget(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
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
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedImageWidget(
            imageUrl: imageUrl,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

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
        RegExp(r'\.(mp4|mov|avi|mkv|webm)$', caseSensitive: false),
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
          border: Border.all(color: Colors.grey[300]!),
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
                        colors: [Colors.green[50]!, Colors.green[100]!],
                      ),
                    ),
                  );
                },
              ),
              Container(color: Colors.black.withOpacity(0.1)),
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
                  child: const Text(
                    'VIDEO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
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

  Widget _buildAdminReplySection(String reply) {
    // Widget để xây dựng phần phản hồi Admin
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Divider
        Container(height: 1, color: Colors.grey[200]),
        const SizedBox(height: 16),

        const Text(
          'Phản hồi từ Admin',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),

        // Admin Reply Box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            border: Border.all(color: Colors.blue[200]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue[700],
                    ),
                    child: const Center(
                      child: Text(
                        'A',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Admin Support', // Có thể thay thế bằng tên Admin nếu có
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      // Thêm ngày phản hồi nếu có (hiện tại hardcoded '2 ngày trước' trong code cũ)
                      Text(
                        'Hỗ trợ khách hàng',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                reply,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Build Method ---

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header - Centered with max-width constraint
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 600),
              width: double.infinity,
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  // Header Content (Back Button + Title)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Stack(
                      children: [
                        // Back Button - Left
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black87,
                              size: 24,
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                        // Title - Center
                        const Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Chi tiết yêu cầu',
                            style: TextStyle(
                              color: Color.fromARGB(255, 13, 28, 162),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Divider
                  Container(height: 1, color: Colors.grey[200]),
                ],
              ),
            ),
          ),
          // Body Content - Scrollable
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                color: const Color.fromARGB(255, 255, 255, 255),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Tóm tắt yêu cầu ---
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: request.status == 'DANG_XU_LY'
                              ? Colors.orange.withOpacity(0.15)
                              : Colors.green.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          request.status == 'DANG_XU_LY'
                              ? 'Đang xử lý'
                              : 'Đã đóng',
                          style: TextStyle(
                            fontSize: 12,
                            color: request.status == 'DANG_XU_LY'
                                ? Colors.orange
                                : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Title (Loại yêu cầu)
                      Text(
                        _getRequestTypeVietnamese(request.requestType),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Request ID
                      Text(
                        'ID: ${request.requestId ?? request.id ?? ''}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                      const SizedBox(height: 16),

                      // Divider
                      Container(height: 1, color: Colors.grey[200]),
                      const SizedBox(height: 16),

                      // --- Mô tả vấn đề ---
                      const Text(
                        'Mô tả vấn đề',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request.reason,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Divider
                      Container(height: 1, color: Colors.grey[200]),
                      const SizedBox(height: 16),

                      // --- Thông tin đã gửi (Contact & Order) ---
                      const Text(
                        'Thông tin đã gửi',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ✅ Email
                      if (request.email != null)
                        _buildInfoRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: request.email!,
                        ),

                      // ✅ Phone
                      if (request.phoneNumber != null)
                        _buildInfoRow(
                          icon: Icons.phone_outlined,
                          label: 'Số điện thoại',
                          value: request.phoneNumber!,
                        ),

                      // ✅ REFUND INFO (Nếu là Hoàn tiền)
                      if (request.requestType == RequestType.hoanTien) ...[
                        // Order Code
                        if (request.orderCode != null)
                          _buildInfoRow(
                            icon: Icons.shopping_cart_outlined,
                            label: 'Mã đơn hàng',
                            value: request.orderCode!,
                            valueFontWeight: FontWeight.w600,
                          ),

                        // Refund Amount
                        if (request.refundAmount != null)
                          _buildInfoRow(
                            icon: Icons.attach_money,
                            label: 'Số tiền hoàn',
                            value: NumberFormat.currency(
                              locale: 'vi_VN',
                              symbol: '₫',
                            ).format(request.refundAmount),
                            valueColor: Colors.red,
                            valueFontWeight: FontWeight.w700,
                          ),

                        // Bank Info
                        if (request.customerBankName != null)
                          _buildInfoRow(
                            icon: Icons.account_balance,
                            label: 'Thông tin ngân hàng',
                            value: request.customerBankName!,
                            subValue1: request.customerBankAccountNumber != null
                                ? 'STK: ${request.customerBankAccountNumber}'
                                : null,
                            subValue2: request.customerBankAccountName != null
                                ? 'Chủ TK: ${request.customerBankAccountName}'
                                : null,
                            valueFontWeight: FontWeight.w600,
                          ),

                        // Refund Status (Tái cấu trúc để hiển thị badge)
                        if (request.refundStatus != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 12),
                                  // Expanded(
                                  //   child: Column(
                                  //     crossAxisAlignment:
                                  //         CrossAxisAlignment.start,
                                  //     children: [
                                  //       Text(
                                  //         'Trạng thái hoàn tiền',
                                  //         style: TextStyle(
                                  //           fontSize: 12,
                                  //           color: Colors.grey[500],
                                  //           fontWeight: FontWeight.w500,
                                  //         ),
                                  //       ),
                                  //       const SizedBox(height: 4),
                                  //       Container(
                                  //         padding: const EdgeInsets.symmetric(
                                  //           horizontal: 8,
                                  //           vertical: 4,
                                  //         ),
                                  //         decoration: BoxDecoration(
                                  //           color: _getRefundStatusColor(
                                  //             request.refundStatus!,
                                  //           ).withOpacity(0.15),
                                  //           borderRadius: BorderRadius.circular(
                                  //             4,
                                  //           ),
                                  //         ),
                                  //         child: Text(
                                  //           _getRefundStatusText(
                                  //             request.refundStatus!,
                                  //           ),
                                  //           style: TextStyle(
                                  //             fontSize: 12,
                                  //             color: _getRefundStatusColor(
                                  //               request.refundStatus!,
                                  //             ),
                                  //             fontWeight: FontWeight.w600,
                                  //           ),
                                  //         ),
                                  //       ),
                                  //     ],
                                  //   ),
                                  // ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                      ],

                      // ✅ Attachments (Media)
                      if (request.requestMedias != null &&
                          request.requestMedias!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.attach_file_outlined,
                                  size: 18,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'File đính kèm',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _buildMediaGallery(
                                        request.requestMedias!,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),

                      const SizedBox(
                        height: 8,
                      ), // Khoảng cách cuối phần thông tin
                      // ✅ Replies Section
                      if (request.reply != null)
                        _buildAdminReplySection(request.reply!),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
      // Initialize video from network URL
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );

      await _controller.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        // ✅ Auto-play video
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with close button
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Video',
                      style: TextStyle(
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

              // Video Player Area
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 500),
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
                              const Text(
                                'Không thể phát video',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _errorMessage ?? 'Lỗi không xác định',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('URL Video'),
                                      content: SelectableText(widget.videoUrl),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: const Text('Đóng'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4CAF50),
                                ),
                                child: const Text('Xem URL'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _isInitialized
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          // Video player
                          AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: VideoPlayer(_controller),
                          ),

                          // Play/Pause button overlay
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_controller.value.isPlaying) {
                                  _controller.pause();
                                } else {
                                  _controller.play();
                                }
                              });
                            },
                            child: Container(
                              color: Colors.transparent,
                              child: Center(
                                child: AnimatedOpacity(
                                  opacity: _controller.value.isPlaying
                                      ? 0.0
                                      : 1.0,
                                  duration: const Duration(milliseconds: 300),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Icon(
                                      _controller.value.isPlaying
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                      size: 48,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Progress bar at bottom
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: VideoProgressIndicator(
                              _controller,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: Color(0xFF4CAF50),
                                bufferedColor: Colors.grey,
                                backgroundColor: Colors.white30,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF4CAF50),
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Đang tải video...',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),

              // Info text
              if (_isInitialized && !_hasError)
                Container(
                  color: Colors.black87,
                  padding: const EdgeInsets.all(12),
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_formatDuration(_controller.value.position)} / ${_formatDuration(_controller.value.duration)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              _controller.value.volume > 0
                                  ? Icons.volume_up
                                  : Icons.volume_off,
                              color: Colors.white70,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _controller.setVolume(
                                  _controller.value.volume > 0 ? 0 : 1,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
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
