import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_state.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_service.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_item_model.dart';

// Class helper để cho phép kéo bằng chuột
class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

class CategoryBar extends StatefulWidget {
  final ScrollController scrollController;
  final bool enableMouseDrag;
  final double height;

  const CategoryBar({
    Key? key,
    required this.scrollController,
    this.enableMouseDrag = false,
    this.height = 35,
  }) : super(key: key);

  @override
  State<CategoryBar> createState() => _CategoryBarState();
}

class _CategoryBarState extends State<CategoryBar> {
  bool _isHoveredOnBar = false;

  void _scroll(double offset) {
    widget.scrollController.animateTo(
      widget.scrollController.offset + offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Load cả campaigns và categories giống sidebar
    return BlocBuilder<CampaignsCubit, CampaignsState>(
      builder: (context, campaignState) {
        return BlocBuilder<SidebarCategoriesCubit, SidebarCategoriesState>(
          builder: (context, categoriesState) {
            // ✅ Combine campaigns + categories
            List<SidebarItemModel> allItems = [];

            // 1. Thêm campaigns trước (nếu có)
            if (campaignState is BannerCampaignsLoaded) {
              final campaigns = SidebarService.convertCampaignsToSidebarItems(
                campaignState.campaigns,
              );
              allItems.addAll(campaigns);
            }

            // 2. Thêm categories sau
            if (categoriesState is SidebarCategoriesLoaded) {
              final categories = SidebarService.convertCategoriesToSidebarItems(
                categoriesState.categories,
              );
              allItems.addAll(categories);
            }

            // ✅ Nếu không có data, hiển thị thanh trống
            if (allItems.isEmpty) {
              return Container(height: widget.height, color: Colors.white);
            }

            Widget listView = ListView.builder(
              controller: widget.scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              itemCount: allItems.length,
              itemBuilder: (context, index) {
                final item = allItems[index];
                final bool isCampaign = item.campaignSlug != null;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.0),
                  child: Center(
                    child: TextButton(
                      onPressed: () {
                        if (isCampaign) {
                          // Navigate to campaign filter page
                          context.go(
                            '/products/filter?slug=${Uri.encodeComponent(item.campaignSlug!)}&title=${Uri.encodeComponent(item.title)}',
                          );
                        } else if (item.categoryId != null) {
                          // Navigate to category page
                          context.go(
                            '/category?name=${Uri.encodeComponent(item.title)}&id=${item.categoryId}',
                          );
                        }
                      },
                      style:
                          TextButton.styleFrom(
                            foregroundColor: Colors.grey.shade700,
                            backgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 0,
                            ),
                          ).copyWith(
                            backgroundColor:
                                MaterialStateProperty.resolveWith<Color?>((
                                  Set<MaterialState> states,
                                ) {
                                  if (states.contains(MaterialState.hovered)) {
                                    return Colors.grey.shade200;
                                  }
                                  return Colors.transparent;
                                }),
                            overlayColor: MaterialStateProperty.all(
                              Colors.transparent,
                            ),
                          ),
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                );
              },
            );

            return Container(
              height: widget.height,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade300, width: 1.0),
                ),
              ),
              child: MouseRegion(
                onEnter: (_) => setState(() => _isHoveredOnBar = true),
                onExit: (_) => setState(() => _isHoveredOnBar = false),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    widget.enableMouseDrag
                        ? ScrollConfiguration(
                            behavior: MyCustomScrollBehavior(),
                            child: listView,
                          )
                        : listView,
                    AnimatedOpacity(
                      opacity: _isHoveredOnBar ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _buildScrollButton(
                          icon: Icons.arrow_back_ios_new,
                          onPressed: () => _scroll(-200),
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: _isHoveredOnBar ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _buildScrollButton(
                          icon: Icons.arrow_forward_ios,
                          onPressed: () => _scroll(200),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildScrollButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 16),
        onPressed: onPressed,
        color: Colors.grey.shade800,
        splashRadius: 20,
        constraints: const BoxConstraints(),
      ),
    );
  }
}
