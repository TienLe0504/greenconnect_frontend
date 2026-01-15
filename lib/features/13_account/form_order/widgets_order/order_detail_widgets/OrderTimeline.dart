// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderTimeline.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderTimeline extends StatefulWidget {
  final List<dynamic>? timeline;

  const OrderTimeline({Key? key, required this.timeline}) : super(key: key);

  @override
  State<OrderTimeline> createState() => _OrderTimelineState();
}

class _OrderTimelineState extends State<OrderTimeline> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    if (widget.timeline == null || widget.timeline!.isEmpty) {
      return const SizedBox.shrink();
    }

    final eventsToShow = _showAll
        ? widget.timeline!
        : widget.timeline!.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lịch sử đơn hàng',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(eventsToShow.length, (index) {
            final event = eventsToShow[index];
            final isLast = index == eventsToShow.length - 1 && _showAll;
            final isFirst = index == 0;

            // 📝 Parse from API response
            final status = event['status'] ?? '';
            final note = event['note'] ?? '';
            final createdAt = event['createdAt']; // ISO string

            // Format datetime
            DateTime? dateTime;
            String timeStr = '';
            String dateStr = '';

            if (createdAt != null) {
              try {
                dateTime = DateTime.parse(createdAt);
                final formatter = DateFormat('HH:mm');
                final dateFormatter = DateFormat('dd/MM/yyyy');
                timeStr = formatter.format(dateTime);
                dateStr = dateFormatter.format(dateTime);
              } catch (e) {
                timeStr = '';
                dateStr = '';
              }
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timeline indicator column
                Column(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFirst
                            ? _getStatusColor(status)
                            : Colors.grey.shade300,
                        border: Border.all(
                          color: isFirst
                              ? _getStatusColor(status)
                              : Colors.grey.shade400,
                          width: 2,
                        ),
                      ),
                      child: isFirst
                          ? const Icon(
                              Icons.check,
                              size: 12,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 60,
                        color: Colors.grey.shade300,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                // Content column
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (timeStr.isNotEmpty && dateStr.isNotEmpty)
                              Text(
                                '$timeStr $dateStr',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                            if (isFirst) ...[
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    status,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _translateStatus(status),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getStatusColor(status),
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          note.isNotEmpty
                              ? _convertStatusInNote(note)
                              : _translateStatus(status),
                          style: TextStyle(
                            fontSize: 14,
                            color: isFirst
                                ? Colors.black87
                                : Colors.grey.shade700,
                            fontWeight: isFirst
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
          if (widget.timeline!.length > 3)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _showAll = !_showAll;
                  });
                },
                child: Text(
                  _showAll ? 'Thu gọn' : 'Xem thêm',
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontSize: 14,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 🔄 Convert status codes trong note text
  String _convertStatusInNote(String note) {
    // Replace các status code trong note với Vietnamese text
    String result = note;
    result = result.replaceAll('DANG_CHO', 'Đang chờ xác nhận');
    result = result.replaceAll('DA_XAC_NHAN', 'Đã xác nhận');
    result = result.replaceAll('DANG_GIAO', 'Đang giao hàng');
    result = result.replaceAll('DA_GIAO', 'Đã giao hàng');
    result = result.replaceAll('YEU_CAU_TRA_HANG', 'Yêu cầu trả hàng');
    result = result.replaceAll('TRA_HANG_THANH_CONG', 'Trả hàng thành công');
    result = result.replaceAll('TRA_HANG_THAT_BAI', 'Trả hàng thất bại');
    result = result.replaceAll('DA_HUY', 'Đã hủy');
    result = result.replaceAll('CHUA_THANH_TOAN', 'Chưa thanh toán');
    result = result.replaceAll('DA_THANH_TOAN', 'Đã thanh toán');
    return result;
  }

  /// 🔄 Translate order status
  String _translateStatus(String status) {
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
      default:
        return status;
    }
  }

  /// 🎨 Get status color
  Color _getStatusColor(String status) {
    switch (status) {
      case 'DANG_CHO':
        return Colors.orange;
      case 'DA_XAC_NHAN':
        return Colors.blue;
      case 'DANG_GIAO':
        return Colors.purple;
      case 'DA_GIAO':
        return Colors.green;
      case 'YEU_CAU_TRA_HANG':
        return Colors.orange;
      case 'TRA_HANG_THANH_CONG':
        return Colors.teal;
      case 'TRA_HANG_THAT_BAI':
        return Colors.deepOrange;
      case 'DA_HUY':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
