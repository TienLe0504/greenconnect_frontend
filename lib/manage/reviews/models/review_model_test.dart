// lib/manage/reviews/models/review_model_test.dart
import 'dart:math';
import 'package:uuid/uuid.dart';

// --- Enums ---
enum ReplyStatus { REPLIED, NOT_REPLIED }

// --- Models ---
class ProductInfo {
  final String id;
  final String name;
  final String? imageUrl;
  final String? variant; // e.g., "Màu: Đỏ, Size: L"

  ProductInfo({
    required this.id,
    required this.name,
    this.imageUrl,
    this.variant,
  });
}

class CustomerInfo {
  final String id;
  final String name;
  final String? avatarUrl;

  CustomerInfo({required this.id, required this.name, this.avatarUrl});
}

class ProductReview {
  final String id;
  final String orderId;
  final ProductInfo product;
  final CustomerInfo customer;
  final int rating; // 1 to 5
  final String? comment;
  final List<String>? images;
  final DateTime createdAt;
  String? shopReply;
  DateTime? repliedAt;

  ProductReview({
    required this.id,
    required this.orderId,
    required this.product,
    required this.customer,
    required this.rating,
    this.comment,
    this.images,
    required this.createdAt,
    this.shopReply,
    this.repliedAt,
  });

  ReplyStatus get replyStatus =>
      shopReply == null ? ReplyStatus.NOT_REPLIED : ReplyStatus.REPLIED;
}

// --- Dữ Liệu Giả ---
final Random _random = Random();
const Uuid _uuid = Uuid();

final List<ProductInfo> _sampleProducts = [
  ProductInfo(
    id: 'P001',
    name: 'Áo Thun Nam Basic Cotton Dáng Regular Fit',
    imageUrl: 'https://picsum.photos/id/1025/100/100',
    variant: 'Màu: Trắng, Size: L',
  ),
  ProductInfo(
    id: 'P002',
    name: 'Quần Jean Nữ Skinny Fit Vải Co Giãn',
    imageUrl: 'https://picsum.photos/id/201/100/100',
    variant: 'Màu: Xanh Đậm',
  ),
  ProductInfo(
    id: 'P003',
    name: 'Giày Thể Thao Sneaker Trắng Đế Cao Su',
    imageUrl: 'https://picsum.photos/id/211/100/100',
  ),
  ProductInfo(
    id: 'P004',
    name: 'Balo Laptop 15.6 inch Chống Nước',
    imageUrl: 'https://picsum.photos/id/305/100/100',
    variant: 'Màu: Đen',
  ),
];

final List<CustomerInfo> _sampleCustomers = [
  CustomerInfo(
    id: 'C001',
    name: 'Nguyễn Văn An',
    avatarUrl: 'https://i.pravatar.cc/150?u=C001',
  ),
  CustomerInfo(
    id: 'C002',
    name: 'Trần Thị Bình',
    avatarUrl: 'https://i.pravatar.cc/150?u=C002',
  ),
  CustomerInfo(
    id: 'C003',
    name: 'Lê Hoàng Dũng',
    avatarUrl: 'https://i.pravatar.cc/150?u=C003',
  ),
];

final List<String?> _sampleComments = [
  'Hàng đẹp lắm shop ơi, vải mát, mặc rất thích. Sẽ ủng hộ shop tiếp!',
  'Giao hàng hơi chậm một chút nhưng sản phẩm chất lượng, đóng gói cẩn thận.',
  'Chất lượng tạm được so với giá tiền.',
  'Sản phẩm không giống hình, hơi thất vọng.',
  'Shop tư vấn nhiệt tình, giao hàng nhanh như một cơn gió. Cho shop 1000 sao!',
  null, // Một số đánh giá không có bình luận
];

List<ProductReview> generateTestReviews(int count) {
  return List.generate(count, (index) {
    final hasReply = _random.nextBool();
    return ProductReview(
      id: _uuid.v4(),
      orderId: 'DH${100000 + _random.nextInt(900000)}',
      product: _sampleProducts[_random.nextInt(_sampleProducts.length)],
      customer: _sampleCustomers[_random.nextInt(_sampleCustomers.length)],
      rating: 1 + _random.nextInt(5), // Rating từ 1 đến 5
      comment: _sampleComments[_random.nextInt(_sampleComments.length)],
      images: _random.nextBool() && _random.nextBool()
          ? List.generate(
              1 + _random.nextInt(3),
              (i) => 'https://picsum.photos/200?random=${_uuid.v4()}',
            )
          : null,
      createdAt: DateTime.now().subtract(Duration(days: _random.nextInt(30))),
      shopReply: hasReply ? 'Cảm ơn bạn đã tin tưởng và ủng hộ shop ạ!' : null,
      repliedAt: hasReply
          ? DateTime.now().subtract(Duration(days: _random.nextInt(5)))
          : null,
    );
  });
}

final List<ProductReview> testReviews = generateTestReviews(50);
