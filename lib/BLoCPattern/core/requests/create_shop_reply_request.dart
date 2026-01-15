/// 💬 Create Shop Reply Request
///
/// Model gửi lên khi shop phản hồi đánh giá
class CreateShopReplyRequest {
  final String content;

  CreateShopReplyRequest({required this.content});

  Map<String, dynamic> toJson() {
    return {'content': content};
  }
}
