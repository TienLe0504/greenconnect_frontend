# Sơ đồ cấu trúc Banner Carousel System

## 📊 Component Hierarchy

```
HomeScreen
    └── MainLayout (Super Navbar)
        └── body: BannerCarouselWidget
            ├── BannerCarouselProvider (State Management)
            │   ├── currentIndex: int
            │   ├── autoPlayTimer: Timer
            │   ├── nextBanner()
            │   ├── previousBanner()
            │   └── goToIndex(int)
            │
            └── ResponsiveLayout
                ├── Desktop (>= 1024px)
                │   └── DesktopCarousel
                │       ├── PageView (3 banners)
                │       │   ├── Banner 1 (prev)
                │       │   ├── Banner 2 (center)
                │       │   └── Banner 3 (next)
                │       ├── MouseRegion (hover detection)
                │       ├── Listener (drag detection)
                │       ├── Left Navigation Button
                │       └── Right Navigation Button
                │
                ├── Tablet (600px - 1023px)
                │   └── MobileTabletCarousel
                │       ├── PageView (1 banner full width)
                │       ├── MouseRegion (hover detection)
                │       ├── Listener (drag detection)
                │       ├── Left Navigation Button
                │       ├── Right Navigation Button
                │       └── Indicator Dots
                │
                └── Mobile (< 600px)
                    └── MobileTabletCarousel
                        ├── PageView (1 banner full width)
                        ├── MouseRegion (hover detection)
                        ├── Listener (drag detection)
                        ├── Left Navigation Button
                        ├── Right Navigation Button
                        └── Indicator Dots
```

## 🔄 Data Flow

```
User Action (hover/drag/click)
    ↓
Provider State Update
    ├── currentIndex changed
    ├── Timer paused/resumed
    └── notifyListeners()
        ↓
UI Updates
    ├── PageController.animateToPage()
    ├── Navigation buttons visibility
    └── Indicator dots active state
```

## 🎯 State Management Flow

```
BannerCarouselProvider
    ├── Properties
    │   ├── _currentIndex: int (0 - totalBanners-1)
    │   ├── _isAutoPlaying: bool
    │   └── _autoPlayTimer: Timer?
    │
    ├── Public Methods
    │   ├── nextBanner()
    │   │   └── _currentIndex = (_currentIndex + 1) % totalBanners
    │   │
    │   ├── previousBanner()
    │   │   └── _currentIndex = (_currentIndex - 1 + totalBanners) % totalBanners
    │   │
    │   ├── goToIndex(int)
    │   │   └── _currentIndex = index
    │   │
    │   ├── pauseAutoPlay()
    │   │   └── _stopAutoPlay()
    │   │
    │   └── resumeAutoPlay()
    │       └── _startAutoPlay() if _isAutoPlaying
    │
    └── Private Methods
        ├── _startAutoPlay()
        │   └── Timer.periodic(5s, nextBanner)
        │
        ├── _stopAutoPlay()
        │   └── _autoPlayTimer?.cancel()
        │
        └── _resetAutoPlayTimer()
            └── Restart timer after user interaction
```

## 📱 Responsive Behavior

```
Screen Width Detection
    ↓
┌─────────────────────────────────────────┐
│ < 600px → Mobile                        │
│   - 1 banner full width                 │
│   - Indicator dots                      │
│   - Height: 200px                       │
│   - Padding: 8px                        │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 600px - 1023px → Tablet                 │
│   - 1 banner full width                 │
│   - Indicator dots                      │
│   - Height: 250px                       │
│   - Padding: 8px                        │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ >= 1024px → Desktop                     │
│   - 3 banners side by side              │
│   - Each banner: ~33% width             │
│   - Height: 300px                       │
│   - Padding: 16px                       │
│   - Spacing: 16px between banners       │
└─────────────────────────────────────────┘
```

## 🎨 Layout Structure

### Desktop (3 banners)
```
┌─────────────────────────────────────────────────────────────────┐
│ ┌──────┐ ┌──────┐                         ┌──────┐ ┌──────┐   │
│ │  ←   │ │Banner│    │Banner│    │Banner│ │  →   │           │
│ └──────┘ │  1   │    │  2   │    │  3   │ └──────┘           │
│          └──────┘    └──────┘    └──────┘                     │
│          [spacing]   [spacing]                                 │
└─────────────────────────────────────────────────────────────────┘
```

### Mobile/Tablet (1 banner)
```
┌───────────────────────────────────────┐
│ ┌──┐                         ┌──┐    │
│ │← │      Banner Image       │→ │    │
│ └──┘                         └──┘    │
│                                       │
│         ● ● ● ○ ●                    │
│      (indicator dots)                 │
└───────────────────────────────────────┘
```

## 🔀 Infinite Scroll Logic

```
itemCount: totalBanners * 1000 (pseudo-infinite)

Display Index Calculation:
    realIndex = displayIndex % totalBanners

Example with 5 banners:
    displayIndex: 0  1  2  3  4  5  6  7  8  9  10 ...
    realIndex:    0  1  2  3  4  0  1  2  3  4   0 ...
                  ↑              ↑              ↑
                  Loop start     Loop           Loop
```

## 🖱️ User Interactions

```
Hover → MouseRegion.onEnter
    ├── setState(_isHovering = true)
    ├── Show navigation buttons
    └── provider.pauseAutoPlay()

Drag → Listener.onPointerDown
    ├── setState(_isDragging = true)
    └── provider.pauseAutoPlay()

Click Left Button
    └── provider.previousBanner()
        └── PageController.animateToPage(currentIndex)

Click Right Button
    └── provider.nextBanner()
        └── PageController.animateToPage(currentIndex)

Auto-play Timer (5 seconds)
    └── provider.nextBanner()
        └── PageController.animateToPage(currentIndex)
```

## 🎯 Key Features Implementation

### 1. Cursor bàn tay (Hand cursor)
```dart
MouseRegion(
  cursor: SystemMouseCursors.click,
  child: ...
)
```

### 2. Navigation buttons on hover
```dart
if (_isHovering)
  Positioned(
    left/right: 16,
    child: _buildNavigationButton(...)
  )
```

### 3. Infinite scroll
```dart
PageView.builder(
  itemCount: totalBanners * 1000,
  itemBuilder: (context, index) {
    return widget(index % totalBanners);
  }
)
```

### 4. Auto-play pause/resume
```dart
onEnter: (_) => provider.pauseAutoPlay(),
onExit: (_) => provider.resumeAutoPlay(),
```

### 5. Image fit (không méo, không lồi)
```dart
Image.network(
  imageUrl,
  fit: BoxFit.cover,
  width: double.infinity,
  height: height,
)
```

## 📁 File Organization

```
lib/features/
    ├── 1_home/
    │   └── screens/
    │       └── home_screen.dart (uses BannerCarouselWidget)
    │
    └── 10_Banner/
        └── widgets/
            └── carousel/
                ├── banner_carousel_widget.dart      (Entry point)
                ├── banner_carousel_provider.dart    (State)
                ├── desktop_carousel.dart            (Desktop UI)
                ├── mobile_tablet_carousel.dart      (Mobile/Tablet UI)
                ├── banner_image_item.dart           (Image component)
                ├── README.md                        (Documentation)
                ├── IMPLEMENTATION_SUMMARY.md        (Summary)
                └── ARCHITECTURE.md                  (This file)
```
