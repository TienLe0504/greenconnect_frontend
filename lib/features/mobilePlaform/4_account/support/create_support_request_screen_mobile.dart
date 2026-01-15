import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_response.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_support/bloc/support_request_cubit.dart';
import 'package:green_connect/features/13_account/Profile/widgets/bank_account_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class CreateSupportRequestScreenMobile extends StatefulWidget {
  final String? initialOrderCode; // 🆕 Mã đơn hàng điền sẵn
  final String?
  initialRequestType; // 🆕 Loại yêu cầu điền sẵn (HOAN_TIEN, HO_TRO, etc.)
  final bool hideRefundOption; // 🆕 Ẩn option "Hoàn tiền" từ dropdown
  final bool showOnlyRefund; // 🆕 CHỈ hiện "Hoàn tiền", ẩn tất cả options khác
  final String? paymentMethod; // 🆕 Phương thức thanh toán: 'VNPAY' hoặc 'COD'

  const CreateSupportRequestScreenMobile({
    Key? key,
    this.initialOrderCode,
    this.initialRequestType,
    this.hideRefundOption =
        true, // 🔹 Default: ẨN "Hoàn tiền" - chỉ hiện 4 options (Hỗ trợ, Tư vấn, Báo lỗi, Góp ý)
    this.showOnlyRefund = false, // 🔹 Default: hiện 4 options còn lại
    this.paymentMethod,
  }) : super(key: key);

  @override
  State<CreateSupportRequestScreenMobile> createState() =>
      _CreateSupportRequestScreenMobileState();
}

class _CreateSupportRequestScreenMobileState
    extends State<CreateSupportRequestScreenMobile> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedRequestType;
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _orderCodeController = TextEditingController();

  List<XFile> _selectedMedia = [];
  final ImagePicker _picker = ImagePicker();
  bool _bankInfoSaved =
      false; // 🆕 Track nếu user đã nhập/lưu bank info (for COD)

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

  /// 🆕 Load giá trị điền sẵn từ parameters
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

  Future<void> _pickMedia() async {
    if (_selectedMedia.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chỉ được chọn tối đa 3 file')),
      );
      return;
    }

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

  Future<Widget> _buildMediaThumbnail(XFile media, bool isVideo) async {
    try {
      if (isVideo) {
        // ✅ Extract thumbnail from video
        try {
          final uint8list = await VideoThumbnail.thumbnailData(
            video: media.path,
            imageFormat: ImageFormat.PNG,
            maxWidth: 80,
            quality: 75,
          );

          if (uint8list != null) {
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
                    child: Image.memory(uint8list, fit: BoxFit.cover),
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
          }
        } catch (e) {
          print('⚠️ Error generating video thumbnail: $e');
        }

        // Fallback: Show gradient with icon if thumbnail fails
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                VideoThumbnailWidget(videoPath: media.path),
                Container(color: Colors.black.withOpacity(0.1)),
                const Center(
                  child: Icon(
                    Icons.play_circle_filled,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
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
            ),
          ),
        );
      } else {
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
                return Icon(Icons.error_outline, color: Colors.grey[400]);
              },
            ),
          ),
        );
      }
    } catch (e) {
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

    // ✅ Track nếu user đã save bank info (for COD validation)
    if (mounted && result == true) {
      setState(() {
        _bankInfoSaved = true; // 🔹 Đánh dấu đã lưu
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRequestType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn loại yêu cầu')),
      );
      return;
    }

    if (_selectedRequestType == RequestType.hoanTien &&
        _orderCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập mã đơn hàng')),
      );
      return;
    }

    // 🆕 Validation: COD payment requires bank info saved
    if (widget.paymentMethod == 'COD' &&
        _selectedRequestType == RequestType.hoanTien &&
        !_bankInfoSaved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập thông tin ngân hàng để hoàn tiền COD'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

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

      List<Map<String, String>> requestMedias = [];
      if (_selectedMedia.isNotEmpty) {
        final cloudinary = CloudinaryService();

        for (int i = 0; i < _selectedMedia.length; i++) {
          final media = _selectedMedia[i];
          final isVideo =
              media.path.toLowerCase().endsWith('.mp4') ||
              media.path.toLowerCase().endsWith('.mov');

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
        }
      }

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
      ScaffoldMessenger.of(context).clearSnackBars();

      context.read<OrderRequestCubit>().createOrderRequest(request);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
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

          // ✅ Refresh SupportRequestCubit để load lại data (giống web)
          final currentUser = context.read<UserProfileCubit>().getCurrentUser();
          if (currentUser?.id != null) {
            // Load tab "Đang xử lý" (default tab khi vừa tạo xong)
            context.read<SupportRequestCubit>().loadRequestsForTab(
              userId: currentUser!.id,
              status: 'DANG_XU_LY',
            );
          }

          Navigator.pop(context);
        } else if (state is OrderRequestError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('❌ ${state.message}')));
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: BlocBuilder<OrderRequestCubit, OrderRequestState>(
          builder: (context, state) {
            final isLoading = state is OrderRequestCreating;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRequestTypeSection(isLoading),
                    const SizedBox(height: 24),
                    if (_selectedRequestType == RequestType.hoanTien) ...[
                      _buildTextField(
                        label: 'Mã đơn hàng *',
                        hint: 'Nhập mã đơn hàng cần hoàn tiền',
                        controller: _orderCodeController,
                        maxLines: 1,
                        enabled: !isLoading,
                        validator: true,
                      ),
                      const SizedBox(height: 24),
                    ],
                    _buildTextField(
                      label: 'Mô tả chi tiết *',
                      hint: 'Vui lòng mô tả vấn đề bạn đang gặp',
                      controller: _descriptionController,
                      maxLines: 4,
                      enabled: !isLoading,
                      validator: true,
                    ),
                    const SizedBox(height: 24),
                    _buildFileUploadSection(isLoading),
                    const SizedBox(height: 24),
                    _buildTextField(
                      label: 'Email *',
                      hint: 'your@email.com',
                      controller: _emailController,
                      maxLines: 1,
                      enabled: !isLoading,
                      validator: true,
                      isEmail: true, // ✅ Validate email format
                    ),
                    const SizedBox(height: 24),
                    _buildTextField(
                      label: 'Số điện thoại *',
                      hint: 'Vui lòng nhập số điện thoại',
                      controller: _phoneController,
                      maxLines: 1,
                      enabled: !isLoading,
                      validator: true, // ✅ Bắt buộc nhập số điện thoại
                      isPhone: true, // ✅ Validate 10-11 số
                    ),
                    const SizedBox(height: 24),
                    if (_selectedRequestType == RequestType.hoanTien) ...[
                      _buildBankInfoSection(isLoading, user),
                      const SizedBox(height: 24),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submitRequest,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0074E9),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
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
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Gửi yêu cầu mới',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1951D2),
          fontFamily: 'Montserrat',
        ),
      ),
      centerTitle: true,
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
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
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
                      });
                    },
              items:
                  [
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
                      child: Text(_getRequestTypeVietnamese(type)),
                    );
                  }).toList(),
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
    bool validator = false,
    bool isEmail = false, // ✅ Thêm parameter
    bool isPhone = false, // ✅ Thêm parameter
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
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          enabled: enabled,
          validator: validator
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng điền trường này';
                  }
                  // ✅ Validate email
                  if (isEmail) {
                    final emailRegex = RegExp(
                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Email không hợp lệ';
                    }
                  }
                  // ✅ Validate phone (10-11 số)
                  if (isPhone) {
                    final phoneRegex = RegExp(r'^[0-9]{10,11}$');
                    if (!phoneRegex.hasMatch(value.trim())) {
                      return 'Số điện thoại phải có 10-11 số';
                    }
                  }
                  return null;
                }
              : null,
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
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue[700]!),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
          style: const TextStyle(fontSize: 14, fontFamily: 'Montserrat'),
        ),
      ],
    );
  }

  Widget _buildFileUploadSection(bool isLoading) {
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
                fontFamily: 'Montserrat',
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_selectedMedia.length}/3',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[700],
                  fontWeight: FontWeight.w600,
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
            ..._selectedMedia.asMap().entries.map((entry) {
              final index = entry.key;
              final media = entry.value;
              final isVideo =
                  media.path.toLowerCase().endsWith('.mp4') ||
                  media.path.toLowerCase().endsWith('.mov');

              return Stack(
                children: [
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
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      onTap: isLoading ? null : () => _removeMedia(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
            if (_selectedMedia.length < 3)
              InkWell(
                onTap: isLoading ? null : _pickMedia,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.photo_camera,
                        color: Colors.grey[400],
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ảnh',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_selectedMedia.length < 3)
              InkWell(
                onTap: isLoading ? null : _pickVideo,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.videocam, color: Colors.grey[400], size: 28),
                      const SizedBox(height: 4),
                      Text(
                        'Video',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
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

  Widget _buildBankInfoSection(bool isLoading, user) {
    final hasBankInfo =
        user?.nameAccountBank != null &&
        user?.nameBank != null &&
        user?.accountNumberBank != null;

    // 🔹 VNPAY: Ẩn hoàn toàn phần bank info
    if (widget.paymentMethod == 'VNPAY') {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Thông tin tài khoản ngân hàng',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontFamily: 'Montserrat',
              ),
            ),
            // 🔹 COD: Chỉ hiển thị button nếu đã lưu rồi
            if (widget.paymentMethod != 'COD' || _bankInfoSaved)
              TextButton(
                onPressed: isLoading ? null : _showBankAccountDialog,
                child: Text(
                  hasBankInfo ? 'Sửa' : 'Thêm',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF0074E9),
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // 🔹 COD: Nếu chưa lưu → Hiển thị button bắt buộc nhập
        if (widget.paymentMethod == 'COD' && !_bankInfoSaved) ...[
          Center(
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : _showBankAccountDialog,
              icon: const Icon(Icons.account_balance, size: 20),
              label: const Text(
                'Nhập thông tin ngân hàng',
                style: TextStyle(fontFamily: 'Montserrat'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A90E2), // 🔹 Lighter blue
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '* Bắt buộc với đơn hàng COD',
            style: TextStyle(
              fontSize: 12,
              color: Colors.red[700],
              fontStyle: FontStyle.italic,
              fontFamily: 'Montserrat',
            ),
            textAlign: TextAlign.center,
          ),
        ]
        // 🔹 COD đã lưu hoặc payment method khác: Hiển thị bank info
        else if (hasBankInfo) ...[
          _buildBankInfoRow('Chủ tài khoản', user!.nameAccountBank ?? ''),
          const SizedBox(height: 8),
          _buildBankInfoRow('Ngân hàng', user.nameBank ?? ''),
          const SizedBox(height: 8),
          _buildBankInfoRow(
            'Số tài khoản',
            user.accountNumberBank?.toString() ?? '',
          ),
          const SizedBox(height: 8),
          _buildBankInfoRow('Mã ngân hàng', user.nameBankCode ?? ''),
        ] else
          Text(
            'Chưa có thông tin tài khoản ngân hàng',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
              fontFamily: 'Montserrat',
            ),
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
              fontSize: 14,
              color: Colors.grey[600],
              fontFamily: 'Montserrat',
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ],
    );
  }
}

/// ✅ Widget to load video thumbnail asynchronously
class VideoThumbnailWidget extends StatefulWidget {
  final String videoPath;
  const VideoThumbnailWidget({Key? key, required this.videoPath})
    : super(key: key);

  @override
  State<VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<VideoThumbnailWidget> {
  Uint8List? _thumbnailBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateThumbnail();
  }

  Future<void> _generateThumbnail() async {
    try {
      // ✅ For local video files (from picker), extract thumbnail
      final uint8list = await VideoThumbnail.thumbnailData(
        video: widget.videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 200,
        quality: 50,
      );

      if (mounted) {
        setState(() {
          _thumbnailBytes = uint8list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('⚠️ Error generating thumbnail: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_thumbnailBytes != null) {
      return Image.memory(
        _thumbnailBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green[50]!, Colors.green[100]!],
        ),
      ),
    );
  }
}
