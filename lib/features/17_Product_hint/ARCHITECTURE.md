## 📐 Product Hint Architecture Diagram

### 🏗️ Overall Architecture

```
form_history_order.dart (FormHistoryOrder)
│
├─ ScrollController (_scrollController)
│
└─ Column
    ├─ Padding
    │  └─ Column
    │     ├─ Text("Lịch sử đơn hàng")
    │     └─ Container("Danh sách đơn hàng...")
    │
    └─ FormProductHint  ✅ NEW
         │
         └─ BlocProvider<ProductHintCubit>
              │
              └─ _FormProductHintView
                   │
                   └─ SingleChildScrollView
                        │
                        └─ Padding
                             │
                             └─ Column
                                  │
                                  └─ ProductHintSection
                                       │
                                       ├─ BlocBuilder<ProductHintCubit>
                                       │
                                       ├─ State: Loading
                                       │  └─ _buildSkeletonGrid() [6 skeleton cards]
                                       │
                                       ├─ State: Loaded
                                       │  └─ _buildProductGrid()
                                       │     └─ GridView.builder [25 products]
                                       │        └─ ProductCard (2-5 cột)
                                       │
                                       ├─ State: Error
                                       │  └─ _buildErrorState()
                                       │     └─ [Error message + Retry button]
                                       │
                                       └─ State: Empty
                                          └─ SizedBox.shrink()
```

### 🔄 Data Flow

```
┌─────────────────────────────────────────────────────┐
│          FormProductHint (Wrapper)                  │
│  - BlocProvider<ProductHintCubit>                   │
│  - Provide cubit to ProductHintSection              │
└───────────────────┬─────────────────────────────────┘
                    │
                    ↓
┌─────────────────────────────────────────────────────┐
│       ProductHintSection (UI Widget)                │
│  - StatefulWidget                                   │
│  - initState: cubit.loadProductHints()              │
└───────────────────┬─────────────────────────────────┘
                    │
                    ↓
        ┌───────────────────────┐
        │  ProductHintCubit     │
        │  - PRODUCT_HINT_LIMIT │
        │  - = 25               │
        └───────────┬───────────┘
                    │
                    ↓ loadProductHints()
        ┌───────────────────────────────┐
        │ MockProductRepository         │
        │ getProducts(page:1, limit:25) │
        └───────────────┬───────────────┘
                        │
                        ↓
        ┌───────────────────────────┐
        │ List<Product> products    │
        │ (25 items)                │
        └───────────────┬───────────┘
                        │
                        ↓
        ┌───────────────────────────────────────────┐
        │        ProductHintState                   │
        │  ProductHintLoaded(                       │
        │    products: [25 items],                  │
        │    isLoading: false                       │
        │  )                                        │
        └───────────────┬───────────────────────────┘
                        │
                        ↓
        ┌───────────────────────────────────────────┐
        │      BlocBuilder Rebuild                  │
        │  - _buildProductGrid(products)            │
        │  - GridView.builder(itemCount: 25)        │
        │  - responsive layout (2-5 cột)            │
        │  - ProductCard x25                        │
        └───────────────────────────────────────────┘
```

### 📱 Responsive Grid Layout

```
Mobile (< 600px)
┌────────────────────────┐
│  Product1  │  Product2 │
├────────────┼───────────┤
│  Product3  │  Product4 │
├────────────┼───────────┤
│  Product5  │  Product6 │
└────────────────────────┘
2 columns

Tablet (600-900px)
┌─────────────────────────────────────┐
│ Product1 │ Product2 │ Product3      │
├──────────┼──────────┼───────────────┤
│ Product4 │ Product5 │ Product6      │
├──────────┼──────────┼───────────────┤
└─────────────────────────────────────┘
3 columns

Desktop (900-1200px)
┌────────────────────────────────────────────────┐
│ P1 │ P2 │ P3 │ P4                              │
├────┼────┼────┼────────────────────────────────┤
│ P5 │ P6 │ P7 │ P8                              │
├────┼────┼────┼────────────────────────────────┤
└────────────────────────────────────────────────┘
4 columns

Wide (≥ 1200px)
┌──────────────────────────────────────────────────────┐
│ P1 │ P2 │ P3 │ P4 │ P5                               │
├────┼────┼────┼────┼──────────────────────────────────┤
│ P6 │ P7 │ P8 │ P9 │ P10                              │
├────┼────┼────┼────┼──────────────────────────────────┤
└──────────────────────────────────────────────────────┘
5 columns
```

### 💾 State Transitions

```
          ┌─────────────────┐
          │   Initial       │
          │ (Khởi tạo)      │
          └────────┬────────┘
                   │
            init state
                   │
                   ↓
          ┌─────────────────┐
          │   Loading       │
          │ (Hiển thị 6     │
          │  skeleton)      │
          └────────┬────────┘
                   │
          load finish
                   │
        ┌──────────┴──────────┐
        │                     │
        ↓                     ↓
   ┌────────────┐      ┌─────────────┐
   │  Loaded    │      │   Error     │
   │(Hiển thị   │      │ (Lỗi+Retry) │
   │ 25 sản     │      │             │
   │ phẩm)      │      └─────┬───────┘
   └────────────┘            │
        ↑                    ↓
        │              Retry button
        │                   │
        └───────────────────┘
                   
   Hoặc:
   
   ┌─────────────┐
   │   Loaded    │
   │  (Empty)    │
   │ (Không show)│
   └─────────────┘
```

### 🎨 Skeleton Card Structure

```
┌─────────────────────────────────────┐
│ ProductHintSkeleton Widget          │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ Image Placeholder           │   │  160px
│  │ (shimmer: grey200→100→200)  │   │
│  │ ┌─────────────────────────┐ │   │
│  │ │ ░░░░░░░░░░░░░░░░░░░░░░ │ │   │
│  │ │ ░ shimmer effect ░░░░░░ │ │   │
│  │ │ ░░░░░░░░░░░░░░░░░░░░░░ │ │   │
│  │ └─────────────────────────┘ │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ Title Shimmer (80%)         │   │ 12px
│  │ ░░░░░░░░░░░░░░░░░░░░░░     │   │
│  └─────────────────────────────┘   │
│         (6px gap)                   │
│  ┌────────────────┐                 │
│  │ Subtitle       │                 │ 10px
│  │ ░░░░░░░░░░░░░░░│                 │
│  └────────────────┘                 │
│         (8px gap)                   │
│  ┌──────────┐                       │
│  │ Price    │                       │ 14px
│  │ ░░░░░░░░░│                       │
│  └──────────┘                       │
│                                     │
└─────────────────────────────────────┘

Shimmer Animation:
┌─────────────────────────────────┐
│ LinearGradient(                 │
│   begin: topLeft                │
│   end: bottomRight              │
│   colors: [                     │
│     grey.shade200  (dark)       │
│     grey.shade100  (light)      │
│     grey.shade200  (dark)       │
│   ]                             │
│ )                               │
└─────────────────────────────────┘
```

### 📊 File Relationships

```
form_history_order.dart
    ↓ (imports)
    └─ FormProductHint (form_product_hint.dart)
        ↓ (wraps)
        └─ BlocProvider<ProductHintCubit>
            ↓ (creates)
            └─ ProductHintCubit (cubit/product_hint_cubit.dart)
                ├─ (emits states to)
                └─ ProductHintState (cubit/product_hint_state.dart)
                    ├─ ProductHintInitial
                    ├─ ProductHintLoading
                    ├─ ProductHintLoaded
                    ├─ ProductHintEmpty
                    └─ ProductHintError
        
        └─ _FormProductHintView
            └─ ProductHintSection (widgets/product_hint_section.dart)
                ├─ BlocBuilder<ProductHintCubit, ProductHintState>
                │   └─ (listens to state changes)
                │
                ├─ _buildSkeletonGrid()
                │   └─ ProductHintSkeleton (widgets/product_hint_skeleton.dart)
                │       └─ (6 times)
                │
                ├─ _buildProductGrid()
                │   └─ GridView.builder
                │       └─ ProductCard (features/2_products/widgets/)
                │           └─ (25 items)
                │
                ├─ _buildErrorState()
                │   └─ ElevatedButton (retry)
                │       └─ cubit.retryLoadProductHints()
                │
                └─ _calculateCrossAxisCount()
                    └─ (responsive layout)
```

### 🔐 Dependency Injection

```
FormProductHint
    │
    └─ BlocProvider<ProductHintCubit>(
         create: (context) => ProductHintCubit(),
         child: _FormProductHintView()
       )
          │
          └─ ProductHintSection
              │
              └─ context.read<ProductHintCubit>()
                  └─ _cubit.loadProductHints()
          
          └─ BlocBuilder<ProductHintCubit>(
              builder: (context, state) { ... }
             )
```

### ✅ Complete Component Hierarchy

```
FormHistoryOrder (StatefulWidget)
│
├─ initState()
│  └─ _scrollController.addListener(_onScroll)
│
└─ build()
   └─ SingleChildScrollView
      └─ Column
         ├─ Padding
         │  └─ "Lịch sử đơn hàng"
         │
         └─ FormProductHint ⭐ NEW
            │
            └─ BlocProvider<ProductHintCubit>
               │
               create: ProductHintCubit()
               │
               └─ _FormProductHintView
                  │
                  └─ SingleChildScrollView
                     │
                     └─ Padding (0, 0, 0, 16)
                        │
                        └─ Column
                           │
                           └─ ProductHintSection ⭐ NEW
                              │
                              initState()
                              │
                              └─ cubit.loadProductHints()
                              
                              build()
                              │
                              └─ BlocBuilder<ProductHintCubit>
                                 │
                                 ├─ State: Loading
                                 │  └─ _buildSkeletonGrid()
                                 │     └─ GridView(6 items)
                                 │        └─ ProductHintSkeleton ⭐ NEW
                                 │
                                 ├─ State: Loaded
                                 │  └─ _buildProductGrid()
                                 │     └─ Column
                                 │        ├─ Text("Sản phẩm gợi ý")
                                 │        └─ GridView(25 items)
                                 │           └─ ProductCard
                                 │
                                 ├─ State: Error
                                 │  └─ _buildErrorState()
                                 │     └─ Button("Thử lại")
                                 │
                                 └─ State: Empty
                                    └─ SizedBox.shrink()
```

🎉 **Architecture Complete!**
