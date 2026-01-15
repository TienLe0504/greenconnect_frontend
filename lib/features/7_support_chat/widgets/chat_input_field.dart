import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/message_model.dart';

// ✅ Conditional import: web vs mobile/desktop
import 'html_web.dart' if (dart.library.io) 'html_stub.dart' as html;

typedef OnSendMessage =
    void Function(String content, MessageType type, MediaAttachment? media);

/// ✨ NEW: Callback để gửi nhiều tin nhắn cùng lúc (text + multiple media)
typedef OnSendMultipleMessages =
    void Function(String? textContent, List<XFile> mediaFiles);

class ChatInputField extends StatefulWidget {
  final OnSendMessage onSendMessage;
  final OnSendMultipleMessages? onSendMultipleMessages; // ✨ NEW

  const ChatInputField({
    Key? key,
    required this.onSendMessage,
    this.onSendMultipleMessages, // ✨ NEW
  }) : super(key: key);

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  late TextEditingController _textController;
  List<MediaAttachment> _selectedMediaList = [];
  bool _hasText = false;
  final ImagePicker _imagePicker = ImagePicker();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose(); // ✅ Dispose ScrollController
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasText = _textController.text.isNotEmpty;
    });
  }

  void _sendMessage() {
    // Không gửi nếu cả text và media đều trống
    if (_textController.text.isEmpty && _selectedMediaList.isEmpty) return;

    // ✨ NẾU CÓ CALLBACK MỚI → Gửi tất cả cùng lúc qua message queue
    if (widget.onSendMultipleMessages != null) {
      final textContent = _textController.text.trim().isNotEmpty
          ? _textController.text
          : null;
      final List<XFile> mediaFiles = _selectedMediaList
          .where((m) => m.fileBytes != null)
          .map((m) => m.fileBytes as XFile)
          .toList();

      debugPrint(
        '📨 [Multiple Messages] Text: $textContent, Media: ${mediaFiles.length}',
      );
      widget.onSendMultipleMessages!(textContent, mediaFiles);

      // Clear input
      _textController.clear();
      _selectedMediaList.clear();
      setState(() => _hasText = false);
      return;
    }

    // ⚠️ LEGACY: Gửi riêng lẻ từng tin nhắn (backward compatible)
    // Send text message first
    if (_textController.text.isNotEmpty) {
      debugPrint('📨 Sending text: ${_textController.text}');
      widget.onSendMessage(_textController.text, MessageType.text, null);
      _textController.clear();
    }

    // Send all selected media
    if (_selectedMediaList.isNotEmpty) {
      for (final media in _selectedMediaList) {
        final contentLabel = media.type == MessageType.image ? 'Ảnh' : 'Video';
        debugPrint('📨 Sending media: Type=${media.type}, Label=$contentLabel');
        widget.onSendMessage(contentLabel, media.type, media);
      }
      _selectedMediaList.clear();
    }

    setState(() {
      _hasText = false;
    });
  }

  Future<void> _pickImage() async {
    try {
      // ✅ Kiểm tra giới hạn 10 ảnh/video
      if (_selectedMediaList.length >= 10) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chỉ có thể chọn tối đa 10 ảnh/video'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        // Kiểm tra kích thước file (tối đa 2MB)
        final fileSize = await pickedFile.length();
        const maxSize = 2 * 1024 * 1024; // 2MB

        if (fileSize > maxSize) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Ảnh vượt quá 2MB (${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB). Vui lòng chọn ảnh nhỏ hơn.',
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          return;
        }

        final media = MediaAttachment(
          id: 'img_${DateTime.now().millisecondsSinceEpoch}',
          url: pickedFile.path,
          type: MessageType.image,
          fileName: pickedFile.name,
          fileBytes: pickedFile, // Lưu XFile để hiển thị cross-platform
        );
        debugPrint(
          '🖼️ Image picked: Type=${media.type}, FileName=${pickedFile.name}',
        );
        setState(() {
          _selectedMediaList.add(media);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi chọn ảnh: $e')));
    }
  }

  Future<void> _pickVideo() async {
    try {
      // ✅ Kiểm tra giới hạn 10 ảnh/video
      if (_selectedMediaList.length >= 10) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chỉ có thể chọn tối đa 10 ảnh/video'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      final XFile? pickedFile = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        // Kiểm tra kích thước file (tối đa 15MB)
        final fileSize = await pickedFile.length();
        const maxSize = 15 * 1024 * 1024; // 15MB

        if (fileSize > maxSize) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Video vượt quá 15MB (${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB). Vui lòng chọn video nhỏ hơn.',
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          return;
        }

        // ✅ Tạo media - không upload ngay, để MessageQueueService xử lý
        final media = MediaAttachment(
          id: 'vid_${DateTime.now().millisecondsSinceEpoch}',
          url: pickedFile.path, // Tạm thời dùng local path
          type: MessageType.video,
          fileName: pickedFile.name,
          duration: 30,
          fileBytes: pickedFile, // Lưu XFile cho việc upload sau
          localFilePath: pickedFile.path,
        );

        debugPrint(
          '🎬 Video picked: Type=${media.type}, FileName=${pickedFile.name}, LocalPath=${pickedFile.path}',
        );

        setState(() {
          _selectedMediaList.add(media);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi chọn video: $e')));
    }
  }

  void _removeMedia(int index) {
    setState(() {
      _selectedMediaList.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Preview thumbnails nếu có media được chọn
          if (_selectedMediaList.isNotEmpty)
            Container(
              width: double.infinity,
              height: 130, // Chiều cao cố định thay vì maxHeight
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header với số lượng
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.photo_library,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_selectedMediaList.length}/10 tệp đã chọn',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.swipe, size: 14, color: Colors.grey[400]),
                      ],
                    ),
                  ),
                  // Scrollable thumbnails - Dùng Expanded với Scrollbar để hiển thị thanh scroll ngang
                  Expanded(
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true, // ✅ Luôn hiển thị thanh scroll
                      thickness: 4.0,
                      radius: const Radius.circular(2),
                      child: ListView.separated(
                        controller: _scrollController, // ✅ Gắn ScrollController
                        scrollDirection: Axis.horizontal,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _selectedMediaList.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final media = _selectedMediaList[index];
                          return _MediaThumbnail(
                            key: ValueKey(media.id),
                            media: media,
                            onRemove: () => _removeMedia(index),
                            onThumbnailExtracted: (updatedMedia) {
                              setState(() {
                                _selectedMediaList[index] = updatedMedia;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Input area
          Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              12,
              12,
              12 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Image button
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[100],
                    ),
                    child: Icon(
                      Icons.image_outlined,
                      color: const Color(0xFF0D58A2),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Video button
                GestureDetector(
                  onTap: _pickVideo,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[100],
                    ),
                    child: Icon(
                      Icons.videocam_outlined,
                      color: const Color(0xFF0D58A2),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Text input
                Expanded(
                  child: TextField(
                    controller: _textController,
                    maxLines: 5,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) {
                      // ✅ Gửi khi nhấn Enter
                      if (_hasText || _selectedMediaList.isNotEmpty) {
                        _sendMessage();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Viết tin nhắn...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: Color(0xFF0D58A2),
                          width: 1.5,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Send button - luôn hiển thị
                GestureDetector(
                  onTap: (_hasText || _selectedMediaList.isNotEmpty)
                      ? _sendMessage
                      : null,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (_hasText || _selectedMediaList.isNotEmpty)
                          ? const Color(0xFF0D58A2)
                          : Colors.grey[300],
                    ),
                    child: Icon(Icons.send, color: Colors.white, size: 20),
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

// Widget riêng cho thumbnail để tránh rebuild
class _MediaThumbnail extends StatefulWidget {
  final MediaAttachment media;
  final VoidCallback onRemove;
  final Function(MediaAttachment) onThumbnailExtracted;

  const _MediaThumbnail({
    Key? key, // ✅ Thêm key parameter
    required this.media,
    required this.onRemove,
    required this.onThumbnailExtracted,
  }) : super(key: key);

  @override
  State<_MediaThumbnail> createState() => _MediaThumbnailState();
}

class _MediaThumbnailState extends State<_MediaThumbnail> {
  Uint8List? _cachedBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.media.type == MessageType.video) {
      _initializeVideo();
    } else {
      _loadImage();
    }
  }

  /// 🌐 Generate video thumbnail on Web using HTML5 video + canvas
  Future<Uint8List?> _generateWebVideoThumbnail(XFile video) async {
    if (!kIsWeb) return null;

    try {
      debugPrint('🌐 [Web] Generating video thumbnail from local file');

      // Step 1: Read video bytes
      final bytes = await video.readAsBytes();

      // Step 2: Create Blob from bytes
      final blob = html.Blob([bytes], 'video/mp4');
      final url = html.Url.createObjectUrlFromBlob(blob);

      debugPrint('🌐 [Web] Blob URL created: $url');

      // Step 3: Create video element
      final videoElement = html.VideoElement()
        ..src = url
        ..crossOrigin = 'anonymous'
        ..muted = true;

      // Step 4: Wait for metadata to load
      await videoElement.onLoadedMetadata.first.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('⚠️ [Web] Video metadata load timeout');
          throw TimeoutException('Video metadata load timeout');
        },
      );

      debugPrint(
        '🌐 [Web] Video metadata loaded: ${videoElement.videoWidth}x${videoElement.videoHeight}',
      );

      // Step 5: Seek to first frame
      videoElement.currentTime = 0.1;
      await videoElement.onSeeked.first.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('⚠️ [Web] Video seek timeout');
          throw TimeoutException('Video seek timeout');
        },
      );

      // Step 6: Draw video frame to canvas
      final canvas = html.CanvasElement(
        width: videoElement.videoWidth,
        height: videoElement.videoHeight,
      );
      final ctx = canvas.context2D;
      ctx.drawImage(videoElement, 0, 0);

      // Step 7: Convert canvas to PNG data URL
      final dataUrl = canvas.toDataUrl('image/png');

      // Step 8: Convert data URL to Uint8List
      final base64Data = dataUrl.split(',').last;
      final thumbnailBytes = Uint8List.fromList(
        html.window.atob(base64Data).codeUnits,
      );

      // Step 9: Cleanup - revoke object URL
      html.Url.revokeObjectUrl(url);

      debugPrint('✅ [Web] Thumbnail generated: ${thumbnailBytes.length} bytes');
      return thumbnailBytes;
    } catch (e, stackTrace) {
      debugPrint('❌ [Web] Error generating thumbnail: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  Future<void> _initializeVideo() async {
    if (widget.media.fileBytes is XFile) {
      final videoFile = widget.media.fileBytes as XFile;
      debugPrint('🎬 Input preview - Video path: ${videoFile.path}');

      setState(() {
        _isLoading = true;
      });

      try {
        Uint8List? thumbnailData;

        if (kIsWeb) {
          // ✅ WEB: Generate thumbnail using HTML5 video + canvas
          debugPrint('🌐 Web platform: Generating video thumbnail');
          thumbnailData = await _generateWebVideoThumbnail(videoFile);
        } else {
          // ✅ MOBILE: Dùng video_thumbnail
          debugPrint('📱 Mobile mode - Extracting thumbnail');
          thumbnailData = await vt.VideoThumbnail.thumbnailData(
            video: videoFile.path,
            imageFormat: vt.ImageFormat.JPEG,
            maxHeight: 100,
            quality: 75,
          );
        }

        if (mounted && thumbnailData != null) {
          debugPrint('✅ Thumbnail extracted successfully');

          // Cập nhật media với thumbnail
          final updatedMedia = widget.media.copyWith(
            thumbnailBytes: thumbnailData,
          );
          widget.onThumbnailExtracted(updatedMedia);

          setState(() {
            _cachedBytes = thumbnailData;
            _isLoading = false;
          });
          return;
        }
      } catch (e) {
        debugPrint('⚠️ Thumbnail extract failed: $e');
      }

      // Fallback: hiển thị placeholder
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadImage() async {
    // Chỉ load ảnh, video thì hiển thị icon
    if (widget.media.type == MessageType.video) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    if (widget.media.fileBytes is XFile) {
      final bytes = await (widget.media.fileBytes as XFile).readAsBytes();
      if (mounted) {
        setState(() {
          _cachedBytes = bytes;
          _isLoading = false;
        });
      }
    } else if (widget.media.fileBytes is Uint8List) {
      setState(() {
        _cachedBytes = widget.media.fileBytes as Uint8List;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Thumbnail
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[300],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Hiển thị ảnh hoặc video preview
                if (_cachedBytes != null)
                  // Cả ảnh và video thumbnail đều dùng Image.memory
                  Image.memory(
                    _cachedBytes!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[700],
                      child: Center(
                        child: Icon(
                          widget.media.type == MessageType.video
                              ? Icons.play_circle_outline
                              : Icons.image,
                          color: Colors.white.withOpacity(0.8),
                          size: 36,
                        ),
                      ),
                    ),
                  )
                else if (_isLoading)
                  Container(
                    color: Colors.grey[700],
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white70,
                      ),
                    ),
                  )
                else
                  // Fallback: Video placeholder với play icon
                  Container(
                    color: Colors.grey[700],
                    child: Center(
                      child: Icon(
                        widget.media.type == MessageType.video
                            ? Icons.play_circle_outline
                            : Icons.image,
                        color: Colors.white.withOpacity(0.8),
                        size: 36,
                      ),
                    ),
                  ),
                // Play button overlay cho video
                if (widget.media.type == MessageType.video)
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
        // Close button
        Positioned(
          top: -8,
          right: -8,
          child: GestureDetector(
            onTap: widget.onRemove,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.7),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }
}
