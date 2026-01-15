import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_response.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/widgets/bank_account_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:typed_data';
import 'dart:async';

// ✅ Conditional import: web vs mobile/desktop
import 'html_web.dart' if (dart.library.io) 'html_stub.dart' as html;

class CreateSupportRequestScreen extends StatefulWidget {
  final String? initialOrderCode; // 🆕 Mã đơn hàng điền sẵn
  final String?
  initialRequestType; // 🆕 Loại yêu cầu điền sẵn (HOAN_TIEN, HO_TRO, etc.)
  final bool hideRefundOption; // 🆕 Ẩn "Hoàn tiền" khi từ list screen
  final bool showOnlyRefund; // 🆕 CHỈ hiện "Hoàn tiền", ẩn tất cả options khác
  final String? paymentMethod; // 🆕 Phương thức thanh toán: 'VNPAY', 'COD'

  const CreateSupportRequestScreen({
    Key? key,
    this.initialOrderCode,
    this.initialRequestType,
    this.hideRefundOption = false,
    this.showOnlyRefund = false,
    this.paymentMethod,
  }) : super(key: key);

  @override
  State<CreateSupportRequestScreen> createState() =>
      _CreateSupportRequestScreenState();
}

class _CreateSupportRequestScreenState
    extends State<CreateSupportRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedRequestType;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _orderCodeController = TextEditingController();

  List<XFile> _selectedMedia = [];
  final ImagePicker _picker = ImagePicker();

  // 🆕 Track xem user đã lưu bank info chưa (cho COD)
  bool _bankInfoSaved = false;

  // ✅ Error states
  String? _formError;
  String? _requestTypeError;
  String? _orderCodeError;
  String? _descriptionError;
  String? _emailError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadInitialValues(); // 🆕 Load giá trị điền sẵn
  }

  void _loadUserInfo() {
    final user = context.read<UserProfileCubit>().getCurrentUser();
    if (user != null) {
      _emailController.text = user.email;
      _phoneController.text = user.phoneNumber ?? '';
    }
  }

  /// 🆕 Load giá trị điền sẵn từ query params
  void _loadInitialValues() {
    // Điền sẵn mã đơn hàng
    if (widget.initialOrderCode != null &&
        widget.initialOrderCode!.isNotEmpty) {
      _orderCodeController.text = widget.initialOrderCode!;
    }

    // Điền sẵn loại yêu cầu
    if (widget.initialRequestType != null &&
        widget.initialRequestType!.isNotEmpty) {
      setState(() {
        _selectedRequestType = widget.initialRequestType;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _orderCodeController.dispose();
    super.dispose();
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
        return 'Khác';
    }
  }

  /// 🌐 Generate video thumbnail on Web using HTML5 video + canvas
  Future<Uint8List?> _generateWebVideoThumbnail(XFile video) async {
    if (!kIsWeb) return null;

    try {
      print('🌐 [Web] Generating video thumbnail from local file');

      // Step 1: Read video bytes
      final bytes = await video.readAsBytes();

      // Step 2: Create Blob from bytes
      final blob = html.Blob([bytes], 'video/mp4');
      final url = html.Url.createObjectUrlFromBlob(blob);

      print('🌐 [Web] Blob URL created: $url');

      // Step 3: Create video element
      final videoElement = html.VideoElement()
        ..src = url
        ..crossOrigin = 'anonymous'
        ..muted = true;

      // Step 4: Wait for metadata to load
      await videoElement.onLoadedMetadata.first.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('⚠️ [Web] Video metadata load timeout');
          throw TimeoutException('Video metadata load timeout');
        },
      );

      print(
        '🌐 [Web] Video metadata loaded: ${videoElement.videoWidth}x${videoElement.videoHeight}',
      );

      // Step 5: Seek to first frame
      videoElement.currentTime = 0.1;
      await videoElement.onSeeked.first.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          print('⚠️ [Web] Video seek timeout');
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

      print('✅ [Web] Thumbnail generated: ${thumbnailBytes.length} bytes');
      return thumbnailBytes;
    } catch (e, stackTrace) {
      print('❌ [Web] Error generating thumbnail: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  Future<void> _pickMedia() async {
    if (_selectedMedia.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chỉ được chọn tối đa 3 file')),
      );
      return;
    }

    // Chọn nhiều ảnh
    final images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedMedia.addAll(images.take(3 - _selectedMedia.length));
      });
    }
  }

  Future<void> _pickVideo() async {
    if (_selectedMedia.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chỉ được chọn tối đa 3 file')),
      );
      return;
    }

    final video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      final bytes = await video.readAsBytes();
      final sizeInMB = bytes.length / (1024 * 1024);

      if (sizeInMB > 50) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Video không được vượt quá 50MB'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      setState(() {
        _selectedMedia.add(video);
      });
    }
  }

  void _removeMedia(int index) {
    setState(() {
      _selectedMedia.removeAt(index);
    });
  }

  /// Build media thumbnail (support Web + Mobile)
  Future<Widget> _buildMediaThumbnail(XFile media, bool isVideo) async {
    try {
      if (isVideo) {
        // 🌐 WEB: Generate thumbnail using HTML5 video + canvas
        if (kIsWeb) {
          print('🌐 Web platform: Generating video thumbnail');

          final thumbnailBytes = await _generateWebVideoThumbnail(media);

          if (thumbnailBytes != null && thumbnailBytes.isNotEmpty) {
            print('✅ Web thumbnail generated: ${thumbnailBytes.length} bytes');
            return Stack(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(
                          thumbnailBytes,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('❌ Error displaying web thumbnail: $error');
                            return Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                                size: 32,
                              ),
                            );
                          },
                        ),
                        Container(color: Colors.black.withOpacity(0.15)),
                      ],
                    ),
                  ),
                ),
                // Play icon overlay
                Positioned.fill(
                  child: Container(
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.play_circle_filled,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                ),
                // VIDEO label
                Positioned(
                  bottom: 4,
                  left: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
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
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            );
          }

          // Fallback nếu generation failed
          print('⚠️ Web thumbnail generation failed, using placeholder');
          return Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue[300]!, width: 2),
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue[50]!, Colors.blue[100]!],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.videocam_rounded, size: 32, color: Colors.blue[700]),
                Positioned(
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[700],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'VIDEO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // 📱 MOBILE/DESKTOP: Extract thumbnail from video
        try {
          print('🎬 Generating thumbnail for video: ${media.path}');

          final uint8list = await VideoThumbnail.thumbnailData(
            video: media.path,
            imageFormat: ImageFormat.JPEG,
            maxWidth: 200,
            maxHeight: 200,
            quality: 85,
          );

          if (uint8list != null && uint8list.isNotEmpty) {
            print(
              '✅ Thumbnail generated successfully: ${uint8list.length} bytes',
            );
            return Stack(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      uint8list,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        print('❌ Error displaying thumbnail: $error');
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
                ),
                // Play icon overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.black.withOpacity(0.3),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_filled,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // VIDEO label
                Positioned(
                  bottom: 4,
                  left: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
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
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            );
          } else {
            print('⚠️ Thumbnail data is null or empty');
          }
        } catch (e, stackTrace) {
          print('❌ Error generating video thumbnail: $e');
          print('Stack trace: $stackTrace');
        }

        // ⚠️ Fallback for mobile if thumbnail generation failed
        print('⚠️ Video thumbnail failed: ${media.name}');
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blue[300]!, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue[50]!, Colors.blue[100]!],
                    ),
                  ),
                ),
                Container(color: Colors.black.withOpacity(0.05)),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.videocam_rounded,
                      size: 28,
                      color: Colors.blue[700],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[700],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        media.name.length > 12
                            ? '${media.name.substring(0, 12)}...'
                            : media.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      } else {
        // Image: Read bytes and display
        final bytes = await media.readAsBytes();
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Icon(Icons.broken_image, color: Colors.grey[400]),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      print('Error loading media thumbnail: $e');
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[200],
        ),
        child: Icon(Icons.error_outline, color: Colors.grey[400]),
      );
    }
  }

  Future<void> _showBankAccountDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => BlocProvider.value(
        value: context.read<UserProfileCubit>(),
        child: const BankAccountDialog(),
      ),
    );

    // ✅ Nếu user đã lưu bank info thành công
    if (result == true) {
      setState(() {
        _bankInfoSaved = true;
      });
    }
  }

  Future<void> _submitRequest() async {
    // ✅ Clear all errors
    setState(() {
      _formError = null;
      _requestTypeError = null;
      _orderCodeError = null;
      _descriptionError = null;
      _emailError = null;
      _phoneError = null;
    });

    // ✅ Manual validation
    bool hasError = false;

    if (_selectedRequestType == null) {
      setState(() => _requestTypeError = 'Vui lòng chọn loại yêu cầu');
      hasError = true;
    }

    if (_selectedRequestType == RequestType.hoanTien &&
        _orderCodeController.text.trim().isEmpty) {
      setState(() => _orderCodeError = 'Vui lòng nhập mã đơn hàng');
      hasError = true;
    }

    if (_descriptionController.text.trim().isEmpty) {
      setState(() => _descriptionError = 'Vui lòng nhập nội dung');
      hasError = true;
    }

    if (_emailController.text.trim().isEmpty) {
      setState(() => _emailError = 'Vui lòng nhập email');
      hasError = true;
    } else {
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );
      if (!emailRegex.hasMatch(_emailController.text.trim())) {
        setState(() => _emailError = 'Email không hợp lệ');
        hasError = true;
      }
    }

    if (_phoneController.text.trim().isEmpty) {
      setState(() => _phoneError = 'Vui lòng nhập số điện thoại');
      hasError = true;
    } else {
      final phoneRegex = RegExp(r'^0[0-9]{9}$');
      if (!phoneRegex.hasMatch(_phoneController.text.trim())) {
        setState(
          () => _phoneError =
              'Số điện thoại phải bắt đầu bằng 0 và có đúng 10 số',
        );
        hasError = true;
      }
    }

    if (hasError) return;

    // 🆕 Validation: COD payment requires bank info saved
    if (widget.paymentMethod == 'COD' &&
        _selectedRequestType == RequestType.hoanTien &&
        !_bankInfoSaved) {
      setState(
        () => _formError = 'Vui lòng nhập thông tin ngân hàng để hoàn tiền',
      );
      return;
    }

    // ✅ Kiểm tra authentication trước khi submit
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state is! AuthAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Show loading
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('Đang tải media lên...'),
            ],
          ),
          duration: Duration(seconds: 30),
        ),
      );

      // ✅ Step 1: Upload media files to Cloudinary
      List<Map<String, String>> requestMedias = [];
      if (_selectedMedia.isNotEmpty) {
        print('📤 Uploading ${_selectedMedia.length} media files...');
        final cloudinary = CloudinaryService();

        for (int i = 0; i < _selectedMedia.length; i++) {
          final media = _selectedMedia[i];

          // ✅ Detect video với nhiều extension (đồng bộ với logic display)
          final fileName = media.name.toLowerCase();
          final filePath = media.path.toLowerCase();
          final isVideo =
              fileName.endsWith('.mp4') ||
              fileName.endsWith('.mov') ||
              fileName.endsWith('.avi') ||
              fileName.endsWith('.mkv') ||
              fileName.endsWith('.webm') ||
              filePath.endsWith('.mp4') ||
              filePath.endsWith('.mov');

          print(
            '📤 Uploading file ${i + 1}/${_selectedMedia.length}: ${media.name} | Type: ${isVideo ? "VIDEO" : "IMAGE"}',
          );

          final bytes = await media.readAsBytes();

          // ✅ Use correct upload method based on file type
          final url = isVideo
              ? await cloudinary.uploadVideoFromBytes(
                  bytes,
                  filename: media.name,
                  folder: 'green_connect/requests/videos',
                )
              : await cloudinary.uploadImageFromBytes(
                  bytes,
                  filename: media.name,
                  folder: 'green_connect/requests/images',
                );

          requestMedias.add({
            'mediaUrl': url,
            'mediaType': isVideo ? 'VIDEO' : 'IMAGE',
          });
          print('✅ Uploaded: $url (${isVideo ? "VIDEO" : "IMAGE"})');
        }

        print('✅ All media uploaded: ${requestMedias.length} files');
      }

      // ✅ Step 2: Get bank info if HOAN_TIEN
      final user = context.read<UserProfileCubit>().getCurrentUser();
      String? bankAccountName;
      String? bankAccountNumber;
      String? bankName;
      String? bankCode;

      if (_selectedRequestType == RequestType.hoanTien && user != null) {
        bankAccountName = user.nameAccountBank;
        bankAccountNumber = user.accountNumberBank?.toString();
        bankName = user.nameBank;
        bankCode = user.nameBankCode;
      }

      // ✅ Step 3: Create request
      final request = CreateRequestRequest(
        orderCode: _selectedRequestType == RequestType.hoanTien
            ? _orderCodeController.text.trim()
            : null,
        requestType: _selectedRequestType!,
        reason: _descriptionController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        customerBankAccountName: bankAccountName,
        customerBankAccountNumber: bankAccountNumber,
        customerBankName: bankName,
        customerBankCode: bankCode,
        requestMedias: requestMedias.isNotEmpty ? requestMedias : null,
      );

      if (!mounted) return;

      // Clear loading snackbar
      ScaffoldMessenger.of(context).clearSnackBars();

      // Submit request
      context.read<OrderRequestCubit>().createOrderRequest(request);
    } catch (e) {
      print('❌ Error submitting request: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      setState(() {
        _formError = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProfileCubit>().getCurrentUser();

    return BlocListener<OrderRequestCubit, OrderRequestState>(
      listener: (context, state) {
        if (state is OrderRequestOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Gửi yêu cầu thành công')),
          );
          Navigator.pop(context);
        } else if (state is OrderRequestError) {
          setState(() {
            _formError = state.message;
          });
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<OrderRequestCubit, OrderRequestState>(
          builder: (context, state) {
            final isLoading = state is OrderRequestCreating;

            return Column(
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
                        // Header Content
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
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                          Navigator.of(context).pop();
                                        },
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ),
                              // Title - Center
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  'Yêu cầu mới',
                                  style: const TextStyle(
                                    color: Color.fromARGB(255, 13, 75, 162),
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
                      color: Colors.white,
                      child: Form(
                        key: _formKey,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Request Type Dropdown
                              _buildRequestTypeSection(isLoading),
                              const SizedBox(height: 24),

                              // Order Code (chỉ hiện khi chọn HOAN_TIEN)
                              if (_selectedRequestType ==
                                  RequestType.hoanTien) ...[
                                _buildTextField(
                                  label: 'Mã đơn hàng *',
                                  hint: 'Nhập mã đơn hàng cần hoàn tiền',
                                  controller: _orderCodeController,
                                  maxLines: 1,
                                  enabled: !isLoading,
                                  errorText: _orderCodeError,
                                  onChanged: (_) {
                                    if (_orderCodeError != null ||
                                        _formError != null) {
                                      setState(() {
                                        _orderCodeError = null;
                                        _formError = null;
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 24),

                                // ✅ VNPAY: Ẩn thông tin ngân hàng
                                // ✅ COD: Hiện và BẮT BUỘC nhập (không load từ cache)
                                if (widget.paymentMethod != 'VNPAY') ...[
                                  // Bank Account Info
                                  const Text(
                                    'Thông tin tài khoản nhận hoàn tiền *',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // ✅ COD: Hiển thị bank info CHỈ KHI đã lưu
                                  if (widget.paymentMethod == 'COD' &&
                                      _bankInfoSaved) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[50],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.grey[200]!,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          _buildBankInfoRow(
                                            'Tên chủ TK:',
                                            user?.nameAccountBank ??
                                                'Chưa cập nhật',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBankInfoRow(
                                            'Số TK:',
                                            user?.accountNumberBank
                                                    ?.toString() ??
                                                'Chưa cập nhật',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBankInfoRow(
                                            'Ngân hàng:',
                                            user?.nameBank ?? 'Chưa cập nhật',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBankInfoRow(
                                            'Mã NH:',
                                            user?.nameBankCode ??
                                                'Chưa cập nhật',
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],

                                  // ✅ Nút nhập/cập nhật thông tin
                                  SizedBox(
                                    width: double.infinity,
                                    child:
                                        widget.paymentMethod == 'COD' &&
                                            !_bankInfoSaved
                                        ? ElevatedButton.icon(
                                            onPressed: isLoading
                                                ? null
                                                : _showBankAccountDialog,
                                            icon: const Icon(
                                              Icons.add,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Nhập thông tin ngân hàng',
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFF4A90E2,
                                              ), // 🔹 Lighter blue
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                          )
                                        : OutlinedButton.icon(
                                            onPressed: isLoading
                                                ? null
                                                : _showBankAccountDialog,
                                            icon: const Icon(
                                              Icons.edit,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Cập nhật thông tin ngân hàng',
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  const Color.fromARGB(
                                                    255,
                                                    0,
                                                    116,
                                                    233,
                                                  ),
                                              side: BorderSide(
                                                color: Colors.grey[300]!,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                          ),
                                  ),
                                  const SizedBox(height: 24),
                                ],
                              ],

                              // Description Field
                              _buildTextField(
                                label: 'Miêu tả chi tiết *',
                                hint: 'Vui lòng mô tả vấn đề bạn đang gặp',
                                controller: _descriptionController,
                                maxLines: 4,
                                enabled: !isLoading,
                                errorText: _descriptionError,
                                onChanged: (_) {
                                  if (_descriptionError != null ||
                                      _formError != null) {
                                    setState(() {
                                      _descriptionError = null;
                                      _formError = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 24),

                              // File Upload
                              _buildFileUploadSection(isLoading),
                              const SizedBox(height: 24),

                              // Email Field
                              _buildTextField(
                                label: 'Email *',
                                hint: 'example@email.com',
                                controller: _emailController,
                                maxLines: 1,
                                enabled: !isLoading,
                                errorText: _emailError,
                                onChanged: (_) {
                                  if (_emailError != null ||
                                      _formError != null) {
                                    setState(() {
                                      _emailError = null;
                                      _formError = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 24),

                              // Phone Field
                              _buildTextField(
                                label: 'Số điện thoại *',
                                hint: 'Vui lòng nhập số điện thoại',
                                controller: _phoneController,
                                maxLines: 1,
                                enabled: !isLoading,
                                errorText: _phoneError,
                                onChanged: (_) {
                                  if (_phoneError != null ||
                                      _formError != null) {
                                    setState(() {
                                      _phoneError = null;
                                      _formError = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 32),

                              // ✅ Hiển thị general error message (text đỏ, không có khung)
                              if (_formError != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    _formError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                ),

                              // Submit Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _submitRequest,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(
                                      255,
                                      0,
                                      116,
                                      233,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : const Text(
                                          'Gửi yêu cầu',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestTypeSection(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bạn gặp vấn đề gì? *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _requestTypeError != null
                    ? Colors.red
                    : Colors.grey[300]!,
                width: _requestTypeError != null ? 1.5 : 1,
              ),
            ),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              highlightColor: Colors.grey[100],
              hoverColor: Colors.grey[100],
            ),
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedRequestType,
              hint: const Text(
                'Vui lòng chọn',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontFamily: 'Montserrat',
                ),
              ),
              underline: const SizedBox(),
              dropdownColor: Colors.white,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontFamily: 'Montserrat',
              ),
              onChanged: isLoading
                  ? null
                  : (String? value) {
                      setState(() {
                        _selectedRequestType = value;
                        // ✅ Clear errors khi chọn
                        _requestTypeError = null;
                        _formError = null;
                        _orderCodeError = null;
                      });
                    },
              items:
                  [
                    // 🔹 Logic: showOnlyRefund = true → CHỈ hiện HOAN_TIEN
                    //         showOnlyRefund = false + hideRefundOption = false → hiện tất cả
                    //         showOnlyRefund = false + hideRefundOption = true → ẩn HOAN_TIEN, hiện còn lại
                    if (widget.showOnlyRefund) RequestType.hoanTien,
                    if (!widget.showOnlyRefund) ...[
                      RequestType.hoTro,
                      if (!widget.hideRefundOption) RequestType.hoanTien,
                      RequestType.tuVan,
                      RequestType.loi,
                      RequestType.gopY,
                    ],
                  ].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          _getRequestTypeVietnamese(type),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
        ),
        // ✅ Hiển thị error message màu đỏ bên dưới
        if (_requestTypeError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              _requestTypeError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required int maxLines,
    required bool enabled,
    String? errorText, // ✅ Add errorText parameter
    ValueChanged<String>? onChanged, // ✅ Thêm callback
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          enabled: enabled,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
              fontFamily: 'Montserrat',
            ),
            contentPadding: const EdgeInsets.all(0),
            border: InputBorder.none,
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey[300]!,
                width: errorText != null ? 1.5 : 1,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.blue[700]!,
                width: errorText != null ? 1.5 : 2,
              ),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFileUploadSection(bool isLoading) {
    final remainingSlots = 3 - _selectedMedia.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Tải tệp lên',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: remainingSlots > 0 ? Colors.blue[50] : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: remainingSlots > 0
                      ? Colors.blue[200]!
                      : Colors.grey[300]!,
                ),
              ),
              child: Text(
                '${_selectedMedia.length}/3',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: remainingSlots > 0
                      ? Colors.blue[700]
                      : Colors.grey[600],
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Video tối đa 15MB • Tối đa 3 file (ảnh + video)',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            // Selected media thumbnails
            ..._selectedMedia.asMap().entries.map((entry) {
              final index = entry.key;
              final media = entry.value;

              // ✅ Detect video với nhiều extension hơn
              final fileName = media.name.toLowerCase();
              final filePath = media.path.toLowerCase();
              final isVideo =
                  fileName.endsWith('.mp4') ||
                  fileName.endsWith('.mov') ||
                  fileName.endsWith('.avi') ||
                  fileName.endsWith('.mkv') ||
                  fileName.endsWith('.webm') ||
                  filePath.endsWith('.mp4') ||
                  filePath.endsWith('.mov');

              print('📂 Media file: ${media.name} | isVideo: $isVideo');

              return Stack(
                children: [
                  // ✅ Hiển thị thumbnail cho ảnh/video (hỗ trợ Web + Mobile)
                  FutureBuilder<Widget>(
                    future: _buildMediaThumbnail(media, isVideo),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return snapshot.data!;
                      }
                      return Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[100],
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                  ),
                  if (!isLoading)
                    Positioned(
                      top: -8,
                      right: -8,
                      child: IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () => _removeMedia(index),
                      ),
                    ),
                ],
              );
            }),

            // ✅ NÚT CHỌN ẢNH
            if (_selectedMedia.length < 3)
              GestureDetector(
                onTap: isLoading ? null : _pickMedia,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isLoading ? Colors.grey[200]! : Colors.blue[200]!,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignInside,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: isLoading ? Colors.grey[50] : Colors.blue[50],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        color: isLoading ? Colors.grey[300] : Colors.blue[700],
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ảnh',
                        style: TextStyle(
                          color: isLoading
                              ? Colors.grey[300]
                              : Colors.blue[700],
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ✅ NÚT CHỌN VIDEO
            if (_selectedMedia.length < 3)
              GestureDetector(
                onTap: isLoading ? null : _pickVideo,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isLoading
                          ? Colors.grey[200]!
                          : Colors.orange[200]!,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignInside,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: isLoading ? Colors.grey[50] : Colors.orange[50],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.videocam_outlined,
                        color: isLoading
                            ? Colors.grey[300]
                            : Colors.orange[700],
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Video',
                        style: TextStyle(
                          color: isLoading
                              ? Colors.grey[300]
                              : Colors.orange[700],
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBankInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
