/// Request Media Model - Media đính kèm trong yêu cầu
class RequestMediaModel {
  final String? id;
  final String? orderRequestId;
  final String mediaUrl;
  final String mediaType;

  RequestMediaModel({
    this.id,
    this.orderRequestId,
    required this.mediaUrl,
    required this.mediaType,
  });

  factory RequestMediaModel.fromJson(Map<String, dynamic> json) {
    return RequestMediaModel(
      id: json['id'] as String?,
      orderRequestId: json['orderRequestId'] as String?,
      mediaUrl: json['mediaUrl'] as String,
      mediaType: json['mediaType'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderRequestId': orderRequestId,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
    };
  }
}

/// Media Type Enum
class MediaType {
  static const String image = 'IMAGE';
  static const String video = 'VIDEO';
}
