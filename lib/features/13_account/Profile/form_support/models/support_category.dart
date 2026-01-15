class SupportCategory {
  final String id;
  final String name;
  final String description;

  SupportCategory({
    required this.id,
    required this.name,
    required this.description,
  });
}

final List<SupportCategory> supportCategories = [
  SupportCategory(
    id: '1',
    name: 'Hỗ trợ Đơn hàng & Giao hàng',
    description: 'Vấn đề về đơn hàng, giao hàng',
  ),
  SupportCategory(
    id: '2',
    name: 'Chất lượng Sản phẩm & Hoàn tiền',
    description: 'Vấn đề chất lượng sản phẩm',
  ),
  SupportCategory(
    id: '3',
    name: 'Tư vấn & Thông tin Sản phẩm',
    description: 'Cần tư vấn sản phẩm',
  ),
  SupportCategory(
    id: '4',
    name: 'Lỗi Ứng dụng / Website',
    description: 'Lỗi ứng dụng',
  ),
  SupportCategory(
    id: '5',
    name: 'Góp ý & Vấn đề khác',
    description: 'Góp ý khác',
  ),
];
