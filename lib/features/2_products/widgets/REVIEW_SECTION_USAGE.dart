// USAGE EXAMPLE - How to integrate SectionHorizontalPaginatedReview into your home screen

/*
===============================================================================
USAGE EXAMPLE: Adding "Sản Phẩm Đánh Giá Cao" Section
===============================================================================

1. Import the necessary files in your home_screen.dart or wherever you want to use it:

import 'package:green_connect/features/2_products/widgets/SectionHorizontalPaginatedReview.dart';
import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';

2. Create a separate Cubit instance for the review products section:

class _HomeScreenState extends State<HomeScreen> {
  // Existing cubits...
  late final ProductSectionCubit _flashSaleCubit;
  
  // ✅ NEW: Cubit for highly-rated products
  late final ProductSectionCubit _highlyRatedCubit;

  @override
  void initState() {
    super.initState();
    
    // Initialize existing cubits...
    _flashSaleCubit = ProductSectionCubit(
      productRepository: context.read<MockProductRepository>(),
    )..loadProducts(limit: 10);

    // ✅ NEW: Initialize highly-rated products cubit
    _highlyRatedCubit = ProductSectionCubit(
      productRepository: context.read<MockProductRepository>(),
    )..loadProducts(limit: 8); // Load 8 products for review section
  }

  @override
  void dispose() {
    _flashSaleCubit.close();
    _highlyRatedCubit.close(); // ✅ Don't forget to dispose
    super.dispose();
  }

3. Add the section to your home screen's Column/ListView:

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ... existing sections (banner, flash sale, etc.)
            
            // ✅ Flash Sale Section (existing)
            BlocProvider.value(
              value: _flashSaleCubit,
              child: SectionHorizontalPaginated(
                title: "Sản Phẩm Khuyến Mãi",
                wishlistedProductIds: _wishlistedIds,
                onWishlistTap: (p) => _toggleWishlist(p.id),
                onSeeAllTap: () {
                  debugPrint('👀 Xem tất cả Flash Sale');
                },
                countdownWidget: const FlashSaleCountdown(
                  duration: Duration(hours: 2, minutes: 29, seconds: 46),
                ),
              ),
            ),
            
            const SizedBox(height: 32), // Spacing between sections
            
            // ✅ NEW: Highly-Rated Products Section with Reviews
            BlocProvider.value(
              value: _highlyRatedCubit,
              child: SectionHorizontalPaginatedReview(
                title: "Sản Phẩm Đánh Giá Cao",
                wishlistedProductIds: _wishlistedIds,
                onWishlistTap: (p) => _toggleWishlist(p.id),
                onSeeAllTap: () {
                  debugPrint('👀 Xem tất cả sản phẩm đánh giá cao');
                  // Navigate to full review products page
                },
              ),
            ),
            
            const SizedBox(height: 32),
            
            // ... other sections
          ],
        ),
      ),
    );
  }
}

===============================================================================
KEY FEATURES OF THE REVIEW SECTION:
===============================================================================

✅ Responsive Layout:
   - Desktop: Shows 4 cards per view
   - Tablet: Shows 2 cards per view
   - Mobile: Shows 1 card per view

✅ Card Features:
   - Larger size (500px height vs 310px for regular cards)
   - Product image with discount badge
   - Product name, price, and rating
   - Featured review section with:
     * Reviewer avatar and name
     * Review date (formatted: "Hôm nay", "Hôm qua", "X ngày trước")
     * Review comment (max 4 lines)
     * Review image count indicator

✅ Scroll Features:
   - Horizontal smooth scrolling
   - Left/Right arrow buttons (shown on hover)
   - Mouse drag support
   - Pagination support (load more on scroll)

✅ Integration with Existing System:
   - Uses same ProductSectionCubit architecture
   - Compatible with existing wishlist system
   - Follows same BLoC pattern as other sections

===============================================================================
MOCK DATA STRUCTURE:
===============================================================================

The mock data is in: lib/core/data/mock_product_review_data.dart

Each product has:
- All standard product fields (id, name, price, etc.)
- reviews array with:
  * reviewerName: "namy1911"
  * reviewDate: "2025-10-20T00:00:00Z"
  * rating: 5.0
  * comment: "The flavor is good 👍..."
  * images: ["url1", "url2"]

The first review is automatically displayed on the card.

===============================================================================
CUSTOMIZATION OPTIONS:
===============================================================================

1. Change number of items per view:
   Edit HorizontalOneRowPaginatedReview._getCardWidth()
   
2. Change card height:
   Edit const double rowHeight = 500 in HorizontalOneRowPaginatedReview
   
3. Change review display:
   Edit ProductCardReview._buildReviewSection()
   
4. Add click handlers:
   onProductTap: (product) {
     // Navigate to product detail
   },
   onSeeAllTap: () {
     // Navigate to all reviews page
   },

===============================================================================
*/
