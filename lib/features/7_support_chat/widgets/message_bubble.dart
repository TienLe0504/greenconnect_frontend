import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../models/message_model.dart';

class MessageBubble extends StatefulWidget {
  final ChatMessage message;
  final bool isCurrentUser;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.isCurrentUser,
  }) : super(key: key);

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _hasAnimated = false;
  Uint8List? _cachedImageBytes;
  Uint8List? _videoThumbnailBytes;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    if (!_hasAnimated) {
      _animationController.forward();
      _hasAnimated = true;
    } else {
      _animationController.value = 1.0;
    }

    debugPrint(
      '📦 MessageBubble - Type: ${widget.message.type}, Content: ${widget.message.content}',
    );
    _loadImageBytes();
    _initializeVideoThumbnailIfNeeded();
  }

  Future<void> _initializeVideoThumbnailIfNeeded() async {
    if (widget.message.type == MessageType.video) {
      // ✅ Lấy thumbnail từ trường thumbnailBytes
      final thumbnailData = widget.message.media?.thumbnailBytes;

      debugPrint(
        '📹 Video message detected. Thumbnail bytes type: ${thumbnailData.runtimeType}',
      );

      if (thumbnailData != null) {
        debugPrint('📹 Video - Using extracted thumbnail');
        if (mounted) {
          setState(() {
            _videoThumbnailBytes = thumbnailData;
          });
        }
      } else {
        debugPrint('⚠️ Video - No thumbnail, will show icon');
      }
    }
  }

  Future<void> _loadImageBytes() async {
    final mediaBytes = widget.message.media?.fileBytes;

    // Video không load thumbnail trong _loadImageBytes
    if (widget.message.type == MessageType.video) {
      return;
    }

    if (mediaBytes is XFile && _cachedImageBytes == null) {
      final bytes = await mediaBytes.readAsBytes();
      if (mounted) {
        setState(() {
          _cachedImageBytes = bytes;
        });
      }
    } else if (mediaBytes is Uint8List) {
      _cachedImageBytes = mediaBytes;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // 🎬 Mở video khi bấm vào
  void _openVideo() {
    final localPath = widget.message.media?.localFilePath;
    final cloudinaryUrl = widget.message.media?.url;

    // Ưu tiên: Cloudinary URL → Local file path
    String? videoSource;
    bool isLocalFile = false;

    if (cloudinaryUrl != null && cloudinaryUrl.isNotEmpty) {
      videoSource = cloudinaryUrl;
      isLocalFile = false;
      debugPrint('🎬 Opening Cloudinary video: $cloudinaryUrl');
    } else if (localPath != null && !kIsWeb && File(localPath).existsSync()) {
      videoSource = localPath;
      isLocalFile = true;
      debugPrint('🎬 Opening local video: $localPath');
    }

    if (videoSource != null) {
      // Mở video player dialog
      showDialog(
        context: context,
        builder: (context) => _VideoPlayerDialog(
          videoSource: videoSource!,
          isLocalFile: isLocalFile,
        ),
      );
    } else {
      debugPrint('⚠️ No video source available');
    }
  }

  // 🖼️ Mở hình ảnh khi bấm vào
  void _openImage() {
    final cloudinaryUrl = widget.message.media?.url;

    // Ưu tiên: Cloudinary URL → Cached bytes
    String? imageSource;

    if (cloudinaryUrl != null && cloudinaryUrl.isNotEmpty) {
      imageSource = cloudinaryUrl;
      debugPrint('🖼️ Opening Cloudinary image: $cloudinaryUrl');
    }

    // Mở image viewer dialog
    showDialog(
      context: context,
      builder: (context) => _ImageViewerDialog(
        imageUrl: imageSource,
        imageBytes: _cachedImageBytes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: widget.isCurrentUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!widget.isCurrentUser)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  radius: 16,
                  backgroundImage: widget.message.sender.avatar.isNotEmpty
                      ? NetworkImage(widget.message.sender.avatar)
                      : null,
                  backgroundColor: const Color(0xFF0D58A2),
                  child: widget.message.sender.avatar.isEmpty
                      ? Text(
                          widget.message.sender.name.isNotEmpty
                              ? widget.message.sender.name[0].toUpperCase()
                              : 'K',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ),
            Flexible(child: _buildBubbleContent()),
            if (widget.isCurrentUser && widget.message.isLoading)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubbleContent() {
    switch (widget.message.type) {
      case MessageType.text:
        return _buildTextBubble();
      case MessageType.image:
        return _buildImageBubble();
      case MessageType.video:
        return _buildVideoBubble();
      case MessageType.file:
        return _buildFileBubble();
    }
  }

  Widget _buildTextBubble() {
    return Column(
      crossAxisAlignment: widget.isCurrentUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        // ✅ Tên người gửi ở trên
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: Text(
            widget.message.sender.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        // ✅ Nội dung tin nhắn
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isCurrentUser
                ? const Color(0xFF0D58A2)
                : Colors.grey[200],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: Radius.circular(widget.isCurrentUser ? 12 : 0),
              bottomRight: Radius.circular(widget.isCurrentUser ? 0 : 12),
            ),
          ),
          child: Text(
            widget.message.content,
            style: TextStyle(
              fontSize: 14,
              color: widget.isCurrentUser ? Colors.white : Colors.black87,
            ),
          ),
        ),
        // ✅ Thời gian và status ở dưới (ngoài bubble)
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(widget.message.timestamp),
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              const SizedBox(width: 4),
              _buildStatusIcon(widget.message.status),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageBubble() {
    return Column(
      crossAxisAlignment: widget.isCurrentUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        // ✅ Tên người gửi ở trên
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: Text(
            widget.message.sender.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        // ✅ Ảnh (có thể click để phóng to)
        GestureDetector(
          onTap: _openImage,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
                bottomLeft: Radius.circular(widget.isCurrentUser ? 12 : 0),
                bottomRight: Radius.circular(widget.isCurrentUser ? 0 : 12),
              ),
              color: Colors.grey[300],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
                bottomLeft: Radius.circular(widget.isCurrentUser ? 12 : 0),
                bottomRight: Radius.circular(widget.isCurrentUser ? 0 : 12),
              ),
              child: _cachedImageBytes != null
                  ? Image.memory(
                      _cachedImageBytes!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    )
                  : widget.message.media?.url != null
                  ? Image.network(
                      widget.message.media!.url,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;

                        return Container(
                          width: 180,
                          height: 180,
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          '❌ [ImageBubble] Error loading: ${widget.message.media?.url}',
                        );
                        debugPrint('Error: $error');

                        return Container(
                          width: 180,
                          height: 180,
                          color: Colors.grey[300],
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.broken_image,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Không thể tải ảnh',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
            ),
          ),
        ),
        // ✅ Thời gian và status ở dưới (ngoài bubble)
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(widget.message.timestamp),
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              const SizedBox(width: 4),
              _buildStatusIcon(widget.message.status),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVideoBubble() {
    // ✅ Ưu tiên: Cloudinary URL → Local file path
    final cloudinaryUrl = widget.message.media?.url;
    String? thumbnailUrl;

    // Nếu có Cloudinary URL, tạo thumbnail URL từ video URL
    if (cloudinaryUrl != null && cloudinaryUrl.isNotEmpty) {
      if (cloudinaryUrl.contains('cloudinary.com') &&
          cloudinaryUrl.contains('/video/upload/')) {
        // Cloudinary video thumbnail: /video/upload/ → /video/upload/so_0,f_jpg/
        thumbnailUrl = cloudinaryUrl.replaceFirst(
          '/video/upload/',
          '/video/upload/so_0,f_jpg/',
        );
      }
    }

    return Column(
      crossAxisAlignment: widget.isCurrentUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        // ✅ Tên người gửi ở trên
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: Text(
            widget.message.sender.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        // ✅ Video
        GestureDetector(
          onTap: () => _openVideo(),
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
                bottomLeft: Radius.circular(widget.isCurrentUser ? 12 : 0),
                bottomRight: Radius.circular(widget.isCurrentUser ? 0 : 12),
              ),
              color: Colors.grey[800],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
                bottomLeft: Radius.circular(widget.isCurrentUser ? 12 : 0),
                bottomRight: Radius.circular(widget.isCurrentUser ? 0 : 12),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // ✅ Priority: Cloudinary thumbnail → Local thumbnail → Icon
                  if (thumbnailUrl != null)
                    // 1️⃣ Hiển thị thumbnail từ Cloudinary video
                    Image.network(
                      thumbnailUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;

                        return Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          '❌ [VideoBubble] Error loading thumbnail: $thumbnailUrl',
                        );

                        return Container(
                          color: Colors.grey[800],
                          child: Center(
                            child: Icon(
                              Icons.videocam,
                              color: Colors.white.withOpacity(0.6),
                              size: 56,
                            ),
                          ),
                        );
                      },
                    )
                  else if (_videoThumbnailBytes != null)
                    // 2️⃣ Hiển thị thumbnail từ memory (local)
                    Image.memory(
                      _videoThumbnailBytes!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    )
                  else
                    // 3️⃣ Fallback: icon video
                    Container(
                      color: Colors.grey[800],
                      child: Center(
                        child: Icon(
                          Icons.videocam,
                          color: Colors.white.withOpacity(0.6),
                          size: 56,
                        ),
                      ),
                    ),
                  // Play button overlay - luôn hiển thị
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.7),
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // ✅ Thời gian và status ở dưới (ngoài bubble)
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(widget.message.timestamp),
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              const SizedBox(width: 4),
              _buildStatusIcon(widget.message.status),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFileBubble() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: widget.isCurrentUser
            ? const Color(0xFF0D58A2)
            : Colors.grey[200],
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
          bottomLeft: Radius.circular(widget.isCurrentUser ? 12 : 0),
          bottomRight: Radius.circular(widget.isCurrentUser ? 0 : 12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.file_present,
                color: widget.isCurrentUser ? Colors.white : Colors.black87,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.message.media?.fileName ?? 'File',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: widget.isCurrentUser
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(widget.message.timestamp),
                style: TextStyle(
                  fontSize: 11,
                  color: widget.isCurrentUser
                      ? Colors.white70
                      : Colors.grey[600],
                ),
              ),
              const SizedBox(width: 4),
              _buildStatusIcon(widget.message.status),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    // ⭐ Format: HH:mm
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    // ⭐ Kiểm tra xem có phải hôm nay không
    final now = DateTime.now();
    final isToday =
        dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;

    if (isToday) {
      // Hôm nay: chỉ hiển thị giờ
      return '$hour:$minute';
    } else {
      // Khác ngày: hiển thị giờ + ngày
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = dateTime.month.toString().padLeft(2, '0');
      return '$hour:$minute • $day/$month';
    }
  }

  /// ⭐ Hiển thị icon trạng thái tin nhắn (chỉ với tin nhắn của mình)
  Widget _buildStatusIcon(MessageStatus status) {
    if (!widget.isCurrentUser) return const SizedBox.shrink();

    switch (status) {
      case MessageStatus.pending:
        return const Icon(
          Icons.access_time,
          size: 14,
          color: Colors.white70,
        ); // ⏳ Đang gửi
      case MessageStatus.sent:
        return const Icon(
          Icons.check,
          size: 14,
          color: Colors.white70,
        ); // ✓ Đã gửi
      case MessageStatus.failed:
        return const Icon(
          Icons.error_outline,
          size: 14,
          color: Colors.redAccent,
        ); // ❌ Thất bại
    }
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
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header với nút đóng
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
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            // Video player
            Container(
              constraints: const BoxConstraints(maxHeight: 400),
              child: AspectRatio(
                aspectRatio: _isInitialized
                    ? _controller.value.aspectRatio
                    : 16 / 9,
                child: _hasError
                    ? Container(
                        color: Colors.black,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Không thể phát video',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  'Đóng',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : !_isInitialized
                    ? Container(
                        color: Colors.black,
                        child: const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      )
                    : Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(_controller),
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
                                      ? 0.3
                                      : 0.9,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    _controller.value.isPlaying
                                        ? Icons.pause_circle_outline
                                        : Icons.play_circle_outline,
                                    size: 64,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🖼️ Image Viewer Dialog - Hiển thị popup xem ảnh lớn
/// Responsive trên cả web và mobile
class _ImageViewerDialog extends StatelessWidget {
  final String? imageUrl;
  final Uint8List? imageBytes;

  const _ImageViewerDialog({this.imageUrl, this.imageBytes});

  @override
  Widget build(BuildContext context) {
    // Lấy kích thước màn hình để responsive
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;

    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: EdgeInsets.all(isSmallScreen ? 8 : 16),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isSmallScreen ? screenSize.width * 0.95 : 800,
          maxHeight: screenSize.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header với nút đóng
            Container(
              color: Colors.black87,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ảnh',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Đóng',
                  ),
                ],
              ),
            ),
            // Image viewer với zoom/pan
            Flexible(
              child: Container(
                color: Colors.black,
                width: double.infinity,
                child: _buildImageContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageContent(BuildContext context) {
    // Ưu tiên cached bytes → network URL
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Center(
          child: Image.memory(
            imageBytes!,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => _buildErrorWidget(context),
          ),
        ),
      );
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Center(
          child: Image.network(
            imageUrl!,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                ),
              );
            },
            errorBuilder: (_, __, ___) => _buildErrorWidget(context),
          ),
        ),
      );
    }

    return _buildErrorWidget(context);
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Không thể tải ảnh',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
