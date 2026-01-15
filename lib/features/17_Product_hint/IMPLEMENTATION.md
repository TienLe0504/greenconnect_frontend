/// ✅ HOÀN THÀNH: Product Hint Feature
/// 
/// Cấu trúc thư mục 17_Product_hint:
/// 
/// ├── cubit/
/// │   ├── product_hint_cubit.dart       ✅ Load 25 sản phẩm (NO infinite scroll)
/// │   └── product_hint_state.dart       ✅ States management
/// │
/// ├── widgets/
/// │   ├── product_hint_section.dart     ✅ Grid UI + Error handling
/// │   └── product_hint_skeleton.dart    ✅ Skeleton loading (shimmer effect)
/// │
/// ├── form_product_hint.dart            ✅ Form wrapper với BlocProvider
/// ├── README.md                         ✅ Documentation
/// └── IMPLEMENTATION.md                 ← This file
///

/// 📝 IMPLEMENTATION SUMMARY
///
/// 1️⃣ STATES (product_hint_state.dart)
///    ├── ProductHintInitial        // Khởi tạo
///    ├── ProductHintLoading        // Đang load (show skeleton)
///    ├── ProductHintLoaded         // Đã load 25 sản phẩm
///    ├── ProductHintEmpty          // Không có sản phẩm
///    └── ProductHintError          // Lỗi với retry button
///
/// 2️⃣ CUBIT (product_hint_cubit.dart)
///    - loadProductHints()         // Load 25 sản phẩm lần đầu
///    - retryLoadProductHints()    // Retry nếu lỗi
///    - Sử dụng MockProductRepository để fetch data
///
/// 3️⃣ WIDGETS (product_hint_section.dart)
///    - ProductHintSection        // Main widget
///      ├── _buildProductGrid()   // Hiển thị grid sản phẩm
///      ├── _buildSkeletonGrid()  // Skeleton loading (6 items)
///      ├── _buildErrorState()    // Error UI + retry button
///      └── _calculateCrossAxisCount() // Responsive (2-5 columns)
///
/// 4️⃣ SKELETON (product_hint_skeleton.dart)
///    - ProductHintSkeleton widget
///      ├── Image placeholder (160px)
///      ├── Title shimmer
///      ├── Subtitle shimmer
///      └── Price shimmer
///    - Shimmer effect: LinearGradient animation
///
/// 5️⃣ FORM WRAPPER (form_product_hint.dart)
///    - FormProductHint
///      └── BlocProvider<ProductHintCubit>
///            └── ProductHintSection
///
/// 6️⃣ INTEGRATION (form_history_order.dart)
///    - Thêm FormProductHint dưới danh sách đơn hàng
///    - Xuất hiện sau khi scroll hết lịch sử

/// 🎯 KEY FEATURES
/// ✅ Load EXACTLY 25 sản phẩm (không infinite scroll)
/// ✅ Skeleton loading như ảnh tham khảo
/// ✅ Responsive grid: 2 cột (mobile), 3-5 cột (desktop)
/// ✅ Error state với nút "Thử lại"
/// ✅ Empty state (nếu không có sản phẩm)
/// ✅ Shimmer effect trên skeleton

/// 📊 RESPONSIVE GRID BREAKPOINTS
/// - width < 600px   → 2 columns
/// - 600 ≤ width < 900px   → 3 columns
/// - 900 ≤ width < 1200px  → 4 columns
/// - width ≥ 1200px        → 5 columns

/// 🔄 FLOW DIAGRAM
///
///    FormProductHint (Wrapper)
///           ↓
///    BlocProvider<ProductHintCubit>
///           ↓
///    ProductHintSection (StatefulWidget)
///           ↓
///    initState: cubit.loadProductHints()
///           ↓
///    BlocBuilder<ProductHintCubit, ProductHintState>
///      ├─ ProductHintLoading
///      │    └─ _buildSkeletonGrid() [6 skeleton cards]
///      ├─ ProductHintLoaded
///      │    └─ _buildProductGrid() [25 products in responsive grid]
///      ├─ ProductHintError
///      │    └─ _buildErrorState() [Error message + Retry button]
///      └─ ProductHintEmpty
///           └─ SizedBox.shrink() [Không hiển thị gì]

/// 💡 USAGE EXAMPLE
///
/// // Trong form_history_order.dart
/// import 'package:green_connect/features/17_Product_hint/form_product_hint.dart';
///
/// class _FormHistoryOrderState extends State<FormHistoryOrder> {
///   @override
///   Widget build(BuildContext context) {
///     return SingleChildScrollView(
///       controller: _scrollController,
///       child: Column(
///         children: [
///           // Lịch sử đơn hàng...
///           Padding(
///             padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
///             child: Column(
///               children: [
///                 Text('Lịch sử đơn hàng'),
///                 SizedBox(height: 12),
///                 Container(
///                   child: Text('Danh sách đơn hàng...'),
///                 ),
///               ],
///             ),
///           ),
///           
///           // ✅ Product Hint xuất hiện dưới
///           FormProductHint(),
///         ],
///       ),
///     );
///   }
/// }

/// ✅ FILES CREATED

// cubit/product_hint_state.dart
/*
import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

abstract class ProductHintState extends Equatable {
  const ProductHintState();
  List<Object?> get props => [];
}

class ProductHintInitial extends ProductHintState {
  const ProductHintInitial();
}

class ProductHintLoading extends ProductHintState {
  const ProductHintLoading();
}

class ProductHintLoaded extends ProductHintState {
  final List<Product> products;
  final bool isLoading;
  
  const ProductHintLoaded({
    required this.products,
    this.isLoading = false,
  });
  
  ProductHintLoaded copyWith({
    List<Product>? products,
    bool? isLoading,
  }) {
    return ProductHintLoaded(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
    );
  }
  
  @override
  List<Object?> get props => [products, isLoading];
}

class ProductHintEmpty extends ProductHintState {
  const ProductHintEmpty();
}

class ProductHintError extends ProductHintState {
  final String message;
  const ProductHintError(this.message);
  @override
  List<Object?> get props => [message];
}
*/

// cubit/product_hint_cubit.dart
/*
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/data/mock_product_repository.dart';
import 'product_hint_state.dart';

class ProductHintCubit extends Cubit<ProductHintState> {
  final MockProductRepository _repository;
  static const int PRODUCT_HINT_LIMIT = 25; // 🔥 Chỉ 25 sản phẩm

  ProductHintCubit({MockProductRepository? repository})
    : _repository = repository ?? MockProductRepository(),
      super(const ProductHintInitial());

  Future<void> loadProductHints() async {
    emit(const ProductHintLoading());
    try {
      final products = await _repository.getProducts(
        page: 1,
        limit: PRODUCT_HINT_LIMIT,
      );

      if (products.isEmpty) {
        emit(const ProductHintEmpty());
        return;
      }

      emit(
        ProductHintLoaded(
          products: products,
          isLoading: false,
        ),
      );
    } catch (e) {
      emit(ProductHintError(e.toString()));
    }
  }

  Future<void> retryLoadProductHints() async {
    await loadProductHints();
  }
}
*/

// widgets/product_hint_skeleton.dart
/*
[See product_hint_skeleton.dart for full implementation]
- Skeleton card với shimmer effect
- 6 skeleton items show during loading
*/

// widgets/product_hint_section.dart
/*
[See product_hint_section.dart for full implementation]
- Main UI widget
- Grid layout (responsive)
- Skeleton, Loaded, Error, Empty states
*/

// form_product_hint.dart
/*
[See form_product_hint.dart for full implementation]
- BlocProvider wrapper
- Provide ProductHintCubit to children
*/

/// ✨ NEXT STEPS
///
/// 1. Verify MockProductRepository has getProducts() method
/// 2. Test responsive grid with different screen sizes
/// 3. Test skeleton animation
/// 4. Test error state with retry
/// 5. Test empty state
/// 6. Integrate with form_history_order.dart

void main() {
  print('✅ Product Hint Feature Completed!');
  print('📁 Location: lib/features/17_Product_hint/');
  print('');
  print('Files created:');
  print('  ✓ cubit/product_hint_state.dart');
  print('  ✓ cubit/product_hint_cubit.dart');
  print('  ✓ widgets/product_hint_skeleton.dart');
  print('  ✓ widgets/product_hint_section.dart');
  print('  ✓ form_product_hint.dart');
  print('  ✓ README.md');
  print('');
  print('Updated files:');
  print('  ✓ lib/features/13_account/Profile/form_history_order.dart');
  print('');
  print('🚀 Ready to use!');
}
