// lib/features/10_Banner/widgets/mobile_banner_carousel.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/10_Banner/models/banner_carousel_data.dart';
import 'package:green_connect/features/10_Banner/widgets/shared/banner_card.dart';
import 'package:green_connect/features/10_Banner/widgets/shared/navigation_button.dart';

/// Mobile Banner Carousel - Hiển thị 1 banner đồng thời
class MobileBannerCarousel extends StatefulWidget {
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

  const MobileBannerCarousel({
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
  State<MobileBannerCarousel> createState() => _MobileBannerCarouselState();
}

class _MobileBannerCarouselState extends State<MobileBannerCarousel> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: BannerCard(banner: widget.banners[index]),
                    );
                  },
                );
              },
            ),

            // Navigation arrows - luôn hiển thị trên mobile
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
        ),
      ),
    );
  }
}
