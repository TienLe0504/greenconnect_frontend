// 📋 System Configuration Models - Request & Response

/// Response model cho chatbot prompt configuration
class SystemConfigResponse {
  final String id;
  final String configKey;
  final String configValue;

  SystemConfigResponse({
    required this.id,
    required this.configKey,
    required this.configValue,
  });

  factory SystemConfigResponse.fromJson(Map<String, dynamic> json) {
    return SystemConfigResponse(
      id: json['id'] as String,
      configKey: json['configKey'] as String,
      configValue: json['configValue'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'configKey': configKey, 'configValue': configValue};
  }
}

/// Request model cho update chatbot prompt
class SystemConfigUpdateRequest {
  final String configValue;

  SystemConfigUpdateRequest({required this.configValue});

  Map<String, dynamic> toJson() {
    return {'configValue': configValue};
  }
}
