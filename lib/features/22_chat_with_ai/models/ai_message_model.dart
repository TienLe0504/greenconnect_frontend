/// Model cho tin nhắn chat AI
class AiChatMessage {
  final String id;
  final String content;
  final bool isUser; // true = user, false = bot
  final DateTime timestamp;
  final AiMessageStatus status;
  final List<AiProductSuggestion>? suggestedProducts;

  AiChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.status = AiMessageStatus.sent,
    this.suggestedProducts,
  });

  AiChatMessage copyWith({
    String? id,
    String? content,
    bool? isUser,
    DateTime? timestamp,
    AiMessageStatus? status,
    List<AiProductSuggestion>? suggestedProducts,
  }) {
    return AiChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      suggestedProducts: suggestedProducts ?? this.suggestedProducts,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'status': status.toString(),
      'suggestedProducts': suggestedProducts?.map((p) => p.toJson()).toList(),
    };
  }

  factory AiChatMessage.fromJson(Map<String, dynamic> json) {
    return AiChatMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      isUser: json['sender'] == 'USER',
      timestamp: DateTime.parse(json['createdAt'] as String),
      status: AiMessageStatus.sent,
      suggestedProducts: json['suggestedProducts'] != null
          ? (json['suggestedProducts'] as List)
                .map((p) => AiProductSuggestion.fromJson(p))
                .toList()
          : null,
    );
  }
}

enum AiMessageStatus {
  pending, // Đang gửi
  sent, // Đã gửi thành công
  failed, // Gửi thất bại
}

/// Product suggestion from AI bot
class AiProductSuggestion {
  final String id;
  final String? defaultVariantId; // ⭐ NEW: ID variant mặc định để thêm giỏ hàng
  final String name;
  final String mainImage;
  final String priceRange;
  final double rating;
  final int sold;
  final String? supplierName;

  AiProductSuggestion({
    required this.id,
    this.defaultVariantId,
    required this.name,
    required this.mainImage,
    required this.priceRange,
    required this.rating,
    required this.sold,
    this.supplierName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'defaultVariantId': defaultVariantId,
      'name': name,
      'mainImage': mainImage,
      'priceRange': priceRange,
      'rating': rating,
      'sold': sold,
      'supplierName': supplierName,
    };
  }

  factory AiProductSuggestion.fromJson(Map<String, dynamic> json) {
    return AiProductSuggestion(
      id: json['id'] as String,
      defaultVariantId: json['defaultVariantId'] as String?,
      name: json['name'] as String,
      mainImage: json['mainImage'] as String,
      priceRange: json['priceRange'] as String,
      rating: (json['rating'] as num).toDouble(),
      sold: json['sold'] as int,
      supplierName: json['supplierName'] as String?,
    );
  }
}

/// Chat session model
class AiChatSession {
  final String id;
  final String title;
  final DateTime updatedAt;
  final int messageCount;
  final String? lastMessage;

  AiChatSession({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messageCount,
    this.lastMessage,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'updatedAt': updatedAt.toIso8601String(),
      'messageCount': messageCount,
      'lastMessage': lastMessage,
    };
  }

  factory AiChatSession.fromJson(Map<String, dynamic> json) {
    return AiChatSession(
      id: json['id'] as String,
      title: json['title'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      messageCount: json['messageCount'] as int,
      lastMessage: json['lastMessage'] as String?,
    );
  }
}
