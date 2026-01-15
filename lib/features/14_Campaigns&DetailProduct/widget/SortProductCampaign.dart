// lib/features/14_Campaigns&DetailProduct/widget/SortProductCampaign.dart
// ✅ Clone from SortProductCategories.dart

import 'package:flutter/material.dart';

enum SortOptionCampaign {
  priceAsc,
  priceDesc,
  nameAsc,
  nameDesc,
  newest,
  oldest,
  ratingHigh,
  ratingLow,
}

class SortProductCampaign extends StatefulWidget {
  final Function(SortOptionCampaign)? onSortChanged;
  final SortOptionCampaign currentSort;

  const SortProductCampaign({
    Key? key,
    this.onSortChanged,
    this.currentSort = SortOptionCampaign.newest,
  }) : super(key: key);

  @override
  State<SortProductCampaign> createState() => _SortProductCampaignState();
}

class _SortProductCampaignState extends State<SortProductCampaign> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isHoveringButton = false;
  bool _isHoveringPopup = false;

  String _getSortLabel(SortOptionCampaign option) {
    switch (option) {
      case SortOptionCampaign.priceAsc:
        return 'Giá: Thấp đến Cao';
      case SortOptionCampaign.priceDesc:
        return 'Giá: Cao đến Thấp';
      case SortOptionCampaign.nameAsc:
        return 'Tên: A đến Z';
      case SortOptionCampaign.nameDesc:
        return 'Tên: Z đến A';
      case SortOptionCampaign.newest:
        return 'Mới nhất';
      case SortOptionCampaign.oldest:
        return 'Cũ nhất';
      case SortOptionCampaign.ratingHigh:
        return 'Đánh giá: Cao đến Thấp';
      case SortOptionCampaign.ratingLow:
        return 'Đánh giá: Thấp đến Cao';
    }
  }

  IconData _getSortIcon(SortOptionCampaign option) {
    switch (option) {
      case SortOptionCampaign.priceAsc:
      case SortOptionCampaign.nameAsc:
      case SortOptionCampaign.ratingLow:
        return Icons.arrow_upward;
      case SortOptionCampaign.priceDesc:
      case SortOptionCampaign.nameDesc:
      case SortOptionCampaign.ratingHigh:
        return Icons.arrow_downward;
      case SortOptionCampaign.newest:
        return Icons.arrow_downward;
      case SortOptionCampaign.oldest:
        return Icons.arrow_upward;
    }
  }

  double _getTextWidth(String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.width;
  }

  void _showSortMenu() {
    if (_overlayEntry != null) return;
    if (!mounted) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => _SortMenuOverlay(
        layerLink: _layerLink,
        offset: Offset(0, size.height + 4),
        currentSort: widget.currentSort,
        onSortSelected: (option) {
          widget.onSortChanged?.call(option);
          _hideSortMenu();
        },
        onHoverPopup: (isHovering) {
          _isHoveringPopup = isHovering;
          if (!isHovering) {
            Future.delayed(const Duration(milliseconds: 100), () {
              if (!_isHoveringButton && !_isHoveringPopup) {
                _hideSortMenu();
              }
            });
          }
        },
        onDismiss: _hideSortMenu,
        getSortLabel: _getSortLabel,
        getSortIcon: _getSortIcon,
        getTextWidth: _getTextWidth,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideSortMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isHoveringButton = false;
    _isHoveringPopup = false;
  }

  @override
  void dispose() {
    _hideSortMenu();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        onEnter: (_) {
          _isHoveringButton = true;
          _showSortMenu();
        },
        onExit: (_) {
          _isHoveringButton = false;
          // Delay nhỏ để kiểm tra nếu không hover popup thì ẩn
          Future.delayed(const Duration(milliseconds: 100), () {
            if (!_isHoveringButton && !_isHoveringPopup) {
              _hideSortMenu();
            }
          });
        },
        child: InkWell(
          onTap: _showSortMenu,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort, size: 20, color: Colors.grey.shade700),
                const SizedBox(width: 8),
                Text(
                  _getSortLabel(widget.currentSort),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_drop_down,
                  size: 20,
                  color: Colors.grey.shade700,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortMenuOverlay extends StatefulWidget {
  final LayerLink layerLink;
  final Offset offset;
  final SortOptionCampaign currentSort;
  final Function(SortOptionCampaign) onSortSelected;
  final Function(bool) onHoverPopup;
  final VoidCallback onDismiss;
  final String Function(SortOptionCampaign) getSortLabel;
  final IconData Function(SortOptionCampaign) getSortIcon;
  final double Function(String) getTextWidth;

  const _SortMenuOverlay({
    required this.layerLink,
    required this.offset,
    required this.currentSort,
    required this.onSortSelected,
    required this.onHoverPopup,
    required this.onDismiss,
    required this.getSortLabel,
    required this.getSortIcon,
    required this.getTextWidth,
  });

  @override
  State<_SortMenuOverlay> createState() => _SortMenuOverlayState();
}

class _SortMenuOverlayState extends State<_SortMenuOverlay> {
  SortOptionCampaign? _hoveredOption;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: widget.onDismiss,
            behavior: HitTestBehavior.translucent,
          ),
        ),
        Positioned(
          width: 250,
          child: CompositedTransformFollower(
            link: widget.layerLink,
            showWhenUnlinked: false,
            offset: widget.offset,
            child: MouseRegion(
              onEnter: (_) => widget.onHoverPopup(true),
              onExit: (_) => widget.onHoverPopup(false),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: SortOptionCampaign.values.map((option) {
                      return MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            _hoveredOption = option;
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            _hoveredOption = null;
                          });
                        },
                        child: InkWell(
                          onTap: () => widget.onSortSelected(option),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: widget.currentSort == option
                                  ? Colors.blue.shade50
                                  : (_hoveredOption == option
                                        ? const Color.fromARGB(
                                            255,
                                            255,
                                            255,
                                            255,
                                          )
                                        : Colors.transparent),
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey.shade200,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      widget.getSortIcon(option),
                                      size: 18,
                                      color: Colors.black,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        widget.getSortLabel(option),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    if (widget.currentSort == option)
                                      const Icon(
                                        Icons.check,
                                        size: 18,
                                        color: Colors.blue,
                                      ),
                                  ],
                                ),
                                // Gạch chân hiện ngay khi hover (không đẩy layout)
                                Container(
                                  height: 1.3,
                                  margin: const EdgeInsets.only(
                                    left: 30,
                                    top: 4,
                                  ),
                                  child:
                                      widget.currentSort != option &&
                                          _hoveredOption == option
                                      ? Container(
                                          height: 1.3,
                                          width: widget.getTextWidth(
                                            widget.getSortLabel(option),
                                          ),
                                          decoration: const BoxDecoration(
                                            color: Color.fromARGB(
                                              255,
                                              84,
                                              84,
                                              84,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
