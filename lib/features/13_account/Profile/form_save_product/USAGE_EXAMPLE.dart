// lib/features/13_account/Profile/form_save_product/USAGE_EXAMPLE.dart
// Ví dụ về cách FormSave hoạt động

/* ═══════════════════════════════════════════════════════════════════════
   CÁCH HOẠT ĐỘNG CỦA HỆ THỐNG WISHLIST
═══════════════════════════════════════════════════════════════════════ */

// 1️⃣ SETUP TRONG profile_combination.dart
/*
late final List<Widget> _allForms = [
  // ...
  
  // 1: Món hàng đã lưu (Wrap trong BlocProvider)
  BlocProvider(
    create: (context) => SavedProductsCubit(),  ✅ Tạo Cubit
    child: const FormSave(),                     ✅ Truyền vào FormSave
  ),
  
  // ...
];
*/

// 2️⃣ FLOW TỰ ĐỘNG TRONG FormSave
/*
FormSave (StatefulWidget)
  ↓
initState()
  ├─ context.read<SavedProductsCubit>().loadSavedProducts()  ✅ Load lần đầu
  ├─ _scrollController.addListener(_onScroll)                ✅ Setup infinite scroll
  └─ didChangeDependencies()
      └─ cubit.setPageSizeFromScreenWidth(screenWidth)       ✅ Set page size

Người dùng scroll tới cuối
  ↓
_onScroll() callback
  ├─ Check: pixels >= maxScrollExtent - 200
  └─ cubit.loadMoreSavedProducts()                           ✅ Load thêm

BlocBuilder<SavedProductsCubit, SavedProductsState>
  ├─ if (state is SavedProductsLoading)
  │   └─ Hiển thị loading spinner
  ├─ if (state is SavedProductsLoaded)
  │   └─ VerticalSavedProducts(products: state.products, ...)
  ├─ if (state is SavedProductsEmpty)
  │   └─ Hiển thị empty state
  └─ if (state is SavedProductsError)
      └─ Hiển thị error + nút retry
*/

// 3️⃣ RESPONSIVE LAYOUT TÍNH TOÁN
/*
calculatePageSize(screenWidth):
  if (screenWidth >= 1535)  return 5
  if (screenWidth >= 1310)  return 4
  if (screenWidth >= 571)   return 3
  else                       return 2

setPageSizeFromScreenWidth(screenWidth):
  crossAxisCount = calculatePageSize(screenWidth)
  _initialPageSize = crossAxisCount × 2  // Lần đầu: 2 rows
  _pageSize = crossAxisCount             // Load more: 1 row
*/

// 4️⃣ VÍ DỤ DESKTOP (screenWidth = 1400)
/*
calculatePageSize(1400) = 4

VerticalSavedProducts build():
  crossAxisCount = 4
  spacing = 16.0
  cardSize = ProductCardFindSize.large
  
  GridView:
    Row 1: [Card] [Card] [Card] [Card]
    Row 2: [Card] [Card] [Card] [Card]  ← Initial load: 2 rows × 4 cols = 8 items
    Row 3: [Card] [Card] [Card] [Card]
    Row 4: [Card] [Card] [Card] [Card]  ← Sau load more: 1 row × 4 cols = +4 items
*/

// 5️⃣ VÍ DỤ MOBILE (screenWidth = 375)
/*
calculatePageSize(375) = 2

VerticalSavedProducts build():
  crossAxisCount = 2
  spacing = 8.0
  cardSize = ProductCardFindSize.small
  
  GridView:
    Row 1: [Card] [Card]
    Row 2: [Card] [Card]  ← Initial load: 2 rows × 2 cols = 4 items
    Row 3: [Card] [Card]
    Row 4: [Card] [Card]  ← Sau load more: 1 row × 2 cols = +2 items
*/

// 6️⃣ CALLBACK HANDLERS
/*
onProductTap: (product) {
  debugPrint('Tap on product: ${product.id}');
  // TODO: Navigator.push(context, MaterialPageRoute(
  //   builder: (context) => ProductDetailScreen(product: product),
  // ));
}

onRemoveTap: (product) {
  _savedProductsCubit.removeSavedProduct(product.id);
  // Cubit sẽ:
  // 1. Xóa product khỏi danh sách
  // 2. Emit state mới
  // 3. UI tự động update
  // 4. Nếu danh sách rỗng → emit SavedProductsEmpty
}
*/

// 7️⃣ STATE TRANSITIONS
/*
SavedProductsInitial
  ↓ (loadSavedProducts)
SavedProductsLoading
  ├─ Success → SavedProductsLoaded([products...])
  ├─ Empty   → SavedProductsEmpty()
  └─ Error   → SavedProductsError("message")

SavedProductsLoaded
  ├─ User scroll → loadMoreSavedProducts()
  │   ├─ copyWith(isLoadingMore: true)
  │   ├─ API call
  │   └─ copyWith(products: [..., ...moreProducts], isLoadingMore: false)
  │
  ├─ User tap remove → removeSavedProduct(id)
  │   ├─ Remove từ list
  │   ├─ List kosong? → SavedProductsEmpty()
  │   └─ List có items? → SavedProductsLoaded([...updated])
  │
  ├─ User tap refresh → refreshSavedProducts()
  │   └─ Lặp lại flow trên
  │
  └─ Error occur → SavedProductsError("message")

SavedProductsEmpty
  ├─ User tap "Bắt đầu Mua sắm" → Navigate back
  └─ User pull refresh → loadSavedProducts()

SavedProductsError
  └─ User tap "Thử lại" → loadSavedProducts()
*/

// 8️⃣ WIDGET TREE
/*
ProfileCombination
  └─ BlocBuilder<ProfileCubit, ProfileState>
      └─ IndexedStack
          ├─ [0] FormOrderScreen
          ├─ [1] BlocProvider<SavedProductsCubit>    ← Dùng FormSave
          │       └─ FormSave (StatefulWidget)
          │           └─ Column
          │               ├─ Text("Món hàng đã lưu")
          │               └─ Expanded
          │                   └─ BlocBuilder<SavedProductsCubit>
          │                       ├─ if (Loading)   → CircularProgressIndicator
          │                       ├─ if (Loaded)    → SingleChildScrollView
          │                       │                     └─ VerticalSavedProducts
          │                       │                         └─ GridView
          │                       │                             └─ [ProductCardFind × N]
          │                       ├─ if (Empty)     → Empty state UI
          │                       └─ if (Error)     → Error UI + retry button
          │
          ├─ [2] FormBuyAgain
          └─ [3-7] Other forms...
*/

// 9️⃣ INFINITE SCROLL TRIGGER
/*
ScrollController listener:
  position.pixels >= position.maxScrollExtent - 200
  ├─ Check: currentState is SavedProductsLoaded
  ├─ Check: !isLoadingMore (không đang load)
  ├─ Check: hasMoreData (còn dữ liệu)
  └─ Call: cubit.loadMoreSavedProducts()
      ├─ Page++
      ├─ Fetch from repository
      ├─ Concat products
      └─ Update state
*/

// 🔟 PRODUCT CARD LAYOUT
/*
ProductCardFind (with Remove Button)
  └─ Stack
      ├─ ProductCard
      │   ├─ Image
      │   ├─ Rating
      │   ├─ Price
      │   ├─ Name
      │   └─ Wishlist button (đỏ)
      │
      └─ Positioned (top-right)
          └─ Close button (X)
              └─ onTap → removeSavedProduct(product.id)
*/
