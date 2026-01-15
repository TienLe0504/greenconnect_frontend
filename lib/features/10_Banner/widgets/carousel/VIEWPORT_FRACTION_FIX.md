# 🔧 ViewportFraction Fix - Hiển Thị Đúng Số Banner

## ❌ Vấn Đề Trước Đó

**Triệu chứng:**
- Desktop, Tablet, Mobile đều chỉ hiển thị 1 banner dù đã set `viewportFraction`
- Code có set `viewportFraction = 1/3` cho desktop nhưng không có tác dụng

**Nguyên nhân:**
```dart
// initState() tạo PageController với _viewportFraction = 1.0 (default)
_pageController = PageController(
  viewportFraction: 1.0, // ❌ Giá trị mặc định
);

// didChangeDependencies() update config NHƯNG không recreate controller
_updateResponsiveConfig(); // Tính _viewportFraction đúng
// ❌ Không recreate controller vì điều kiện `hasClients` chưa đúng
```

---

## ✅ Giải Pháp

### 1. Đổi PageController thành Nullable
```dart
// Trước
late PageController _pageController;

// Sau
PageController? _pageController; // ✅ Nullable để check
```

### 2. Tạo Controller TRONG didChangeDependencies
```dart
@override
void initState() {
  super.initState();
  _carouselProvider = BannerCarouselProvider(...);
  // ⚠️ KHÔNG tạo PageController ở đây
  _carouselProvider.addListener(_onProviderChanged);
}

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  
  final oldViewportFraction = _viewportFraction;
  _updateResponsiveConfig(); // ✅ Tính viewportFraction TRƯỚC
  
  if (_pageController == null) {
    // ✅ Lần đầu: tạo mới với viewportFraction đúng
    _pageController = PageController(
      initialPage: _initialPage + _carouselProvider.currentIndex,
      viewportFraction: _viewportFraction, // ✅ Giá trị đã được tính
    );
  } else if (oldViewportFraction != _viewportFraction) {
    // ✅ Resize: recreate controller
    _pageController!.dispose();
    _pageController = PageController(
      initialPage: _initialPage + currentIndex,
      viewportFraction: _viewportFraction,
    );
  }
}
```

### 3. Thêm Null Checks
```dart
@override
void dispose() {
  _pageController?.dispose(); // ✅ Null-safe
  super.dispose();
}

void _onProviderChanged() {
  if (_pageController == null || !_pageController!.hasClients) return;
  // ... safe to use
}

@override
Widget build(BuildContext context) {
  if (_pageController == null) {
    return CircularProgressIndicator(); // ✅ Loading state
  }
  
  return PageView.builder(
    controller: _pageController!, // ✅ Non-null assert
    // ...
  );
}
```

---

## 📊 Kết Quả

### Desktop (>= 1024px)
```dart
_viewportFraction = 1 / 3;  // 0.333...
```
**Hiển thị:** 3 banners cùng lúc ✅

**Visual:**
```
[Banner 1] [Banner 2] [Banner 3]
   33%        33%        33%
```

### Tablet (768-1023px)
```dart
_viewportFraction = 0.5;  // 50%
```
**Hiển thị:** 2 banners cùng lúc ✅

**Visual:**
```
[Banner 1] [Banner 2]
    50%        50%
```

### Mobile (< 768px)
```dart
_viewportFraction = 1.0;  // 100%
```
**Hiển thị:** 1 banner ✅

**Visual:**
```
[    Banner 1    ]
      100%
```

---

## 🧪 Test Cases

### Test 1: Desktop Mode
```
1. Mở browser >= 1024px
2. Observe carousel
Expected: 3 banners visible ✅
```

### Test 2: Tablet Mode
```
1. Resize browser 768-1023px
2. Observe carousel
Expected: 2 banners visible ✅
```

### Test 3: Mobile Mode
```
1. Resize browser < 768px
2. Observe carousel
Expected: 1 banner visible ✅
```

### Test 4: Responsive Resize
```
1. Start at Desktop (3 banners)
2. Resize to Tablet (2 banners)
3. Resize to Mobile (1 banner)
Expected: Smooth transition, position maintained ✅
```

---

## 🔍 Debug Tips

### Kiểm tra viewportFraction
```dart
void _updateResponsiveConfig() {
  // ... calculate
  print('Screen width: $screenWidth');
  print('ViewportFraction: $_viewportFraction');
  print('Expected banners: ${1 / _viewportFraction}');
}
```

### Verify Controller Creation
```dart
@override
void didChangeDependencies() {
  // ...
  if (_pageController == null) {
    print('Creating PageController with fraction: $_viewportFraction');
  }
}
```

### Check Build
```dart
@override
Widget build(BuildContext context) {
  if (_pageController == null) {
    print('⚠️ PageController not ready yet');
  }
  // ...
}
```

---

## 📝 Technical Explanation

### Why didChangeDependencies?

**initState():**
- ❌ Không có access vào `MediaQuery`
- ❌ Không thể tính responsive config
- ❌ Chỉ có thể dùng giá trị default

**didChangeDependencies():**
- ✅ Có access vào `MediaQuery`
- ✅ Được gọi SAU initState
- ✅ Được gọi khi resize window
- ✅ Perfect cho responsive logic

### PageController ViewportFraction

```dart
// viewportFraction = tỷ lệ viewport cho MỖI item

viewportFraction = 1.0   → 1 item chiếm 100% → 1 visible
viewportFraction = 0.5   → 1 item chiếm 50%  → 2 visible
viewportFraction = 0.333 → 1 item chiếm 33%  → 3 visible
```

**Công thức:**
```
Số items visible ≈ 1 / viewportFraction
```

### Why Recreate Controller?

**PageController** lưu `viewportFraction` khi khởi tạo:
```dart
final controller = PageController(viewportFraction: 1.0);
// ❌ Không thể thay đổi sau khi tạo!

controller.viewportFraction = 0.5; // ❌ Không có setter!
```

**Giải pháp:**
```dart
// ✅ Phải dispose và tạo mới
oldController.dispose();
newController = PageController(viewportFraction: 0.5);
```

---

## ⚠️ Common Mistakes

### ❌ SAI: Tạo controller trong initState
```dart
@override
void initState() {
  _pageController = PageController(
    viewportFraction: _viewportFraction, // ❌ = 1.0 (default)
  );
}
```

### ✅ ĐÚNG: Tạo controller trong didChangeDependencies
```dart
@override
void didChangeDependencies() {
  _updateResponsiveConfig(); // ✅ Tính TRƯỚC
  if (_pageController == null) {
    _pageController = PageController(
      viewportFraction: _viewportFraction, // ✅ Giá trị đúng
    );
  }
}
```

### ❌ SAI: Quên dispose old controller
```dart
// ❌ Memory leak!
_pageController = PageController(...);
```

### ✅ ĐÚNG: Dispose trước khi tạo mới
```dart
_pageController!.dispose(); // ✅ Clean up
_pageController = PageController(...);
```

---

## 📊 Performance Impact

**Trước fix:**
- ❌ Chỉ 1 banner rendered dù set viewportFraction
- ❌ UX không responsive
- ❌ Không tận dụng không gian desktop

**Sau fix:**
- ✅ Desktop: 3 banners → Tận dụng tốt không gian
- ✅ Tablet: 2 banners → Cân bằng
- ✅ Mobile: 1 banner → Tập trung
- ✅ Smooth resize transition

---

## 🎓 Key Takeaways

1. **MediaQuery chỉ available sau initState**
   - Phải dùng didChangeDependencies

2. **PageController.viewportFraction immutable**
   - Phải recreate controller để thay đổi

3. **Nullable giúp kiểm soát lifecycle**
   - Dễ track khi nào controller ready

4. **Always dispose old controllers**
   - Tránh memory leak

5. **Test trên nhiều screen sizes**
   - Desktop, Tablet, Mobile
   - Resize transitions

---

## 🔗 Related Files

- `banner_carousel_widget.dart` - Widget chính
- `banner_carousel_provider.dart` - State management
- `COMPLETION_SUMMARY.md` - Overall documentation

---

**Fixed By:** GitHub Copilot  
**Date:** 20/10/2025  
**Status:** ✅ VERIFIED & WORKING
