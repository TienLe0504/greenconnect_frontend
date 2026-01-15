import 'request_media_model.dart';

/// Order Request Model - Yêu cầu đơn hàng
class OrderRequestModel {
  final String? id;
  final dynamic requestId;
  final String? orderCode;
  final String? orderId;
  final String? userId;
  final String requestType;
  final String? createdBy;
  final String reason;
  final String? email;
  final String? phoneNumber;
  final String status;
  final double? refundAmount;
  final String? refundStatus;
  final String? customerBankAccountName;
  final dynamic customerBankAccountNumber;
  final String? customerBankName;
  final String? customerBankCode;
  final String? processedByAdminId;
  final String? reply;
  final List<RequestMediaModel>? requestMedias;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderRequestModel({
    this.id,
    this.requestId,
    this.orderCode,
    this.orderId,
    this.userId,
    required this.requestType,
    this.createdBy,
    required this.reason,
    this.email,
    this.phoneNumber,
    required this.status,
    this.refundAmount,
    this.refundStatus,
    this.customerBankAccountName,
    this.customerBankAccountNumber,
    this.customerBankName,
    this.customerBankCode,
    this.processedByAdminId,
    this.reply,
    this.requestMedias,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderRequestModel.fromJson(Map<String, dynamic> json) {
    return OrderRequestModel(
      id: json['id'] as String?,
      requestId: json['requestId'],
      orderCode: json['orderCode'] as String?,
      orderId: json['orderId'] as String?,
      userId: json['userId'] as String?,
      requestType: json['requestType'] as String,
      createdBy: json['createdBy'] as String?,
      reason: json['reason'] as String,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      status: json['status'] as String,
      refundAmount: json['refundAmount'] != null
          ? (json['refundAmount'] as num).toDouble()
          : null,
      refundStatus: json['refundStatus'] as String?,
      customerBankAccountName: json['customerBankAccountName'] as String?,
      customerBankAccountNumber: json['customerBankAccountNumber'],
      customerBankName: json['customerBankName'] as String?,
      customerBankCode: json['customerBankCode'] as String?,
      processedByAdminId: json['processedByAdminId'] as String?,
      reply: json['reply'] as String?,
      requestMedias: json['requestMedias'] != null
          ? (json['requestMedias'] as List)
                .map(
                  (e) => RequestMediaModel.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'orderCode': orderCode,
      'orderId': orderId,
      'userId': userId,
      'requestType': requestType,
      'createdBy': createdBy,
      'reason': reason,
      'email': email,
      'phoneNumber': phoneNumber,
      'status': status,
      'refundAmount': refundAmount,
      'refundStatus': refundStatus,
      'customerBankAccountName': customerBankAccountName,
      'customerBankAccountNumber': customerBankAccountNumber,
      'customerBankName': customerBankName,
      'customerBankCode': customerBankCode,
      'processedByAdminId': processedByAdminId,
      'reply': reply,
      'requestMedias': requestMedias?.map((e) => e.toJson()).toList(),
      'createdAt': this.createdAt?.toIso8601String(),
      'updatedAt': this.updatedAt?.toIso8601String(),
    };
  }

  OrderRequestModel copyWith({
    String? id,
    dynamic requestId,
    String? orderCode,
    String? orderId,
    String? userId,
    String? requestType,
    String? createdBy,
    String? reason,
    String? email,
    String? phoneNumber,
    String? status,
    double? refundAmount,
    String? refundStatus,
    String? customerBankAccountName,
    dynamic customerBankAccountNumber,
    String? customerBankName,
    String? customerBankCode,
    String? processedByAdminId,
    String? reply,
    List<RequestMediaModel>? requestMedias,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderRequestModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      orderCode: orderCode ?? this.orderCode,
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      requestType: requestType ?? this.requestType,
      createdBy: createdBy ?? this.createdBy,
      reason: reason ?? this.reason,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      status: status ?? this.status,
      refundAmount: refundAmount ?? this.refundAmount,
      refundStatus: refundStatus ?? this.refundStatus,
      customerBankAccountName:
          customerBankAccountName ?? this.customerBankAccountName,
      customerBankAccountNumber:
          customerBankAccountNumber ?? this.customerBankAccountNumber,
      customerBankName: customerBankName ?? this.customerBankName,
      customerBankCode: customerBankCode ?? this.customerBankCode,
      processedByAdminId: processedByAdminId ?? this.processedByAdminId,
      reply: reply ?? this.reply,
      requestMedias: requestMedias ?? this.requestMedias,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Enums
class RequestType {
  static const String hoTro = 'HO_TRO';
  static const String hoanTien = 'HOAN_TIEN';
  static const String tuVan = 'TU_VAN';
  static const String loi = 'LOI';
  static const String gopY = 'GOP_Y';
}

class RequestStatus {
  static const String dangXuLy = 'DANG_XU_LY';
  static const String hoanThanh = 'HOAN_THANH';
}

class RefundStatus {
  static const String dangCho = 'DANG_CHO';
  static const String dangXuLy = 'DANG_XU_LY';
  static const String hoanThanh = 'HOAN_THANH';
  static const String huyBo = 'HUY_BO';
}

class CreatedBy {
  static const String customer = 'CUSTOMER';
  static const String admin = 'ADMIN';
  static const String customerSupport = 'CUSTOMER_SUPPORT';
}
