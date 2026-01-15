import 'package:flutter/material.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';

class SupportRequestCard extends StatelessWidget {
  final OrderRequestModel request;
  final VoidCallback onTap;

  const SupportRequestCard({
    Key? key,
    required this.request,
    required this.onTap,
  }) : super(key: key);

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

  @override
  Widget build(BuildContext context) {
    final isProcessing = request.status == RequestStatus.dangXuLy;
    final statusColor = isProcessing ? Colors.orange : Colors.green;
    final statusLabel = isProcessing ? 'Đang xử lý' : 'Đã đóng';
    final requestTypeLabel = _getRequestTypeVietnamese(request.requestType);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    requestTypeLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              request.reason,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    requestTypeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF0000CD).withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'ID: ${request.requestId ?? request.id ?? ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
