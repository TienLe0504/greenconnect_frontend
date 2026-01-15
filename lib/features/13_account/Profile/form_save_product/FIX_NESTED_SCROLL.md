# 🔧 FIX: Layout Rendering Error - Nested Scroll Issue

## ⚠️ Lỗi gặp phải
```
Cannot hit test a render box that has never been laid out.
Assertion failed: box.dart:2251:12
Assertion failed: object.dart:2696:12
```

## 🔍 Nguyên nhân

FormSave được wrap trong hai lớp SingleChildScrollView:
1. **Lớp ngoài** (profile_combination.dart): `SingleChildScrollView` bọc tất cả forms
2. **Lớp trong** (form_save.dart): FormSave tự có `SingleChildScrollView` để handle infinite scroll

Điều này tạo ra nested scroll controllers → layout bị lỗi.

## ✅ Cách fix

### 1️⃣ Bước 1: Update profile_combination.dart

Thêm FormSave vào danh sách `_isFormOrderScreen()` để **không wrap nó trong SingleChildScrollView**:

```dart
bool _isFormOrderScreen(int index) {
  return index == 0 || index == 1 || index == 2 || index == 7; 
  // ✅ Thêm index == 1 (FormSave)
}
```

### 2️⃣ Bước 2: Update form_save.dart

**Trước khi:**
```dart
@override
Widget build(BuildContext context) {
  return BlocBuilder<SavedProductsCubit, SavedProductsState>(
    builder: (context, state) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ...
            Expanded(child: _buildContent(state)),  ❌ Expanded + SingleChildScrollView lỗi
          ],
        ),
      );
    },
  );
}
```

**Sau khi:**
```dart
@override
Widget build(BuildContext context) {
  return BlocBuilder<SavedProductsCubit, SavedProductsState>(
    builder: (context, state) {
      return SingleChildScrollView(              // ✅ Dùng scroll controller
        controller: _scrollController,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ...
              _buildContent(state),               // ✅ Không wrap Expanded
            ],
          ),
        ),
      );
    },
  );
}
```

### 3️⃣ Bước 3: Fix nested SingleChildScrollView

**Trước khi (SavedProductsLoaded):**
```dart
if (state is SavedProductsLoaded) {
  return SingleChildScrollView(                   // ❌ Nested scroll
    controller: _scrollController,
    child: Column(
      children: [
        VerticalSavedProducts(...),
      ],
    ),
  );
}
```

**Sau khi:**
```dart
if (state is SavedProductsLoaded) {
  return Column(                                  // ✅ Không wrap SingleChildScrollView
    children: [
      VerticalSavedProducts(...),
    ],
  );
}
```

### 4️⃣ Bước 4: Fix Center widgets

**Trước khi (loading/error states):**
```dart
if (state is SavedProductsLoading) {
  return const Center(                            // ❌ Center không có Expanded
    child: CircularProgressIndicator(),
  );
}
```

**Sau khi:**
```dart
if (state is SavedProductsLoading) {
  return Column(                                  // ✅ Column với mainAxisAlignment
    mainAxisAlignment: MainAxisAlignment.center,
    children: const [
      SizedBox(height: 60),
      CircularProgressIndicator(),
      SizedBox(height: 60),
    ],
  );
}
```

### 5️⃣ Bước 5: Fix empty state

**Trước khi:**
```dart
Widget _buildEmptyState() {
  return Center(                                  // ❌ Center với MainAxisAlignment.center
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [...],
    ),
  );
}
```

**Sau khi:**
```dart
Widget _buildEmptyState() {
  return Column(                                  // ✅ Direct Column
    mainAxisAlignment: MainAxisAlignment.center,
    children: [...],
  );
}
```

## 🎯 Kết quả

✅ FormSave quản lý scroll chính xác  
✅ Infinite scroll hoạt động đúng  
✅ Layout không bị lỗi  
✅ Responsive design vẫn hoạt động  

## 📊 Widget Tree sau fix

```
ProfileCombination
  └─ IndexedStack (index: 1)
      └─ FormSave
          └─ SingleChildScrollView (controller: _scrollController)
              └─ Padding
                  └─ Column
                      ├─ Text("Món hàng đã lưu")
                      └─ [Content] (không wrap scroll lần nữa)
                          └─ BlocBuilder
                              ├─ if Loading: Column (mainAxis.center)
                              ├─ if Loaded: VerticalSavedProducts (GridView)
                              ├─ if Empty: Column (mainAxis.center)
                              └─ if Error: Column (mainAxis.center)
```

## ✨ Scroll Flow

```
User scroll
  ↓
_scrollController triggers listener
  ↓
Check: _scrollController.position.pixels >= 200px before maxExtent
  ↓
Call: _savedProductsCubit.loadMoreSavedProducts()
  ↓
Emit: SavedProductsLoaded(isLoadingMore: true)
  ↓
VerticalSavedProducts shows loading skeletons
  ↓
API call completes
  ↓
Emit: SavedProductsLoaded(products: [..., ...more], isLoadingMore: false)
  ↓
UI updates ✅
```

## 📝 File thay đổi

```
✅ form_save.dart
   - Wrap Column trong SingleChildScrollView
   - Remove Expanded
   - Remove nested SingleChildScrollView
   - Fix Center → Column

✅ profile_combination.dart
   - Add index == 1 to _isFormOrderScreen()
```
