import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_request.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:intl/intl.dart';

// --- Helper Validator (Nếu bạn chưa có) ---
class Validators {
  static String? required(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    return null;
  }

  static String? isNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    if (double.tryParse(value) == null) {
      return 'Vui lòng nhập một số hợp lệ';
    }
    return null;
  }
}
// -----------------------------------------

class VoucherAddScreen extends StatefulWidget {
  const VoucherAddScreen({Key? key}) : super(key: key);

  @override
  State<VoucherAddScreen> createState() => _VoucherAddScreenState();
}

class _VoucherAddScreenState extends State<VoucherAddScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers cho Form
  final _voucherCodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _discountValueController = TextEditingController();
  final _maxDiscountAmountController = TextEditingController();
  final _minOrderValueController = TextEditingController(text: '0');
  final _maxUsageCountController = TextEditingController();
  final _usageLimitPerUserController = TextEditingController(text: '1');

  // State cho các trường khác
  String _voucherType = 'FIXED_AMOUNT'; // 'FIXED_AMOUNT' hoặc 'PERCENTAGE'
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  bool _isActive = true;

  // ✅ Biến để chặn double click khi submit
  bool _isSubmitting = false;

  @override
  void dispose() {
    _voucherCodeController.dispose();
    _descriptionController.dispose();
    _discountValueController.dispose();
    _maxDiscountAmountController.dispose();
    _minOrderValueController.dispose();
    _maxUsageCountController.dispose();
    _usageLimitPerUserController.dispose();
    super.dispose();
  }

  // ✅ Clear tất cả form khi thành công
  void _clearForm() {
    // Clear ALL controllers (bao gồm cả voucherCode)
    _voucherCodeController.clear();
    _descriptionController.clear();
    _discountValueController.clear();
    _maxDiscountAmountController.clear();
    _maxUsageCountController.clear();

    // Set state và reset giá trị mặc định + reset _isSubmitting
    setState(() {
      _minOrderValueController.text = '0';
      _usageLimitPerUserController.text = '1';
      _voucherType = 'FIXED_AMOUNT';
      _startDate = DateTime.now();
      _endDate = DateTime.now().add(const Duration(days: 30));
      _isActive = true;
      _isSubmitting = false; // ✅ Reset trạng thái submit
    });

    // ✅ Reset form validation SAU khi clear để tránh restore giá trị cũ
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _formKey.currentState?.reset();
      }
    });
  }

  // Hàm chọn ngày
  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    if (picked != null &&
        picked != DateTimeRange(start: _startDate, end: _endDate)) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  // ✅ Lưu voucher với BLoC - BlocListener sẽ xử lý success/error
  void _saveVoucher() async {
    // ✅ Chặn double click - nếu đang submit thì return ngay
    if (_isSubmitting) {
      print('⚠️ [VoucherAdd] Blocked duplicate submit - already submitting');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ các trường bắt buộc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Đánh dấu đang submit để chặn các lần bấm tiếp theo
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Step 1: Create voucher request
      final request = VoucherCreateRequest(
        voucherCode: _voucherCodeController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        voucherType: _voucherType,
        discountValue: double.tryParse(_discountValueController.text) ?? 0,
        maxDiscountAmount: _voucherType == 'PERCENTAGE'
            ? double.tryParse(_maxDiscountAmountController.text)
            : null,
        minOrderValue: double.tryParse(_minOrderValueController.text) ?? 0,
        maxUsageCount: int.tryParse(_maxUsageCountController.text) ?? 0,
        startDate: _startDate,
        endDate: _endDate,
        usageLimitPerUser: int.tryParse(_usageLimitPerUserController.text) ?? 1,
        isActive: _isActive,
      );

      if (!mounted) return;

      // ✅ Gọi Cubit để create voucher
      // BlocListener bên dưới sẽ handle success (clear form) hoặc error (giữ nguyên form)
      context.read<VouchersCubit>().createVoucher(request);
    } catch (e) {
      // ✅ Reset trạng thái submit khi có lỗi validation
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Thêm BlocListener để xử lý success/error
    return BlocListener<VouchersCubit, VouchersState>(
      // ✅ Chỉ lắng nghe khi state THAY ĐỔI (tránh xử lý lại state cũ)
      listenWhen: (previous, current) {
        // Chỉ listen khi state mới khác state cũ
        return previous != current;
      },
      listener: (context, state) {
        // ✅ Khi tạo voucher thành công
        if (state is VoucherOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Tạo voucher thành công!'),
              backgroundColor: AdminColors.success,
              duration: Duration(seconds: 2),
            ),
          );
          // ✅ Clear toàn bộ form để tiếp tục tạo voucher mới (bao gồm reset _isSubmitting)
          _clearForm();
          return;
        }

        // ✅ Khi có lỗi từ server - KHÔNG clear form, giữ nguyên dữ liệu
        if (state is VoucherOperationError) {
          // ✅ Reset trạng thái submit để user có thể thử lại
          setState(() {
            _isSubmitting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ ${state.message}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
          // KHÔNG clear form - giữ nguyên dữ liệu để user sửa
        }
      },
      child: AdminLayout(
        pageTitle: 'Tạo Voucher',
        currentRoute: '/manage/vouchers',
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(context),
                const SizedBox(height: 24),

                // Layout Responsive
                LayoutBuilder(
                  builder: (context, constraints) {
                    const double breakpoint = 960;
                    if (constraints.maxWidth > breakpoint) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: _buildLeftColumn()),
                          const SizedBox(width: 24),
                          Expanded(flex: 1, child: _buildRightColumn()),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          _buildLeftColumn(),
                          const SizedBox(height: 24),
                          _buildRightColumn(),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // --- CỤM TIÊU ĐỀ ---
        Expanded(
          child: Row(
            children: [
              // --- NÚT BACK ---
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  // ✅ Lấy tab/page từ URL (giống supplier)
                  final uri = GoRouterState.of(context).uri;
                  final pathSegments = uri.pathSegments;
                  final currentTab = pathSegments.length > 3
                      ? pathSegments[3]
                      : 'all';
                  final currentPage = pathSegments.length > 4
                      ? pathSegments[4]
                      : '1';

                  context.go('/manage/vouchers/$currentTab/$currentPage');
                },
                tooltip: 'Quay lại danh sách',
              ),
              const SizedBox(width: 8),
              // --- TIÊU ĐỀ ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tạo Voucher mới',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // --- CỤM NÚT LƯU/HỦY ---
        Row(
          children: [
            TextButton(
              onPressed: () {
                // ✅ Lấy tab/page từ URL (giống supplier)
                final uri = GoRouterState.of(context).uri;
                final pathSegments = uri.pathSegments;
                final currentTab = pathSegments.length > 3
                    ? pathSegments[3]
                    : 'all';
                final currentPage = pathSegments.length > 4
                    ? pathSegments[4]
                    : '1';

                context.go('/manage/vouchers/$currentTab/$currentPage');
              },
              child: Text(
                'Hủy bỏ',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // ✅ Disable nút khi đang submit để tránh double click
            ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _saveVoucher,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _isSubmitting ? 'Đang lưu...' : 'Lưu voucher',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isSubmitting
                    ? AdminColors.primary.withOpacity(0.6)
                    : AdminColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- CỘT TRÁI ---

  Widget _buildLeftColumn() {
    return Column(
      children: [
        _buildMainInfoCard(),
        const SizedBox(height: 24),
        _buildDiscountCard(),
        const SizedBox(height: 24),
        _buildUsageCard(),
      ],
    );
  }

  Widget _buildMainInfoCard() {
    return _buildCard(
      title: 'Thông tin chung',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _voucherCodeController,
            label: 'Mã voucher',
            hint: 'Ví dụ: SALEHE2025 (Để trống để tự tạo)',
            validator: Validators.required, // Bạn có thể bỏ nếu cho phép tự tạo
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _descriptionController,
            label: 'Mô tả',
            hint: 'Mô tả ngắn gọn mục đích của voucher',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountCard() {
    return _buildCard(
      title: 'Giá trị voucher',
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: _voucherType,
            decoration: _buildInputDecoration(label: 'Loại voucher'),
            items: [
              DropdownMenuItem(
                value: 'FIXED_AMOUNT',
                child: Text(
                  'Giảm theo số tiền cố định (VND)',
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              ),
              DropdownMenuItem(
                value: 'PERCENTAGE',
                child: Text(
                  'Giảm theo phần trăm (%)',
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              ),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _voucherType = val;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _discountValueController,
            label: _voucherType == 'FIXED_AMOUNT'
                ? 'Số tiền giảm (VND)'
                : 'Phần trăm giảm (%)',
            keyboardType: TextInputType.number,
            validator: Validators.isNumber,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          // --- HIỂN THỊ CÓ ĐIỀU KIỆN ---
          if (_voucherType == 'PERCENTAGE') ...[
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _maxDiscountAmountController,
              label: 'Số tiền giảm tối đa (VND)',
              hint: 'Bỏ trống nếu không giới hạn',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              // validator: Validators.isNumber, // Có thể null
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUsageCard() {
    return _buildCard(
      title: 'Điều kiện sử dụng',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _minOrderValueController,
            label: 'Giá trị đơn hàng tối thiểu (VND)',
            keyboardType: TextInputType.number,
            validator: Validators.isNumber,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextFormField(
                  controller: _maxUsageCountController,
                  label: 'Tổng số lần sử dụng',
                  keyboardType: TextInputType.number,
                  validator: Validators.isNumber,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextFormField(
                  controller: _usageLimitPerUserController,
                  label: 'Giới hạn mỗi khách hàng',
                  keyboardType: TextInputType.number,
                  validator: Validators.isNumber,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- CỘT PHẢI ---

  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildStatusCard(),
        const SizedBox(height: 24),
        _buildDateCard(),
      ],
    );
  }

  Widget _buildStatusCard() {
    return _buildCard(
      title: 'Trạng thái',
      child: SwitchListTile(
        title: Text(
          'Kích hoạt voucher',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          _isActive ? 'Voucher có thể được sử dụng' : 'Voucher đang tắt',
          style: GoogleFonts.montserrat(
            fontSize: 11,
            color: AdminColors.textSecondary,
          ),
        ),
        value: _isActive,
        onChanged: (val) => setState(() => _isActive = val),
        activeColor: AdminColors.success,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildDateCard() {
    return _buildCard(
      title: 'Thời gian hiệu lực',
      child: Column(
        children: [
          _buildInfoRow(
            'Ngày bắt đầu',
            DateFormat('dd/MM/yyyy').format(_startDate),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Ngày kết thúc',
            DateFormat('dd/MM/yyyy').format(_endDate),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _selectDateRange,
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(
                'Chọn khoảng ngày',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // Dùng chung cho Form
  InputDecoration _buildInputDecoration({required String label, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: GoogleFonts.montserrat(
        color: AdminColors.textSecondary,
        fontSize: 12,
      ),
      hintStyle: GoogleFonts.montserrat(
        color: AdminColors.textHint,
        fontSize: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AdminColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AdminColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AdminColors.primary, width: 2),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.montserrat(fontSize: 12),
      decoration: _buildInputDecoration(label: label, hint: hint),
    );
  }

  // Dùng cho card (chỉ đọc)
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: AdminColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: AdminColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
