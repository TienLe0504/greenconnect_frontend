// lib/features/10_Banner/models/weee_banner_model.dart

/// Model cho dữ liệu banner Weee
class WeeeBannerModel {
  final String imageUrl;

  const WeeeBannerModel({required this.imageUrl});

  // Danh sách 5 banner mẫu từ Weee
  static const List<WeeeBannerModel> sampleBanners = [
    WeeeBannerModel(
      imageUrl:
          'https://img06.weeecdn.com/mkt/banner/882/002/1E5114DF1EEBAECC.png!c0x1120_q80.auto',
    ),
    WeeeBannerModel(
      imageUrl:
          'https://img06.weeecdn.com/mkt/banner/852/934/45B1B5A75F405FD4.png!c0x560_q80.auto',
    ),
    WeeeBannerModel(
      imageUrl:
          'https://img06.weeecdn.com/mkt/banner/882/003/2F6225E81FABF1DD.png!c0x1120_q80.auto',
    ),
    WeeeBannerModel(
      imageUrl:
          'https://img06.weeecdn.com/mkt/banner/882/004/3G7336F92GBCG2EE.png!c0x1120_q80.auto',
    ),
    WeeeBannerModel(
      imageUrl:
          'https://img06.weeecdn.com/mkt/banner/882/005/4H8447GA3HCDH3FF.png!c0x1120_q80.auto',
    ),
  ];
}
