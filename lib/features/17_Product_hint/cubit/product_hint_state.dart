import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// Base State cho Product Hint
abstract class ProductHintState extends Equatable {
  const ProductHintState();

  @override
  List<Object?> get props => [];
}

/// State: Khởi tạo
class ProductHintInitial extends ProductHintState {
  const ProductHintInitial();
}

/// State: Đang load lần đầu
class ProductHintLoading extends ProductHintState {
  const ProductHintLoading();
}

/// State: Đã load xong (15 sản phẩm, không infinite scroll)
class ProductHintLoaded extends ProductHintState {
  final List<Product> products;
  final bool isLoading;

  const ProductHintLoaded({required this.products, this.isLoading = false});

  ProductHintLoaded copyWith({List<Product>? products, bool? isLoading}) {
    return ProductHintLoaded(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [products, isLoading];
}

/// State: Không có sản phẩm
class ProductHintEmpty extends ProductHintState {
  const ProductHintEmpty();
}

/// State: Lỗi
class ProductHintError extends ProductHintState {
  final String message;

  const ProductHintError(this.message);

  @override
  List<Object?> get props => [message];
}
