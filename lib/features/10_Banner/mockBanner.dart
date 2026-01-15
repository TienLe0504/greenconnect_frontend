// lib/features/10_Banner/mock_banner.dart

import 'package:flutter/material.dart';

class BannerEntity {
  final String imageUrl;
  final Color backgroundColor; // Màu nền dự phòng khi ảnh chưa tải

  // Các trường văn bản cho banner, có thể null để linh hoạt
  final String superTitle;
  final String title;
  final String? specialTitle;
  final String? tagText;
  final String? subtitle;
  final String? discountText; // Ví dụ: "50%"

  const BannerEntity({
    required this.imageUrl,
    required this.backgroundColor,
    required this.superTitle,
    required this.title,
    this.specialTitle,
    this.tagText,
    this.subtitle,
    this.discountText,
  });
}

// *** DỮ LIỆU MOCK ĐÃ ĐƯỢC CẬP NHẬT ĐỂ PHÙ HỢP VỚI BANNER CARD ***
final List<BannerEntity> mockBanners = [
  // Banner 1: Cà phê (Giữ nguyên thiết kế gốc)
  BannerEntity(
    imageUrl: 'lib/Image/image_bg.jpg', // Thay bằng đường dẫn asset của bạn
    backgroundColor: const Color(0xFF2d3436),
    superTitle: 'Exclusive Product New Arrival',
    title: 'Organic Coffee',
    specialTitle: 'SPECIAL BLEND',
    tagText: 'Fresh!',
    subtitle: 'BREAKFAST PRODUCTS ON SALE',
    discountText: '50%',
  ),
  // Banner 2: Rau củ quả
  BannerEntity(
    imageUrl: 'lib/Image/image2.jpg', // Thay bằng đường dẫn asset của bạn
    backgroundColor: const Color(0xFFF0F5EE),
    superTitle: '100% ORGANIC & FRESH',
    title: 'Your Daily Greens',
    subtitle: 'Delivered to your doorstep.',
    discountText: '25%',
    // Banner này không có specialTitle và tagText
  ),
  // Banner 3: Sinh tố
  BannerEntity(
    imageUrl: 'lib/Image/image2.jpg', // Thay bằng đường dẫn asset của bạn
    backgroundColor: const Color(0xFFF9EEEE),
    superTitle: 'BOOST YOUR DAY',
    title: 'Energy Smoothies',
    specialTitle: 'FRUIT POWER',
    tagText: 'Yummy!',
    subtitle: 'Buy 2 Get 1 Free',
    // Banner này không có discountText kiểu %
  ),
];
