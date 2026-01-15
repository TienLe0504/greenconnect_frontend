// lib/features/10_Banner/models/banner_carousel_data.dart

/// Model cho dữ liệu banner carousel
class BannerCarouselData {
  final String imageUrl;
  final String? title;

  const BannerCarouselData({required this.imageUrl, this.title});

  // Danh sách banner mặc định
  static const List<BannerCarouselData> defaultBanners = [
    BannerCarouselData(
      imageUrl:
          'https://img06.weeecdn.com/mkt/banner/852/934/45B1B5A75F405FD4.png!c0x560_q80.auto',
      title: 'Banner 1',
    ),
    BannerCarouselData(
      imageUrl:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800',
      title: 'Banner 2',
    ),
    BannerCarouselData(
      imageUrl:
          'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=800',
      title: 'Banner 3',
    ),
    BannerCarouselData(
      imageUrl:
          'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=800',
      title: 'Banner 4',
    ),
    BannerCarouselData(
      imageUrl:
          'https://images.unsplash.com/photo-1490818387583-1baba5e638af?w=800',
      title: 'Banner 5',
    ),
    BannerCarouselData(
      imageUrl:
          'https://images.unsplash.com/photo-1416339306562-f3d12fefd36f?w=800',
      title: 'Banner 6',
    ),
  ];
}
