# Changelog - Banner Carousel

## Version 2.0 - Fixed Scroll Behavior

### 🐛 Bugs Fixed

#### 1. **Scroll nhiều item khi bấm nút**
**Vấn đề:** Khi bấm nút trái/phải, carousel nhảy nhiều item (3-4 items) thay vì 1 item.

**Nguyên nhân:** 
- PageController và Provider không đồng bộ
- Provider thay đổi index nhưng PageController đang ở vị trí khác
- Logic tính toán page không đúng

**Giải pháp:**
- Sử dụng banner ảo với `initialPage = 500000`
- Khi Provider thay đổi index, tính toán chính xác page cần scroll:
  - Next: `currentPage + 1`
  - Previous: `currentPage - 1`
- Sử dụng flag `_isAnimating` để tránh conflict giữa animation và user input

#### 2. **Drag scroll không đồng bộ với nút**
**Vấn đề:** Drag có thể scroll tự do nhiều items, không snap về từng item.

**Nguyên nhân:**
- Sử dụng `BouncingScrollPhysics` cho phép scroll tự do
- Không có logic snap to page

**Giải pháp:**
- Đổi sang `PageScrollPhysics` - tự động snap về page gần nhất
- Bỏ `Listener` để track drag
- PageView tự động xử lý snap behavior

### ✨ Improvements

#### Desktop Carousel (`desktop_carousel.dart`)

**Trước:**
```dart
final PageController _pageController = PageController(viewportFraction: 1.0);
bool _isDragging = false;

// Khởi tạo với jumpToPage
WidgetsBinding.instance.addPostFrameCallback((_) {
  if (_pageController.hasClients) {
    _pageController.jumpToPage(widget.provider.currentIndex);
  }
});

// Logic scroll không chính xác
void _onProviderChanged() {
  if (!_isDragging && _pageController.hasClients) {
    _pageController.animateToPage(
      widget.provider.currentIndex, // ❌ Sai: nhảy trực tiếp đến index
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }
}
```

**Sau:**
```dart
late PageController _pageController;
final int _initialPage = 500000; // Banner ảo
bool _isAnimating = false;

// Khởi tạo với initialPage
_pageController = PageController(
  initialPage: _initialPage + widget.provider.currentIndex,
  viewportFraction: 1.0,
);

// Logic scroll chính xác từng item
void _onProviderChanged() {
  if (!_isAnimating && _pageController.hasClients) {
    _isAnimating = true;
    final currentPage = _pageController.page?.round() ?? _initialPage;
    final targetIndex = widget.provider.currentIndex;
    final currentIndex = currentPage % widget.bannerImageUrls.length;
    
    // Tính toán page mới để scroll đúng 1 item
    int newPage;
    if (targetIndex == (currentIndex + 1) % widget.bannerImageUrls.length) {
      newPage = currentPage + 1; // ✅ Next: +1
    } else if (targetIndex == (currentIndex - 1 + widget.bannerImageUrls.length) % widget.bannerImageUrls.length) {
      newPage = currentPage - 1; // ✅ Previous: -1
    } else {
      newPage = _initialPage + targetIndex;
    }

    _pageController.animateToPage(
      newPage,
      duration: const Duration(milliseconds: 400), // Nhanh hơn, mượt hơn
      curve: Curves.easeInOut,
    ).then((_) {
      _isAnimating = false;
    });
  }
}
```

#### Physics Change
**Trước:** `BouncingScrollPhysics()` - Cho phép scroll tự do
**Sau:** `PageScrollPhysics()` - Snap to page, scroll từng item

#### Item Count
**Trước:** `itemCount: totalBanners * 1000` - Giới hạn
**Sau:** `itemCount: null` - Thực sự vô tận

### 🎯 Behavior Summary

#### Ví dụ với 5 banners: [1, 2, 3, 4, 5]

**Ban đầu:** Hiện `[1, 2, 3]`

**Bấm phải (Next):**
- Provider: index 0 → 1
- PageController: currentPage + 1
- Kết quả: `[2, 3, 4]` ✅

**Bấm phải tiếp:**
- Provider: index 1 → 2
- PageController: currentPage + 1
- Kết quả: `[3, 4, 5]` ✅

**Bấm phải tiếp:**
- Provider: index 2 → 3
- PageController: currentPage + 1
- Kết quả: `[4, 5, 1]` ✅ (vòng lặp)

**Bấm trái (Previous) từ `[4, 5, 1]`:**
- Provider: index 3 → 2
- PageController: currentPage - 1
- Kết quả: `[3, 4, 5]` ✅

**Drag sang phải:**
- PageView tự động snap về item tiếp theo
- `_onPageChanged` update Provider index
- Kết quả: Scroll đúng 1 item ✅

### 🔧 Technical Details

#### Infinite Scroll Logic
```
initialPage = 500000
realIndex = page % totalBanners

Page:      500000  500001  500002  500003  500004  500005  ...
RealIndex:    0      1       2       3       4       0     ...
```

#### Animation Blocking
```dart
bool _isAnimating = false;

// Khi bấm nút
if (!_isAnimating) {
  _isAnimating = true;
  _pageController.animateToPage(...).then((_) {
    _isAnimating = false; // Unlock sau khi animation xong
  });
}
```

### 📊 Performance

- **Animation duration:** 600ms → 400ms (nhanh hơn 33%)
- **Smooth scrolling:** PageScrollPhysics đảm bảo snap mượt mà
- **Memory:** Banner ảo không tốn thêm memory (lazy loading)
- **CPU:** Giảm re-render không cần thiết với `_isAnimating` flag

### 🎨 User Experience

✅ Scroll đúng 1 item mỗi lần
✅ Drag snap về item gần nhất
✅ Animation mượt mà, dịu mắt
✅ Không bị giật lag khi bấm nhanh
✅ Infinite scroll hoạt động hoàn hảo
✅ Banner phía sau ẩn đúng kích thước

### 📝 Files Changed

1. `desktop_carousel.dart` - 100% rewrite scroll logic
2. `mobile_tablet_carousel.dart` - 100% rewrite scroll logic  
3. `README.md` - Update documentation
4. `CHANGELOG.md` - This file

### 🚀 Ready to Use

Không có breaking changes! API giữ nguyên, chỉ fix behavior.
