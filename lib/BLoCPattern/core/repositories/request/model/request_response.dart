import 'request_model.dart';

/// Create Request Response
class CreateRequestRequest {
  final String? orderCode;
  final String? orderId;
  final String requestType; // HO_TRO, HOAN_TIEN, TU_VAN, LOI, GOP_Y
  final String reason;
  final String? email;
  final String? phoneNumber;
  final String status; // DANG_XU_LY, HOAN_THANH
  final double? refundAmount;
  final String? refundStatus;
  final String? customerBankAccountName;
  final String? customerBankAccountNumber;
  final String? customerBankName;
  final String? customerBankCode;
  final List<Map<String, String>>?
  requestMedias; // [{"mediaUrl": "...", "mediaType": "IMAGE|VIDEO"}]

  CreateRequestRequest({
    this.orderCode,
    this.orderId,
    required this.requestType,
    required this.reason,
    this.email,
    this.phoneNumber,
    this.status = 'DANG_XU_LY',
    this.refundAmount,
    this.refundStatus,
    this.customerBankAccountName,
    this.customerBankAccountNumber,
    this.customerBankName,
    this.customerBankCode,
    this.requestMedias,
  });

  /// Convert to JSON - chỉ gửi field không null
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'requestType': requestType,
      'reason': reason,
      'status': status,
    };

    if (orderCode != null) data['orderCode'] = orderCode;
    if (orderId != null) data['orderId'] = orderId;
    if (email != null) data['email'] = email;
    if (phoneNumber != null) data['phoneNumber'] = phoneNumber;
    if (refundAmount != null) data['refundAmount'] = refundAmount;
    if (refundStatus != null) data['refundStatus'] = refundStatus;
    if (customerBankAccountName != null) {
      data['customerBankAccountName'] = customerBankAccountName;
    }
    if (customerBankAccountNumber != null) {
      data['customerBankAccountNumber'] = customerBankAccountNumber;
    }
    if (customerBankName != null) data['customerBankName'] = customerBankName;
    if (customerBankCode != null) data['customerBankCode'] = customerBankCode;
    if (requestMedias != null && requestMedias!.isNotEmpty) {
      data['requestMedias'] = requestMedias;
    }

    return data;
  }
}

/// Update Request Request
class UpdateRequestRequest {
  final String? orderCode;
  final String? orderId;
  final String? requestType;
  final String? reason;
  final String? email;
  final String? phoneNumber;
  final String? status;
  final double? refundAmount;
  final String? refundStatus;
  final String? customerBankAccountName;
  final String? customerBankAccountNumber;
  final String? customerBankName;
  final String? customerBankCode;
  final String? reply;
  final List<Map<String, String>>? requestMedias;

  UpdateRequestRequest({
    this.orderCode,
    this.orderId,
    this.requestType,
    this.reason,
    this.email,
    this.phoneNumber,
    this.status,
    this.refundAmount,
    this.refundStatus,
    this.customerBankAccountName,
    this.customerBankAccountNumber,
    this.customerBankName,
    this.customerBankCode,
    this.reply,
    this.requestMedias,
  });

  /// Convert to JSON - chỉ gửi field không null
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (orderCode != null) data['orderCode'] = orderCode;
    if (orderId != null) data['orderId'] = orderId;
    if (requestType != null) data['requestType'] = requestType;
    if (reason != null) data['reason'] = reason;
    if (email != null) data['email'] = email;
    if (phoneNumber != null) data['phoneNumber'] = phoneNumber;
    if (status != null) data['status'] = status;
    if (refundAmount != null) data['refundAmount'] = refundAmount;
    if (refundStatus != null) data['refundStatus'] = refundStatus;
    if (customerBankAccountName != null) {
      data['customerBankAccountName'] = customerBankAccountName;
    }
    if (customerBankAccountNumber != null) {
      data['customerBankAccountNumber'] = customerBankAccountNumber;
    }
    if (customerBankName != null) data['customerBankName'] = customerBankName;
    if (customerBankCode != null) data['customerBankCode'] = customerBankCode;
    if (reply != null) data['reply'] = reply;
    if (requestMedias != null && requestMedias!.isNotEmpty) {
      data['requestMedias'] = requestMedias;
    }

    return data;
  }
}
