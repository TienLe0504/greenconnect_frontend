class SupportRequest {
  final String id;
  final String title;
  final String description;
  final String category;
  final String date;
  final int replies;
  final String status; // 'processing' or 'closed'

  SupportRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.date,
    required this.replies,
    required this.status,
  });

  factory SupportRequest.fromJson(Map<String, dynamic> json) {
    return SupportRequest(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      date: json['date'] as String,
      replies: json['replies'] as int,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'date': date,
      'replies': replies,
      'status': status,
    };
  }
}
