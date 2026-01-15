// lib/widgets/sidebar/sidebar_desktop.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_state.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_state.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_event.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_item_model.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_service.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_state.dart';
import 'package:green_connect/core/utils/auth_dialog_helper.dart';

class SidebarDesktop extends StatefulWidget {
  final List<SidebarItemModel>
  categoryItems; // DEPRECATED - giữ cho backward compatibility
  final String selectedAddress;
  final DateTime selectedDate;
  final Function(String)? onAddressChanged;
  final Function(DateTime)? onDateChanged;

  const SidebarDesktop({
    super.key,
    required this.categoryItems,
    required this.selectedAddress,
    required this.selectedDate,
    this.onAddressChanged,
    this.onDateChanged,
  });

  @override
  State<SidebarDesktop> createState() => _SidebarDesktopState();
}

class _SidebarDesktopState extends State<SidebarDesktop> {
  late String _selectedAddress;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedAddress = widget.selectedAddress;
    _selectedDate = widget.selectedDate;

    // ❌ REMOVED: Categories đã được load trong BlocProvider.create()
    // → Không cần load lại ở đây

    // ✅ Đồng bộ Sidebar với URL khi F5
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSidebarWithUrl();
    });
  }

  // ✅ Logic đồng bộ URL nâng cao
  void _syncSidebarWithUrl() {
    try {
      // 1. Lấy URI trực tiếp từ RouteProvider (Chính xác nhất khi vừa F5)
      final Uri uri = GoRouter.of(context).routeInformationProvider.value.uri;
      final String path = uri.path;
      final Map<String, String> params = uri.queryParameters;

      String? targetTitle;

      // Debug để xem URL đang là gì
      debugPrint('🔍 [F5 Sync] Current Path: $path');
      debugPrint('🔍 [F5 Sync] Current Params: $params');

      // 2. Logic Mapping
      if (path.contains('/products/filter')) {
        if (params['isBestSeller'] == 'true') {
          targetTitle = 'Bán chạy';
        } else if (params['isFeatured'] == 'true') {
          targetTitle = 'Nổi bật';
        } else if (params['isNew'] == 'true') {
          targetTitle = 'Mới nhất';
        } else if (params['isOnSale'] == 'true') {
          targetTitle = 'Khuyến mãi';
        } else if (params.containsKey('title')) {
          // Campaign title
          targetTitle = params['title'];
        }
      } else if (path.contains('/category')) {
        if (params.containsKey('name')) {
          targetTitle = params['name'];
        }
      } else if (path.contains('/profile/saved')) {
        targetTitle = 'Yêu thích';
      }

      // 3. Xử lý & Bắn Event
      if (targetTitle != null) {
        // ⚠️ QUAN TRỌNG: queryParameters của Dart thường đã decode sẵn.
        // Nhưng nếu chuỗi vẫn còn dạng "Rau+củ", ta cần đảm bảo thay thế + bằng space
        // hoặc dùng Uri.decodeQueryComponent nếu lấy raw string.

        // Cách an toàn nhất: Trim khoảng trắng thừa và thay + bằng space nếu còn sót
        String finalTitle = targetTitle.replaceAll('+', ' ').trim();

        // Nếu tên trong URL bị mã hóa 2 lần (ít gặp), dùng dòng dưới:
        // finalTitle = Uri.decodeQueryComponent(finalTitle);

        debugPrint(
          '🎯 [F5 Sync] Found Title: "$targetTitle" -> Converted: "$finalTitle"',
        );

        // Trigger Bloc
        context.read<SidebarBloc>().add(SelectSidebarItem(finalTitle));
      } else {
        debugPrint('⚠️ [F5 Sync] No matching sidebar item found for this URL');
      }
    } catch (e) {
      debugPrint('❌ [F5 Sync] Error: $e');
    }
  }

  @override
  void didUpdateWidget(SidebarDesktop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedAddress != _selectedAddress) {
      _selectedAddress = widget.selectedAddress;
    }
    if (widget.selectedDate != _selectedDate) {
      _selectedDate = widget.selectedDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fixedItems = SidebarService.getFixedItems();
    final footerItems = SidebarService.getFooterItems();

    return Container(
      color: const Color.fromARGB(
        255,
        237,
        245,
        254,
      ), // Màu xanh ngọc lam nhạt (Cyan 50) như Weee!
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Logo - padding nhỏ hơn
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: GreenConnectLogo(),
          ),

          // 2. Fixed items (Tìm kiếm, Ưu đãi, Thịnh hành)
          ...fixedItems
              .map((item) => _buildSidebarItem(context, item, isLarge: true))
              .toList(),

          // Divider mỏng, màu nhạt hơn
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            child: Divider(
              color: const Color.fromARGB(255, 21, 67, 120),
              height: 1.2,
              thickness: 0.5,
            ),
          ),

          // 3. Scrollable area (campaigns + categories + footer) - 🎯 Dynamic từ API
          Expanded(
            child: BlocBuilder<CampaignsCubit, CampaignsState>(
              builder: (context, campaignState) {
                return BlocBuilder<
                  SidebarCategoriesCubit,
                  SidebarCategoriesState
                >(
                  builder: (context, categoriesState) {
                    // 🎯 Build campaigns list từ state
                    List<SidebarItemModel> campaignItems = [];

                    if (campaignState is BannerCampaignsLoaded) {
                      campaignItems =
                          SidebarService.convertCampaignsToSidebarItems(
                            campaignState.campaigns,
                          );
                    }

                    // 🎯 LOADING STATE - Show skeleton when categories are loading
                    if (categoriesState is SidebarCategoriesLoading ||
                        categoriesState is SidebarCategoriesInitial) {
                      return ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          // Skeleton items (10 items)
                          ...List.generate(10, (index) => _buildSkeletonItem()),
                          // Divider
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 4.0,
                            ),
                            child: Divider(
                              color: Color.fromARGB(255, 21, 69, 120),
                              height: 1.2,
                              thickness: 0.5,
                            ),
                          ),
                          // Footer items
                          ...footerItems
                              .map(
                                (item) => _buildSidebarItem(
                                  context,
                                  item,
                                  isFooter: true,
                                ),
                              )
                              .toList(),
                          const SizedBox(height: 8),
                        ],
                      );
                    }

                    // Build categories list từ state
                    List<SidebarItemModel> categoryItems;

                    if (categoriesState is SidebarCategoriesLoaded) {
                      // ✅ Convert API data to SidebarItemModel
                      categoryItems =
                          SidebarService.convertCategoriesToSidebarItems(
                            categoriesState.categories,
                          );
                    } else if (categoriesState is SidebarCategoriesError) {
                      // ❌ Fallback to hardcoded data on error
                      print(
                        '⚠️ [SidebarDesktop] Error loading categories, using fallback',
                      );
                      categoryItems =
                          SidebarService.getScrollableCategoryItems();
                    } else {
                      // Default fallback
                      categoryItems =
                          SidebarService.getScrollableCategoryItems();
                    }

                    return ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        // 🎯 Campaign items (banners) - chỉ 2 item đầu có NEW tag
                        if (campaignItems.isNotEmpty) ...[
                          ...campaignItems
                              .asMap()
                              .entries
                              .map(
                                (entry) => _buildSidebarItem(
                                  context,
                                  entry.value,
                                  isCampaign: true,
                                  showNew:
                                      entry.key <
                                      2, // Chỉ 2 campaign đầu tiên có NEW
                                ),
                              )
                              .toList(),
                          // Divider giữa campaigns và categories
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(
                          //     horizontal: 16.0,
                          //     vertical: 4.0,
                          //   ),
                          //   child: Divider(
                          //     color: const Color.fromARGB(255, 21, 69, 120),
                          //     height: 1.2,
                          //     thickness: 0.5,
                          //   ),
                          // ),
                        ],

                        // Category items - chỉ 3 item đầu có NEW tag
                        ...categoryItems
                            .asMap()
                            .entries
                            .map(
                              (entry) => _buildSidebarItem(
                                context,
                                entry.value,
                                showNew:
                                    entry.key <
                                    3, // Chỉ 3 danh mục đầu tiên có NEW
                              ),
                            )
                            .toList(),

                        // Divider giữa categories và footer
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 4.0,
                          ),
                          child: Divider(
                            color: const Color.fromARGB(255, 255, 255, 255),
                            height: 1,
                            thickness: 0.5,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 4.0,
                          ),
                          child: Divider(
                            color: const Color.fromARGB(255, 21, 69, 120),
                            height: 1.2,
                            thickness: 0.5,
                          ),
                        ),
                        ...footerItems
                            .map(
                              (item) => _buildSidebarItem(
                                context,
                                item,
                                isFooter: true,
                              ),
                            )
                            .toList(),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    BuildContext context,
    SidebarItemModel item, {
    bool isLarge = false,
    bool isFooter = false,
    bool isCampaign = false,
    bool showNew = false,
  }) {
    return BlocBuilder<SidebarBloc, SidebarState>(
      builder: (context, state) {
        final bool isActive = state.activeItemTitle == item.title;
        // Màu xanh đậm khi active/click (như Weee!)
        final Color activeBackgroundColor = const Color.fromARGB(
          255,
          39,
          29,
          146,
        );
        final Color activeTextColor = const Color.fromARGB(255, 255, 255, 255);
        // Màu text khi không active
        final Color inactiveColor = const Color(0xFF1E1E1E);

        // Tạo leading widget với kích thước cố định
        Widget leadingWidget;
        if (item.imageUrl != null) {
          // 🎯 Icon danh mục với CachedNetworkImage (Cloudinary) + Border tròn
          leadingWidget = ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl!,
              width: 35,
              height: 35,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              errorWidget: (context, url, error) {
                return const Icon(
                  Icons.image_not_supported_outlined,
                  size: 20,
                  color: Color(0xFF757575),
                );
              },
            ),
          );
        } else {
          leadingWidget = SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              item.icon,
              color: isActive ? activeTextColor : inactiveColor,
              size: isLarge ? 24 : 22,
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 10.0,
            vertical: 0,
          ), // Giảm spacing giữa items
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                context.read<SidebarBloc>().add(SelectSidebarItem(item.title));

                // 🎯 Navigate to campaign filter page if it's a campaign item
                if (isCampaign && item.campaignSlug != null) {
                  context.go(
                    '/products/filter?slug=${Uri.encodeComponent(item.campaignSlug!)}&title=${Uri.encodeComponent(item.title)}',
                  );
                }
                // ✅ Navigate to category page if it's a category item (has imageUrl)
                else if (item.imageUrl != null && item.categoryId != null) {
                  // ✅ Truyền cả name và id
                  context.go(
                    '/category?name=${Uri.encodeComponent(item.title)}&id=${item.categoryId}',
                  );
                } else if (item.imageUrl != null) {
                  // Fallback: chỉ truyền name
                  context.go(
                    '/category?name=${Uri.encodeComponent(item.title)}',
                  );
                } else {
                  // ✅ Fixed items without imageUrl - Navigate based on title
                  switch (item.title) {
                    case 'Yêu thích':
                      // ✅ Kiểm tra auth và role customer trước khi navigate
                      final authState = context.read<AuthCubit>().state;
                      if (authState is AuthAuthenticated &&
                          authState.user.primaryRole.toLowerCase() ==
                              'customer') {
                        context.go('/profile/saved');
                      } else if (authState is! AuthAuthenticated) {
                        // Hiển thị popup đăng nhập nếu chưa đăng nhập
                        AuthDialogHelper.showAuthDialog(context);
                      }
                      // Không làm gì nếu đã đăng nhập nhưng không phải customer
                      break;
                    case 'Khuyến mãi':
                      context.go(
                        '/products/filter?isOnSale=true&title=Sản phẩm khuyến mãi',
                      );
                      break;
                    case 'Nổi bật':
                      context.go(
                        '/products/filter?isFeatured=true&title=Sản phẩm nổi bật',
                      );
                      break;
                    case 'Tải ứng dụng':
                      // ✅ Lấy download link từ FooterCubit
                      final footerState = context.read<FooterCubit>().state;
                      String? downloadUrl;
                      if (footerState is FooterLoaded) {
                        try {
                          final downloadLink = footerState.footerData.sections
                              .expand((section) => section.links)
                              .firstWhere(
                                (link) =>
                                    link.iconKey.name.toUpperCase() ==
                                    'DOWNLOAD',
                              );
                          downloadUrl = downloadLink.value;
                        } catch (e) {
                          debugPrint('Download link not found in footer');
                        }
                      }
                      if (downloadUrl != null && downloadUrl.isNotEmpty) {
                        // Open external URL
                        launchUrl(
                          Uri.parse(downloadUrl),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                      break;
                    default:
                      // Other items - no action
                      break;
                  }
                }
              },
              borderRadius: BorderRadius.circular(8.0),
              // Hover đậm hơn, nhưng chỉ áp dụng khi KHÔNG active
              hoverColor: isActive
                  ? const Color.fromARGB(255, 39, 29, 146)
                  : const Color.fromARGB(255, 178, 215, 255),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  // Click/Active → xanh đậm
                  color: isActive ? activeBackgroundColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 4.0, // Giảm thêm từ 6.0 → 4.0 để gần nhau hơn
                  ),
                  child: Row(
                    children: [
                      // Leading (Icon/Image) - Fixed width
                      leadingWidget,
                      const SizedBox(width: 10),
                      // Title với text overflow
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            // Font size vừa phải, giống Weee!
                            fontSize: isFooter ? 13 : (isLarge ? 15.5 : 14.5),
                            // Tăng độ bold: w700 cho large, w600 cho normal, w700 cho active
                            fontWeight: isActive
                                ? FontWeight.w700
                                : (isLarge ? FontWeight.w700 : FontWeight.w600),
                            // Chữ trắng khi active, đen khi không active
                            color: isActive ? activeTextColor : inactiveColor,
                            height: 1.3,
                            letterSpacing: 0.15,
                            fontFamily: 'Montserrat',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // NEW tag nếu có (hoặc campaign mới)
                      if (item.isNew || showNew) ...[
                        const SizedBox(width: 6),
                        _buildNewTag(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // 🎯 Skeleton loading item
  Widget _buildSkeletonItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0),
      child: SizedBox(
        height: 42, // ✅ Fixed height to prevent layout errors
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          child: Row(
            children: [
              // Icon skeleton
              Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Title skeleton
              Expanded(
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget riêng cho tag "Mới"
  Widget _buildNewTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: const Color(0xFFFF3D00),
        borderRadius: BorderRadius.circular(2.5),
      ),
      child: const Text(
        'Mới',
        style: TextStyle(
          color: Color.fromARGB(255, 255, 255, 255),
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          height: 1.0,
          fontFamily: 'Montserrat',
        ),
      ),
    );
  }
}
