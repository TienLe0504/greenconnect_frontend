// lib/features/11_footer/Footer.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_model.dart';
import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';

class Footer extends StatefulWidget {
  const Footer({Key? key}) : super(key: key);

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    // Load footer data sau khi widget đã build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FooterCubit>().loadFooter(includeInactive: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FooterCubit, FooterState>(
      builder: (context, state) {
        // Skeleton loading chỉ hiển thị lần đầu tiên khi chưa có data
        final showSkeleton =
            _isFirstLoad &&
            (state is FooterLoading ||
                (state is FooterLoaded &&
                    state.isFromCache &&
                    state.footerData.sections.isEmpty));

        if (showSkeleton) {
          return _buildSkeletonFooter(context);
        }

        // Khi đã có data
        if (state is FooterLoaded) {
          _isFirstLoad = false;
          final sections = state.footerData.sections;

          return _buildFooterContent(context, sections);
        }

        // Fallback - không nên xảy ra
        return _buildFooterContent(context, []);
      },
    );
  }

  Widget _buildFooterContent(
    BuildContext context,
    List<FooterSectionModel> sections,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final isTablet =
            constraints.maxWidth >= 720 && constraints.maxWidth < 1024;

        // Sắp xếp sections theo sortOrder
        final sortedSections = List<FooterSectionModel>.from(sections)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isDesktop ? 40.0 : 24.0,
              horizontal: 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isDesktop || isTablet
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: sortedSections
                              .map(
                                (section) =>
                                    Flexible(child: _buildSection(section)),
                              )
                              .toList(),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: sortedSections.map((section) {
                            return Column(
                              children: [
                                _buildSection(section),
                                if (section != sortedSections.last)
                                  const SizedBox(height: 24),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '© 2025 Green Connect. All rights reserved.',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonFooter(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final isTablet =
            constraints.maxWidth >= 720 && constraints.maxWidth < 1024;

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isDesktop ? 40.0 : 24.0,
              horizontal: 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isDesktop || isTablet
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(
                            4,
                            (index) => Flexible(child: _buildSkeletonColumn()),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(4, (index) {
                            return Column(
                              children: [
                                _buildSkeletonColumn(),
                                if (index < 3) const SizedBox(height: 24),
                              ],
                            );
                          }),
                        ),
                      ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '© 2025 Green Connect. All rights reserved.',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonColumn() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 100,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(3, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Container(
                width: 120,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSection(FooterSectionModel section) {
    // Tách social icons và các links khác
    final socialLinks = section.links
        .where(
          (link) =>
              link.iconKey == FooterIconKey.facebook ||
              link.iconKey == FooterIconKey.instagram ||
              link.iconKey == FooterIconKey.twitter,
        )
        .toList();

    final otherLinks = section.links
        .where(
          (link) =>
              link.iconKey != FooterIconKey.facebook &&
              link.iconKey != FooterIconKey.instagram &&
              link.iconKey != FooterIconKey.twitter,
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.name.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 63, 63, 63),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 16),
        // Hiển thị các links thường trước
        ...otherLinks.map((link) => _buildLinkItem(link)).toList(),
        // Nếu có social icons, hiển thị chúng nằm ngang
        if (socialLinks.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: socialLinks.map((link) {
              final iconData = _getIconForKey(link.iconKey);
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: _buildSocialIcon(iconData, link.value),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildLinkItem(FooterLinkModel link) {
    final iconData = _getIconForKey(link.iconKey);

    // Download button
    if (link.iconKey == FooterIconKey.download) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: _buildAppDownloadButton(iconData, 'Google Play', link.value),
      );
    }

    // Text links (PHONE, EMAIL, ADDRESS)
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: _buildContactText(link.value, iconData),
    );
  }

  IconData _getIconForKey(FooterIconKey iconKey) {
    switch (iconKey) {
      case FooterIconKey.facebook:
        return FontAwesomeIcons.facebook;
      case FooterIconKey.instagram:
        return FontAwesomeIcons.instagram;
      case FooterIconKey.twitter:
        return FontAwesomeIcons.twitter;
      case FooterIconKey.phone:
        return FontAwesomeIcons.phone;
      case FooterIconKey.email:
        return FontAwesomeIcons.envelope;
      case FooterIconKey.address:
        return FontAwesomeIcons.mapMarkerAlt;
      case FooterIconKey.download:
        return FontAwesomeIcons.android;
    }
  }

  Widget _buildContactText(String text, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(icon, size: 14, color: const Color(0xFF9E9E9E)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 13,
              fontWeight: FontWeight.w500, // ✅ Medium
              color: Color(0xFF9E9E9E),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String url) {
    return _HoverableSocialIcon(icon: icon, onTap: () => _handleLinkTap(url));
  }

  Widget _buildAppDownloadButton(IconData icon, String platform, String url) {
    return _HoverableAppButton(
      icon: icon,
      platform: platform,
      onTap: () => _handleLinkTap(url),
    );
  }

  void _handleLinkTap(String url) async {
    final uri = Uri.parse(url);
    if (url.startsWith('http')) {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } else {
      debugPrint('Navigate to internal route: $url');
    }
  }
}

// Hoverable Text Link Widget (✅ Dùng chung style với contact text)
class _HoverableTextLink extends StatefulWidget {
  final String title;
  final VoidCallback onTap;

  const _HoverableTextLink({required this.title, required this.onTap});

  @override
  State<_HoverableTextLink> createState() => _HoverableTextLinkState();
}

class _HoverableTextLinkState extends State<_HoverableTextLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 13,
                  fontWeight: FontWeight.w500, // ✅ Medium (giống contact text)
                  color: _isHovered
                      ? Colors
                            .black // ✅ Đen khi hover
                      : const Color(0xFF9E9E9E), // ✅ Xám bình thường
                ),
              ),
              // ✅ Hiệu ứng underline khi hover
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 1,
                width: _isHovered ? _getTextWidth(widget.title) : 0,
                color: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getTextWidth(String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 13,
          fontWeight: FontWeight.w500, // ✅ Medium
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.width;
  }
}

// Hoverable Social Icon Widget (✅ Viền xám ban đầu, hover lên đen hơn)
class _HoverableSocialIcon extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HoverableSocialIcon({required this.icon, required this.onTap});

  @override
  State<_HoverableSocialIcon> createState() => _HoverableSocialIconState();
}

class _HoverableSocialIconState extends State<_HoverableSocialIcon> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF424242) // ✅ Viền đen khi hover
                  : const Color(0xFFE0E0E0), // ✅ Viền xám ban đầu
              width: 1.5,
            ),
            color: Colors.transparent, // ✅ Nền trong suốt
          ),
          child: FaIcon(
            widget.icon,
            size: 20,
            color: _isHovered
                ? const Color(0xFF424242) // ✅ Icon đen khi hover
                : const Color(0xFF9E9E9E), // ✅ Icon xám ban đầu
          ),
        ),
      ),
    );
  }
}

// Hoverable App Download Button Widget
class _HoverableAppButton extends StatefulWidget {
  final IconData icon;
  final String platform;
  final VoidCallback onTap;

  const _HoverableAppButton({
    required this.icon,
    required this.platform,
    required this.onTap,
  });

  @override
  State<_HoverableAppButton> createState() => _HoverableAppButtonState();
}

class _HoverableAppButtonState extends State<_HoverableAppButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleHover(bool hover) {
    setState(() {
      _isHovered = hover;
    });
    if (hover) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isHovered
                    ? const Color(0xFF757575) // Border đậm hơn khi hover
                    : const Color(0xFFE0E0E0),
                width: 1.5,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(widget.icon, size: 24, color: const Color(0xFF424242)),
                const SizedBox(width: 12),
                Text(
                  widget.platform,
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 13,
                    color: Color(0xFF424242),
                    fontWeight: FontWeight.w500, // ✅ Medium
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
