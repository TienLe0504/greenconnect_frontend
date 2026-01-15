// lib/features/10_Banner/widgets/carousel/banner_carousel_widget.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart';
import 'banner_carousel_provider.dart';
import 'banner_image_item.dart';

/// Custom clipper cho phép overflow cả 4 cạnh để hiển thị khung hover đầy đủ
class _VerticalOverflowClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(
      -10, // left: cho phép overflow sang trái (để hiện khung hover)
      -15, // top: cho phép overflow lên trên
      size.width +
          10, // right: cho phép overflow sang phải (để hiện khung hover)
      size.height + 15, // bottom: cho phép overflow xuống dưới
    );
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => false;
}

/// Lớp helper để bật tính năng kéo-để-cuộn bằng chuột và cảm ứng
class _CustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

/// Widget chính cho Banner Carousel
/// Tự động điều chỉnh layout (1, 2 hoặc 3 banner) dựa trên kích thước màn hình
/// và duy trì trạng thái đồng bộ khi resize hoặc chuyển màn hình
///
/// **✅ Load real campaigns từ API qua CampaignsCubit**
class BannerCarouselWidget extends StatefulWidget {
  /// Chiều cao của carousel (tuỳ chỉnh theo màn hình)
  final double? height;

  /// Khoảng cách giữa các banner
  final double spacing;

  const BannerCarouselWidget({Key? key, this.height, this.spacing = 16.0})
    : super(key: key);

  @override
  State<BannerCarouselWidget> createState() => _BannerCarouselWidgetState();
}

class _BannerCarouselWidgetState extends State<BannerCarouselWidget> {
  late CampaignsCubit _campaignsCubit;
  BannerCarouselProvider? _carouselProvider;
  PageController? _pageController; // ✅ Nullable để có thể check
  final int _initialPage = 500000; // Bắt đầu ở giữa để scroll vô tận
  bool _isAnimating = false; // Biến để theo dõi trạng thái animate
  bool _isHovering = false; // Theo dõi trạng thái hover chuột cho toàn carousel
  int _totalBanners = 0; // ✅ Cache total banners từ API

  // Các giá trị cấu hình theo thiết bị
  double _viewportFraction = 1.0;
  double _currentHeight = 200;
  double _horizontalItemPadding = 0;
  double _navButtonWidth = 40;
  double _navButtonHeight = 40;
  double _navButtonIconSize = 28;
  double _navButtonRadius = 20;
  double _navButtonHorizontalOffset = 8; // Offset của nút điều hướng
  double _hoverBorderOffset =
      4.2; // 🎨 Offset của khung hover (điều chỉnh theo màn hình)

  @override
  void initState() {
    super.initState();
    // ❌ KHÔNG load ở đây nữa - HomeScreen sẽ load
    // Chỉ lấy reference đến cubit
    _campaignsCubit = context.read<CampaignsCubit>();
  }

  void _initializeProvider(int totalBanners) {
    if (_carouselProvider != null) return;

    _totalBanners = totalBanners; // ✅ Cache total banners
    _carouselProvider = BannerCarouselProvider(totalBanners: totalBanners);
    _carouselProvider!.addListener(_onProviderChanged);

    // ✅ Khởi tạo PageController ngay khi có provider
    if (_pageController == null && _viewportFraction > 0) {
      _pageController = PageController(
        initialPage: _initialPage + _carouselProvider!.currentIndex,
        viewportFraction: _viewportFraction,
        keepPage: false,
      );
      print(
        '🎨 [BannerCarousel] PageController created: viewport=$_viewportFraction, totalBanners=$totalBanners',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final oldViewportFraction = _viewportFraction;
    _updateResponsiveConfig();

    // ✅ Chỉ tạo PageController khi đã có provider
    if (_carouselProvider == null || _totalBanners == 0) return;

    // ✅ Tạo PageController lần đầu HOẶC recreate khi viewportFraction thay đổi
    if (_pageController == null) {
      // Lần đầu tiên: tạo mới với viewportFraction đã được tính
      _pageController = PageController(
        initialPage: _initialPage + _carouselProvider!.currentIndex,
        viewportFraction: _viewportFraction,
        keepPage: false,
      );
    } else if (oldViewportFraction != _viewportFraction) {
      // Resize: recreate controller với viewportFraction mới
      final currentIndex = _carouselProvider!.currentIndex;
      _pageController!.dispose();
      _pageController = PageController(
        initialPage: _initialPage + currentIndex,
        viewportFraction: _viewportFraction,
        keepPage: false,
      );
    }
  }

  void _updateResponsiveConfig() {
    final screenWidth = MediaQuery.of(context).size.width;

    // ✅ Xác định loại thiết bị dựa trên ngưỡng màn hình
    bool isDesktop = screenWidth >= 1024;
    bool isTablet = screenWidth >= 580 && screenWidth < 1024;

    if (isDesktop) {
      // 🖥️ Desktop: Hiển thị 3 banner cùng lúc (33.33% mỗi banner)
      _viewportFraction = 0.34; // 0.333... → 3 banners visible
      _currentHeight = widget.height ?? 300;
      _horizontalItemPadding = widget.spacing / 2;
      _navButtonWidth = 48;
      _navButtonHeight = 48;
      _navButtonIconSize = 32;
      _navButtonRadius = 24;
      _navButtonHorizontalOffset = 16;
      _hoverBorderOffset = 4.2; // 🎨 Khung hover lớn cho desktop
    } else if (isTablet) {
      // 📱 Tablet: Hiển thị 2 banner cùng lúc (50% mỗi banner)
      _viewportFraction = 0.5; // 50% → 2 banners visible
      _currentHeight = widget.height ?? 250;
      _horizontalItemPadding = widget.spacing / 2;
      _navButtonWidth = 44;
      _navButtonHeight = 44;
      _navButtonIconSize = 30;
      _navButtonRadius = 22;
      _navButtonHorizontalOffset = 12;
      _hoverBorderOffset = 3.5; // 🎨 Khung hover vừa cho tablet
    } else {
      // 📱 Mobile: Hiển thị 1 banner tại một thời điểm (98% để lú 2 bên)
      _viewportFraction = 0.98; // 98% → lú item bên cạnh
      _currentHeight = widget.height ?? 200;
      _horizontalItemPadding =
          widget.spacing / 2; // Thêm spacing để cách các banner
      _navButtonWidth = 40;
      _navButtonHeight = 40;
      _navButtonIconSize = 28;
      _navButtonRadius = 20;
      _navButtonHorizontalOffset = 8;
      _hoverBorderOffset =
          5.0; // 🎨 Khung hover đủ lớn để hiển thị cả 4 cạnh trên mobile
    }
  }

  @override
  void dispose() {
    _carouselProvider?.removeListener(_onProviderChanged);
    _pageController?.dispose();
    super.dispose();
  }

  void _onProviderChanged() {
    // Kiểm tra widget còn mounted và PageController còn active
    if (!mounted || _pageController == null || !_pageController!.hasClients)
      return;

    // Nếu sự thay đổi đến từ việc kéo thả, không animate
    if (_carouselProvider?.isDragging == true) return;
    if (_carouselProvider == null || _totalBanners == 0) return;

    _isAnimating = true; // Đánh dấu đang animate
    final targetIndex = _carouselProvider!.currentIndex;

    // Tính toán page logic mới để animate tới
    final double currentPageDouble =
        _pageController!.page ?? _initialPage.toDouble();
    final int currentPageLogical = currentPageDouble.round();
    final int currentBannerIndex = currentPageLogical % _totalBanners;

    int newPageLogical = currentPageLogical;

    if (targetIndex != currentBannerIndex) {
      // Tính khoảng cách đi tới và đi lùi để chọn đường ngắn nhất
      final int diffForward =
          (targetIndex - currentBannerIndex + _totalBanners) % _totalBanners;
      final int diffBackward =
          (currentBannerIndex - targetIndex + _totalBanners) % _totalBanners;

      if (diffForward <= diffBackward) {
        newPageLogical += diffForward;
      } else {
        newPageLogical -= diffBackward;
      }
    }

    _pageController!
        .animateToPage(
          newPageLogical,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        )
        .then((_) {
          _isAnimating = false; // Reset trạng thái animate sau khi hoàn tất
        });
  }

  void _onPageChanged(int page) {
    // Chỉ cập nhật provider khi thay đổi đến từ người dùng kéo thả
    if (_isAnimating || _carouselProvider == null || _totalBanners == 0) return;

    final newBannerIndex = page % _totalBanners;
    if (newBannerIndex != _carouselProvider!.currentIndex) {
      _carouselProvider!.isDragging = true;
      _carouselProvider!.goToIndex(newBannerIndex);
      _carouselProvider!.isDragging = false;
    }
  }

  /// Nút điều hướng (trái/phải) - Responsive theo màn hình
  Widget _buildNavigationButton({
    required IconData icon,
    required VoidCallback onPressed,
    required double width,
    required double height,
    required double iconSize,
    required double borderRadius,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.9),
      borderRadius: BorderRadius.circular(borderRadius),
      elevation: 4,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          child: Icon(icon, size: iconSize, color: Colors.black87),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Dùng BlocBuilder để load campaigns từ API
    return BlocBuilder<CampaignsCubit, CampaignsState>(
      bloc: _campaignsCubit,
      builder: (context, state) {
        // 1. Loading state - Shimmer skeleton
        if (state is BannerCampaignsLoading) {
          return SizedBox(
            height: _currentHeight + 20.0,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          );
        }

        // 2. Error state
        if (state is BannerCampaignsError) {
          return SizedBox(
            height: _currentHeight + 20.0,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'Không thể tải banner: ${state.message}',
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),
            ),
          );
        }

        // 3. Loaded state
        if (state is BannerCampaignsLoaded) {
          final campaigns = state.campaigns; // ✅ Giữ campaigns để lấy slug
          final bannerUrls = campaigns
              .map((c) => c.coverBannerUrl ?? '')
              .where((url) => url.isNotEmpty)
              .toList();

          if (bannerUrls.isEmpty) {
            return SizedBox(
              height: _currentHeight + 20.0,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Text('Không có banner nào')),
              ),
            );
          }

          // ✅ Initialize provider with actual campaign count
          _initializeProvider(bannerUrls.length);

          final totalBanners = bannerUrls.length;

          // ✅ Nếu controller chưa được khởi tạo, return shimmer skeleton
          if (_pageController == null) {
            return SizedBox(
              height: _currentHeight + 20.0,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            );
          }

          return SizedBox(
            height: _currentHeight + 20.0, // Tổng chiều cao bao gồm padding
            child: MouseRegion(
              onEnter: (_) => setState(() => _isHovering = true),
              onExit: (_) => setState(() => _isHovering = false),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: ClipRect(
                      clipper: _VerticalOverflowClipper(),
                      child: SizedBox(
                        height: _currentHeight,
                        child: ScrollConfiguration(
                          behavior: _CustomScrollBehavior(),
                          child: PageView.builder(
                            controller: _pageController!,
                            onPageChanged: _onPageChanged,
                            itemCount: null, // Vô tận
                            clipBehavior: Clip.none,
                            physics: const PageScrollPhysics(),
                            itemBuilder: (context, index) {
                              final bannerIndex = index % totalBanners;
                              final screenWidth = MediaQuery.of(
                                context,
                              ).size.width;
                              final isMobile =
                                  screenWidth <
                                  580; // ✅ Phát hiện nền tảng điện thoại
                              final isWeb =
                                  screenWidth >=
                                  580; // ✅ Phát hiện nền tảng web (desktop/tablet)

                              // ✅ Xử lý onTap theo nền tảng
                              VoidCallback? handleTap;

                              if (isMobile && bannerIndex < campaigns.length) {
                                // 📱 Mobile: Navigate to CategoriesScreenMobile
                                handleTap = () {
                                  final campaign = campaigns[bannerIndex];
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CategoriesScreenMobile(
                                            categoryName: campaign.campaignName,
                                            categoryId: campaign.slug,
                                          ),
                                    ),
                                  );
                                };
                              } else if (isWeb &&
                                  bannerIndex < campaigns.length) {
                                // 🖥️ Web: Navigate to /products/filter with campaign slug
                                handleTap = () {
                                  final campaign = campaigns[bannerIndex];
                                  context.go(
                                    '/products/filter?slug=${Uri.encodeComponent(campaign.slug)}&title=${Uri.encodeComponent(campaign.campaignName)}',
                                  );
                                };
                              }

                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: _horizontalItemPadding,
                                ),
                                child: BannerImageItem(
                                  imageUrl: bannerUrls[bannerIndex],
                                  height: _currentHeight,
                                  hoverBorderOffset: _hoverBorderOffset,
                                  onTap: handleTap,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ◀️ Nút Previous (hiện khi hover)
                  if (_isHovering && _carouselProvider != null)
                    Positioned(
                      left: _navButtonHorizontalOffset,
                      top: (10.0 + _currentHeight / 2) - (_navButtonHeight / 2),
                      child: _buildNavigationButton(
                        icon: Icons.chevron_left,
                        onPressed: () {
                          if (!_isAnimating) {
                            _carouselProvider!.previousBanner();
                          }
                        },
                        width: _navButtonWidth,
                        height: _navButtonHeight,
                        iconSize: _navButtonIconSize,
                        borderRadius: _navButtonRadius,
                      ),
                    ),

                  // ▶️ Nút Next (hiện khi hover)
                  if (_isHovering && _carouselProvider != null)
                    Positioned(
                      right: _navButtonHorizontalOffset,
                      top: (10.0 + _currentHeight / 2) - (_navButtonHeight / 2),
                      child: _buildNavigationButton(
                        icon: Icons.chevron_right,
                        onPressed: () {
                          if (!_isAnimating) {
                            _carouselProvider!.nextBanner();
                          }
                        },
                        width: _navButtonWidth,
                        height: _navButtonHeight,
                        iconSize: _navButtonIconSize,
                        borderRadius: _navButtonRadius,
                      ),
                    ),
                ],
              ),
            ),
          );
        }

        // 4. Default fallback
        return SizedBox(
          height: _currentHeight + 20.0,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10.0),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      },
    );
  }
}
