// lib/features/10_Banner/widgets/desktop_banner_carousel.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/10_Banner/models/banner_carousel_data.dart';
import 'package:green_connect/features/10_Banner/widgets/shared/banner_card.dart';
import 'package:green_connect/features/10_Banner/widgets/shared/navigation_button.dart';

/// Desktop Banner Carousel - Hiển thị 3 banners đồng thời
class DesktopBannerCarousel extends StatefulWidget {
  final List<BannerCarouselData> banners;
  final ScrollController scrollController;
  final int currentIndex;
  final VoidCallback onScrollLeft;
  final VoidCallback onScrollRight;
  final Function(DragStartDetails) onDragStart;
  final Function(DragUpdateDetails) onDragUpdate;
  final Function(DragEndDetails) onDragEnd;
  final double carouselHeight;
  final int itemsPerView;

  const DesktopBannerCarousel({
    Key? key,
    required this.banners,
    required this.scrollController,
    required this.currentIndex,
    required this.onScrollLeft,
    required this.onScrollRight,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.carouselHeight,
    required this.itemsPerView,
  }) : super(key: key);

  @override
  State<DesktopBannerCarousel> createState() => _DesktopBannerCarouselState();
}

class _DesktopBannerCarouselState extends State<DesktopBannerCarousel> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onHorizontalDragStart: widget.onDragStart,
        onHorizontalDragUpdate: widget.onDragUpdate,
        onHorizontalDragEnd: widget.onDragEnd,
        child: Container(
          height: widget.carouselHeight,
          child: Stack(
            children: [
              // Horizontal scrollable list
              ListView.builder(
                controller: widget.scrollController,
                scrollDirection: Axis.horizontal,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.banners.length,
                itemBuilder: (context, index) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = MediaQuery.of(context).size.width;
                      final itemWidth = screenWidth / widget.itemsPerView;
                      return Container(
                        width: itemWidth,
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: BannerCard(banner: widget.banners[index]),
                      );
                    },
                  );
                },
              ),

              // Navigation arrows - chỉ hiện khi hover
              if (_isHovering) ...[
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: NavigationButton(
                      icon: Icons.chevron_left,
                      onPressed: widget.onScrollLeft,
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: NavigationButton(
                      icon: Icons.chevron_right,
                      onPressed: widget.onScrollRight,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
