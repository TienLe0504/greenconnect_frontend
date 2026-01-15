// lib/features/9_Navbar/navbar/sidebar_mobile.dart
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
import 'package:green_connect/features/18_payment/widgets/AddressSelectionPopup.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_date_picker.dart';
import 'package:green_connect/core/utils/auth_dialog_helper.dart';

class SidebarMobile extends StatefulWidget {
  final List<SidebarItemModel>
  categoryItems; // DEPRECATED - giữ cho backward compatibility
  final String selectedAddress;
  final DateTime selectedDate;
  final Function(String)? onAddressChanged;
  final Function(DateTime)? onDateChanged;

  const SidebarMobile({
    super.key,
    required this.categoryItems,
    required this.selectedAddress,
    required this.selectedDate,
    this.onAddressChanged,
    this.onDateChanged,
  });

  @override
  State<SidebarMobile> createState() => _SidebarMobileState();
}

class _SidebarMobileState extends State<SidebarMobile> {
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
  void didUpdateWidget(SidebarMobile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedAddress != _selectedAddress) {
      _selectedAddress = widget.selectedAddress;
    }
    if (widget.selectedDate != _selectedDate) {
      _selectedDate = widget.selectedDate;
    }
  }

  String _formatShortAddress(String address) {
    if (address.length > 18) {
      return '${address.substring(0, 15)}...';
    }
    return address;
  }

  String _getDeliveryDateDisplay() {
    final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final dayShort = days[(_selectedDate.weekday - 1) % 7];
    final dayNum = _selectedDate.day.toString().padLeft(2, '0');
    final month = _selectedDate.month.toString().padLeft(2, '0');
    return '$dayShort $dayNum/$month';
  }

  @override
  Widget build(BuildContext context) {
    // Lấy danh sách items một lần duy nhất
    final topItems = SidebarService.getMobileTopItems();
    final footerItems = SidebarService.getFooterItems();

    return Container(
      color: const Color.fromARGB(255, 237, 245, 254),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: GreenConnectLogo(),
          ),

          // Top items (Bán chạy, Mới nhất, Khuyến mãi, Yêu thích, Nổi bật, Hỗ trợ) - CHUNG NHÓM
          ...topItems.map(
            (item) => _buildSidebarItem(context, item, isLarge: true),
          ),

          // ✅ Address & Date Section (Hardcode)
          //_buildAddressDateSection(context),

          // Divider
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Divider(
              color: Color.fromARGB(255, 21, 67, 120),
              height: 1.2,
              thickness: 0.5,
            ),
          ),

          // Scrollable area (campaigns + categories + footer) - 🎯 Dynamic từ API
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
                      return ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const ClampingScrollPhysics(),
                        itemCount:
                            10 +
                            footerItems.length +
                            1, // 10 skeleton + divider + footer
                        itemBuilder: (context, index) {
                          if (index < 10) {
                            // Skeleton items
                            return _buildSkeletonItem();
                          } else if (index == 10) {
                            // Divider
                            return const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 4.0,
                              ),
                              child: Divider(
                                color: Color.fromARGB(255, 21, 67, 120),
                                height: 1.2,
                                thickness: 0.5,
                              ),
                            );
                          } else {
                            // Footer items
                            final footerIndex = index - 11;
                            if (footerIndex < footerItems.length) {
                              return _buildSidebarItem(
                                context,
                                footerItems[footerIndex],
                                isFooter: true,
                              );
                            }
                            return const SizedBox(height: 8);
                          }
                        },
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
                        '⚠️ [SidebarMobile] Error loading categories, using fallback',
                      );
                      categoryItems =
                          SidebarService.getScrollableCategoryItems();
                    } else {
                      // Default fallback
                      categoryItems =
                          SidebarService.getScrollableCategoryItems();
                    }

                    // Calculate total items
                    final int campaignCount = campaignItems.length;
                    final int dividerAfterCampaigns = campaignItems.isNotEmpty
                        ? 1
                        : 0;
                    final int categoryCount = categoryItems.length;
                    final int dividerAfterCategories = 1;
                    final int footerCount = footerItems.length;
                    final int totalCount =
                        campaignCount +
                        dividerAfterCampaigns +
                        categoryCount +
                        dividerAfterCategories +
                        footerCount;

                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      physics: const ClampingScrollPhysics(),
                      itemCount: totalCount,
                      itemBuilder: (context, index) {
                        // 🎯 Campaign items - chỉ 2 item đầu có NEW tag
                        if (index < campaignCount) {
                          return _buildSidebarItem(
                            context,
                            campaignItems[index],
                            isCampaign: true,
                            showNew:
                                index < 2, // Chỉ 2 campaign đầu tiên có NEW
                          );
                        }

                        // Divider after campaigns (nếu có campaigns)
                        // if (campaignItems.isNotEmpty &&
                        //     index == campaignCount) {
                        //   return const Padding(
                        //     padding: EdgeInsets.symmetric(
                        //       horizontal: 16.0,
                        //       vertical: 4.0,
                        //     ),
                        //     child: Divider(
                        //       color: Color.fromARGB(255, 21, 69, 120),
                        //       height: 1.2,
                        //       thickness: 0.5,
                        //     ),
                        //   );
                        // }

                        // Adjust index for categories
                        final categoryStartIndex =
                            campaignCount + dividerAfterCampaigns;
                        final categoryEndIndex =
                            categoryStartIndex + categoryCount;

                        if (index >= categoryStartIndex &&
                            index < categoryEndIndex) {
                          final categoryIndex = index - categoryStartIndex;
                          return _buildSidebarItem(
                            context,
                            categoryItems[categoryIndex],
                            showNew:
                                categoryIndex <
                                3, // Chỉ 3 danh mục đầu tiên có NEW
                          );
                        }

                        // Divider giữa categories và footer
                        if (index == categoryEndIndex) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 4.0,
                            ),
                            child: Divider(
                              color: Color.fromARGB(255, 21, 67, 120),
                              height: 1.2,
                              thickness: 0.5,
                            ),
                          );
                        }

                        // Footer items
                        final footerStartIndex =
                            categoryEndIndex + dividerAfterCategories;
                        final footerIndex = index - footerStartIndex;
                        if (footerIndex >= 0 &&
                            footerIndex < footerItems.length) {
                          return _buildSidebarItem(
                            context,
                            footerItems[footerIndex],
                            isFooter: true,
                          );
                        }

                        return const SizedBox(height: 8);
                      },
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

  // ✅ NEW: Address & Date Section (Hardcode)
  Widget _buildAddressDateSection(BuildContext context) {
    return Column(
      children: [
        // ✅ Địa điểm
        _buildAddressItem(context),
        // ✅ Ngày giao
        _buildDateItem(context),
      ],
    );
  }

  // ✅ Address Item - styled like sidebar items
  Widget _buildAddressItem(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AddressSelectionPopup(
                groupedAddresses: {
                  'Đông Nam Bộ': [
                    '94538 Fremont',
                    '123 Nguyễn Hữu Cảnh, Quận 1, TP.HCM',
                    '456 Lê Lợi, Quận 3, TP.HCM',
                  ],
                },
                currentAddress: _selectedAddress,
              ),
            ).then((value) {
              if (value != null) {
                setState(() {
                  _selectedAddress = value;
                });
                widget.onAddressChanged?.call(value);
              }
            });
          },
          borderRadius: BorderRadius.circular(8.0),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [
                  // Icon
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: Icon(
                      Icons.location_on_outlined,
                      color: const Color(0xFF1E1E1E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Address text
                  Expanded(
                    child: Text(
                      _formatShortAddress(_selectedAddress),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E1E),
                        height: 1.3,
                        letterSpacing: 0.15,
                        fontFamily: 'Montserrat',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Date Item - styled like sidebar items
  Widget _buildDateItem(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => DeliveryDatePicker(
                selectedDate: _selectedDate,
                onDateSelected: (selectedDate) {
                  setState(() {
                    _selectedDate = selectedDate;
                  });
                  widget.onDateChanged?.call(selectedDate);
                },
              ),
            );
          },
          borderRadius: BorderRadius.circular(8.0),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [
                  // Icon
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: Icon(
                      Icons.calendar_today,
                      color: const Color(0xFF1E1E1E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Date text
                  Expanded(
                    child: Text(
                      _getDeliveryDateDisplay(),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E1E),
                        height: 1.3,
                        letterSpacing: 0.15,
                        fontFamily: 'Montserrat',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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

        // Tạo leading widget với border tròn
        final Widget leadingWidget = item.imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                // 🎯 CachedNetworkImage cho Cloudinary URLs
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
                  errorWidget: (context, url, error) => const Icon(
                    Icons.image_not_supported_outlined,
                    size: 20,
                    color: Color(0xFF757575),
                  ),
                ),
              )
            : SizedBox(
                width: 34,
                height: 34,
                child: Icon(
                  item.icon,
                  color: isActive
                      ? const Color.fromARGB(255, 255, 255, 255)
                      : const Color(0xFF1E1E1E),
                  size: isLarge ? 24 : 22,
                ),
              );

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 10.0,
            vertical: 0,
          ), // Giảm spacing giữa items
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                // 🎯 Navigate to campaign filter page if it's a campaign item
                if (isCampaign && item.campaignSlug != null) {
                  context.go(
                    '/products/filter?slug=${Uri.encodeComponent(item.campaignSlug!)}&title=${Uri.encodeComponent(item.title)}',
                  );
                }
                // ✅ Handle navigation based on item type
                else if (item.imageUrl != null) {
                  // Category items with imageUrl - Navigate to category page
                  if (item.categoryId != null) {
                    context.go(
                      '/category?name=${Uri.encodeComponent(item.title)}&id=${item.categoryId}',
                    );
                  } else {
                    // Fallback: chỉ truyền name
                    context.go(
                      '/category?name=${Uri.encodeComponent(item.title)}',
                    );
                  }
                } else {
                  // ✅ Top items without imageUrl - Navigate to filter pages
                  switch (item.title) {
                    case 'Bán chạy':
                      context.go(
                        '/products/filter?isBestSeller=true&title=Sản phẩm bán chạy',
                      );
                      break;
                    case 'Nổi bật':
                      context.go(
                        '/products/filter?isFeatured=true&title=Sản phẩm nổi bật',
                      );
                      break;
                    case 'Mới nhất':
                      context.go(
                        '/products/filter?isNew=true&title=Sản phẩm mới nhất',
                      );
                      break;
                    case 'Khuyến mãi':
                      context.go(
                        '/products/filter?isOnSale=true&title=Sản phẩm khuyến mãi',
                      );
                      break;
                    case 'Yêu thích':
                      // ✅ Kiểm tra auth và role customer trước khi navigate đến profile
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
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color.fromARGB(255, 39, 29, 146)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 4.0, // Giảm thêm từ 6.0 → 4.0 để gần nhau hơn
                  ),
                  child: Row(
                    children: [
                      leadingWidget,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontSize: isFooter ? 13 : (isLarge ? 15.5 : 14.5),
                            fontWeight: isActive
                                ? FontWeight.w700
                                : (isLarge ? FontWeight.w700 : FontWeight.w600),
                            color: isActive
                                ? const Color.fromARGB(255, 255, 255, 255)
                                : const Color(0xFF1E1E1E),
                            height: 1.3,
                            letterSpacing: 0.15,
                            fontFamily: 'Montserrat',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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
          color: Colors.white,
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
