import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/orders/orders_cubit.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final String returnDateFilter;
  final String returnStatusFilter;
  final int returnPage;

  const OrderDetailScreen({
    Key? key,
    required this.orderId,
    this.returnDateFilter = 'all',
    this.returnStatusFilter = 'all',
    this.returnPage = 0,
  }) : super(key: key);

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _orderData;
  String? _error;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    print('[OrderDetailScreen] initState - orderId=${widget.orderId}');
    _fetchOrderDetails();
  }

  /// Detect khi GoRouter navigate với orderId mới
  @override
  void didUpdateWidget(OrderDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Nếu orderId thay đổi → clear data cũ và reload
    if (oldWidget.orderId != widget.orderId) {
      print(
        '[OrderDetailScreen] didUpdateWidget - orderId changed: ${oldWidget.orderId} → ${widget.orderId}',
      );
      setState(() {
        _orderData = null; // ✅ Clear data cũ
        _error = null;
      });
      _fetchOrderDetails();
    }
  }

  Future<void> _fetchOrderDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final cubit = context.read<OrdersCubit>();
      final data = await cubit.getOrderDetail(widget.orderId);

      if (data == null) {
        throw Exception('Order detail not found');
      }

      print('🔍 [OrderDetailScreen] Received data type: ${data.runtimeType}');
      print('🔍 [OrderDetailScreen] Received data keys: ${data.keys}');
      print('🔍 [OrderDetailScreen] recipientName: ${data['recipientName']}');
      print('🔍 [OrderDetailScreen] orderCode: ${data['orderCode']}');

      // ✅ Kiểm tra mounted trước khi setState (tránh memory leak)
      if (mounted) {
        setState(() {
          _orderData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ [OrderDetailScreen] Error: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleOrderStatusChange(String newStatus) async {
    if (_isUpdating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Xác nhận cập nhật',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Bạn có chắc muốn cập nhật trạng thái đơn hàng?',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isUpdating = true);

    try {
      await context.read<OrdersCubit>().updateOrderStatusWithCashback(
        orderId: widget.orderId,
        newStatus: newStatus,
      );

      await _fetchOrderDetails();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cập nhật trạng thái đơn hàng thành công'),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _handlePaymentStatusChange(String newStatus) async {
    if (_isUpdating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Xác nhận cập nhật',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Bạn có chắc muốn cập nhật trạng thái thanh toán?',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isUpdating = true);

    try {
      await context.read<OrdersCubit>().updateOrderPaymentStatus(
        orderId: widget.orderId,
        newPaymentStatus: newStatus,
      );

      await _fetchOrderDetails();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cập nhật trạng thái thanh toán thành công'),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Chi tiết Đơn hàng',
      currentRoute: '/manage/orders', // Giữ highlight cho tab "Đơn hàng"
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(context),
            const SizedBox(height: 24),

            // Body
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AdminColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Có lỗi xảy ra',
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: GoogleFonts.montserrat(
                          color: AdminColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _fetchOrderDetails,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_orderData == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('Không có dữ liệu đơn hàng.'),
                ),
              )
            else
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
                  context.go(
                    '/manage/orders/${widget.returnDateFilter}/${widget.returnStatusFilter}/${widget.returnPage}',
                  );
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
                      _isLoading
                          ? 'Đang tải...'
                          : 'Chi tiết đơn: ${_orderData?['orderCode'] ?? ''}',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isLoading
                          ? ''
                          : 'Đặt lúc: ${_orderData?['orderDate'] != null ? DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(_orderData!['orderDate'])) : 'N/A'}',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: AdminColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // --- NÚT HÀNH ĐỘNG ---
        // Row(
        //   children: [
        //     TextButton.icon(
        //       onPressed: _isLoading
        //           ? null
        //           : () {
        //               /* Logic in hóa đơn */
        //             },
        //       icon: Icon(Icons.print_outlined, size: 16),
        //       label: Text(
        //         'In hóa đơn',
        //         style: GoogleFonts.montserrat(
        //           fontWeight: FontWeight.w600,
        //           color: AdminColors.textSecondary,
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  // --- CỘT TRÁI ---

  Widget _buildLeftColumn() {
    return Column(
      children: [
        _buildOrderItemsCard(),
        const SizedBox(height: 24),
        _buildTimelineCard(),
      ],
    );
  }

  Widget _buildOrderItemsCard() {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    final items = (_orderData!['orderItems'] as List<dynamic>?) ?? [];

    return _buildCard(
      title: 'Danh sách sản phẩm (${items.length})',
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: _buildHeaderCell('Sản phẩm', align: TextAlign.left),
                ),
                Expanded(
                  flex: 2,
                  child: _buildHeaderCell('Đơn giá', align: TextAlign.right),
                ),
                Expanded(
                  flex: 1,
                  child: _buildHeaderCell('SL', align: TextAlign.right),
                ),
                Expanded(
                  flex: 2,
                  child: _buildHeaderCell('Thành tiền', align: TextAlign.right),
                ),
              ],
            ),
          ),
          // Rows
          ...items.map((item) {
            final itemMap = item as Map<String, dynamic>;
            final totalItemPrice =
                (itemMap['sellingPricePerUnit'] ?? 0) *
                (itemMap['quantity'] ?? 0);
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              child: Row(
                children: [
                  // Sản phẩm
                  Expanded(
                    flex: 4,
                    child: Row(
                      children: [
                        CachedImageWidget(
                          imageUrl: itemMap['productImageUrl'] ?? '',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(6),
                          errorWidget: Container(
                            width: 40,
                            height: 40,
                            color: AdminColors.background,
                            child: const Icon(Icons.image, size: 20),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                itemMap['productName'] ?? 'N/A',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Đơn vị: ${itemMap['unit'] ?? 'N/A'}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  color: AdminColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Đơn giá
                  Expanded(
                    flex: 2,
                    child: Text(
                      formatCurrency.format(
                        itemMap['sellingPricePerUnit'] ?? 0,
                      ),
                      style: GoogleFonts.montserrat(fontSize: 12),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  // Số lượng
                  Expanded(
                    flex: 1,
                    child: Text(
                      'x${itemMap['quantity'] ?? 0}',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  // Thành tiền
                  Expanded(
                    flex: 2,
                    child: Text(
                      formatCurrency.format(totalItemPrice),
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    final history = (_orderData!['statusHistory'] as List<dynamic>?) ?? [];

    return _buildCard(
      title: 'Lịch sử đơn hàng',
      child: history.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Chưa có lịch sử',
                style: GoogleFonts.montserrat(color: AdminColors.textSecondary),
              ),
            )
          : Column(
              children: history.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value as Map<String, dynamic>;
                final isLast = index == history.length - 1;

                return _buildTimelineTile(
                  status: item['status'] ?? '',
                  note: item['note'] ?? '',
                  time: DateTime.parse(
                    item['updatedTime'] ?? DateTime.now().toIso8601String(),
                  ),
                  isLast: isLast,
                );
              }).toList(),
            ),
    );
  }

  // --- CỘT PHẢI ---

  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildActionsCard(), // *** PHẦN CẬP NHẬT ***
        const SizedBox(height: 24),
        _buildCustomerCard(),
        const SizedBox(height: 24),
        _buildPaymentCard(),
      ],
    );
  }

  Widget _buildActionsCard() {
    final currentOrderStatus = _orderData!['orderStatus'] ?? 'DANG_CHO';
    final currentPaymentStatus =
        _orderData!['paymentStatus'] ?? 'CHUA_THANH_TOAN';

    return _buildCard(
      title: 'Cập nhật trạng thái',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Payment Status Dropdown
          Text(
            'Trạng thái thanh toán',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: currentPaymentStatus,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            items:
                [
                  {'value': 'CHUA_THANH_TOAN', 'label': 'Chưa thanh toán'},
                  {'value': 'DA_THANH_TOAN', 'label': 'Đã thanh toán'},
                  {'value': 'THAT_BAI', 'label': 'Thất bại'},
                ].map((item) {
                  return DropdownMenuItem<String>(
                    value: item['value'],
                    child: Text(
                      item['label']!,
                      style: GoogleFonts.montserrat(fontSize: 13),
                    ),
                  );
                }).toList(),
            onChanged: _isUpdating
                ? null
                : (newStatus) {
                    if (newStatus != null &&
                        newStatus != currentPaymentStatus) {
                      _handlePaymentStatusChange(newStatus);
                    }
                  },
          ),
          const SizedBox(height: 16),
          // Order Status Dropdown
          Text(
            'Trạng thái đơn hàng',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: currentOrderStatus,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            items:
                [
                  {'value': 'DANG_CHO', 'label': 'Đang chờ'},
                  {'value': 'DA_XAC_NHAN', 'label': 'Đã xác nhận'},
                  {'value': 'DANG_GIAO', 'label': 'Đang giao'},
                  {'value': 'DA_GIAO', 'label': 'Đã giao'},
                  {'value': 'YEU_CAU_TRA_HANG', 'label': 'Yêu cầu trả hàng'},
                  {
                    'value': 'TRA_HANG_THANH_CONG',
                    'label': 'Trả hàng thành công',
                  },
                  {'value': 'TRA_HANG_THAT_BAI', 'label': 'Trả hàng thất bại'},
                  {'value': 'DA_HUY', 'label': 'Đã hủy'},
                ].map((item) {
                  return DropdownMenuItem<String>(
                    value: item['value'],
                    child: Text(
                      item['label']!,
                      style: GoogleFonts.montserrat(fontSize: 13),
                    ),
                  );
                }).toList(),
            onChanged: _isUpdating
                ? null
                : (newStatus) {
                    if (newStatus != null && newStatus != currentOrderStatus) {
                      _handleOrderStatusChange(newStatus);
                    }
                  },
          ),
          if (_isUpdating)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Đang cập nhật...',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard() {
    return _buildCard(
      title: 'Thông tin khách hàng',
      child: Column(
        children: [
          _buildInfoRow('Họ tên', _orderData!['recipientName'] ?? 'N/A'),
          const SizedBox(height: 12),
          _buildInfoRow('SĐT', _orderData!['recipientPhone'] ?? 'N/A'),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Địa chỉ',
            _orderData!['deliveryAddress'] ?? 'N/A',
            isAddress: true,
          ),
          if (_orderData!['customerNote'] != null &&
              _orderData!['customerNote'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildInfoRow('Ghi chú', _orderData!['customerNote']),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return _buildCard(
      title: 'Thông tin thanh toán',
      child: Column(
        children: [
          _buildInfoRow(
            'Tổng sản phẩm',
            formatCurrency.format(_orderData!['totalProductAmount'] ?? 0),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Phí vận chuyển',
            formatCurrency.format(_orderData!['shippingFee'] ?? 0),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Giảm giá',
            '- ${formatCurrency.format(_orderData!['discountAmount'] ?? 0)}',
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Thuế', formatCurrency.format(_orderData!['tax'] ?? 0)),
          const Divider(height: 24, thickness: 1),
          _buildInfoRow(
            'Tổng thanh toán',
            formatCurrency.format(_orderData!['totalPayment'] ?? 0),
            isTotal: true,
          ),
          const SizedBox(height: 8),
          _buildInfoRow('Phương thức', _orderData!['paymentMethod'] ?? 'N/A'),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  // (Copy từ file list)
  Widget _buildOrderStatusBadge(String status) {
    Color color;
    String text = _translateStatus(status);
    switch (status) {
      case 'DANG_CHO':
        color = AdminColors.warning;
        break;
      case 'DA_XAC_NHAN':
        color = AdminColors.info;
        break;
      case 'DANG_GIAO':
        color = Colors.blue;
        break;
      case 'DA_GIAO':
        color = AdminColors.success;
        break;
      case 'YEU_CAU_TRA_HANG':
        color = Colors.orange;
        break;
      case 'TRA_HANG_THANH_CONG':
        color = Colors.teal;
        break;
      case 'TRA_HANG_THAT_BAI':
        color = Colors.deepOrange;
        break;
      case 'DA_HUY':
        color = AdminColors.error;
        break;
      default:
        color = AdminColors.textHint;
    }
    return _buildStatusTag(text, color);
  }

  // (Copy từ file list)
  Widget _buildPaymentStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case 'DA_THANH_TOAN':
        color = AdminColors.success;
        text = 'Đã thanh toán';
        break;
      case 'CHUA_THANH_TOAN':
        color = AdminColors.warning;
        text = 'Chưa thanh toán';
        break;
      case 'THAT_BAI':
        color = AdminColors.error;
        text = 'Thất bại';
        break;
      default:
        color = AdminColors.textHint;
        text = status;
    }
    return _buildStatusTag(text, color);
  }

  // (Copy từ file list)
  Widget _buildStatusTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // (Copy từ file list)
  Widget _buildHeaderCell(String text, {TextAlign align = TextAlign.center}) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AdminColors.textSecondary,
      ),
      textAlign: align,
    );
  }

  // Widget hiển thị dòng thông tin
  Widget _buildInfoRow(
    String label,
    String value, {
    bool isTotal = false,
    bool isAddress = false,
    Widget? valueWidget,
  }) {
    return Row(
      crossAxisAlignment: isAddress
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: isTotal ? 14 : 12,
            color: isTotal
                ? AdminColors.textPrimary
                : AdminColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child:
              valueWidget ??
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontSize: isTotal ? 16 : 13,
                  color: AdminColors.textPrimary,
                  fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
                ),
                textAlign: TextAlign.right,
              ),
        ),
      ],
    );
  }

  // Widget cho timeline
  Widget _buildTimelineTile({
    required String status,
    required String note,
    required DateTime time,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cột Icon và đường kẻ
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AdminColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: AdminColors.primary),
              ),
              child: Icon(Icons.check, size: 12, color: AdminColors.primary),
            ),
            if (!isLast)
              Container(width: 1, height: 40, color: AdminColors.border),
          ],
        ),
        const SizedBox(width: 12),
        // Cột nội dung
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _translateStatus(status),
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (note.isNotEmpty)
                Text(
                  note,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
              Text(
                DateFormat('dd/MM/yyyy, HH:mm').format(time),
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  color: AdminColors.textHint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget chung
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

  // Hàm dịch status (bao gồm order status, payment status, loyalty points)
  String _translateStatus(String status) {
    // ============ TRẠNG THÁI ĐƠN HÀNG (8 loại) ============
    switch (status) {
      case 'DANG_CHO':
        return 'Đang chờ xác nhận';
      case 'DA_XAC_NHAN':
        return 'Đã xác nhận';
      case 'DANG_GIAO':
        return 'Đang giao hàng';
      case 'DA_GIAO':
        return 'Đã giao hàng';
      case 'YEU_CAU_TRA_HANG':
        return 'Yêu cầu trả hàng';
      case 'TRA_HANG_THANH_CONG':
        return 'Trả hàng thành công';
      case 'TRA_HANG_THAT_BAI':
        return 'Trả hàng thất bại';
      case 'DA_HUY':
        return 'Đã hủy';

      // ============ TRẠNG THÁI THANH TOÁN (3 loại) ============
      case 'PAYMENT_STATUS: CHUA_THANH_TOAN':
        return 'Chưa thanh toán';
      case 'PAYMENT_STATUS: DA_THANH_TOAN':
        return 'Đã thanh toán';
      case 'PAYMENT_STATUS: THAT_BAI':
        return 'Thanh toán thất bại';

      // ============ ĐIỂM TÍCH LŨY (2 loại) ============
      case 'LOYALTY_POINTS_AWARDED':
        return 'Đã tặng điểm thưởng';
      case 'LOYALTY_POINTS_ROLLBACK':
        return 'Hoàn trả điểm thưởng';

      default:
        return status;
    }
  }
}
