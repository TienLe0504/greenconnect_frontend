// lib/features/9_Navbar/navbar/widgets/search_bar_simple.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_state.dart';
import 'package:shimmer/shimmer.dart';

class SearchBarSimple extends StatefulWidget {
  final TextEditingController controller;
  final Function(String)? onSearch;

  const SearchBarSimple({super.key, required this.controller, this.onSearch});

  @override
  State<SearchBarSimple> createState() => _SearchBarSimpleState();
}

class _SearchBarSimpleState extends State<SearchBarSimple> {
  bool _isHovered = false;
  bool _isFocused = false;
  final FocusNode _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  final GlobalKey _searchBarKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    // ✅ Listen to controller changes to update button state
    widget.controller.addListener(_handleControllerChange);

    // 🔍 Load search history khi widget khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchHistoryCubit>().loadRecentSearches();
    });
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    widget.controller.removeListener(_handleControllerChange);
    _focusNode.dispose();
    _overlayEntry?.remove();
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (_isFocused) {
        // ✅ Load search history khi focus (để có dữ liệu mới nhất)
        context.read<SearchHistoryCubit>().loadRecentSearches();

        // ✅ CHỈ MỞ dropdown khi có focus
        _showOverlay();
      }
      // ✅ KHÔNG đóng dropdown khi mất focus - để GestureDetector nền xử lý
    });
  }

  // ✅ Rebuild when controller text changes
  void _handleControllerChange() {
    setState(() {});
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;

    final RenderBox renderBox =
        _searchBarKey.currentContext!.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          // ✅ Click bên ngoài dropdown → Tắt dropdown
          _hideOverlay();
          _focusNode.unfocus();
        },
        child: Stack(
          children: [
            Positioned(
              top: offset.dy + 40,
              left: offset.dx,
              width: renderBox.size.width,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  // ✅ Ngăn chặn event propagation - Click vào dropdown không làm gì
                },
                child: Material(
                  elevation: 8,
                  color: Colors.transparent,
                  child: BlocBuilder<SearchHistoryCubit, SearchHistoryState>(
                    builder: (context, state) {
                      // ✅ LUÔN hiển thị dropdown khi focus, nội dung thay đổi theo state
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: const Border(
                            left: BorderSide(
                              color: Color.fromARGB(255, 39, 29, 146),
                              width: 1.5,
                            ),
                            right: BorderSide(
                              color: Color.fromARGB(255, 39, 29, 146),
                              width: 1.5,
                            ),
                            bottom: BorderSide(
                              color: Color.fromARGB(255, 39, 29, 146),
                              width: 1.5,
                            ),
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Header
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Lịch sử tìm kiếm',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                  if (state is SearchHistoryLoaded &&
                                      state.searches.isNotEmpty)
                                    InkWell(
                                      onTap: () => _clearAllHistory(context),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        child: Icon(
                                          Icons.delete_outline,
                                          size: 16,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Content based on state
                            if (state is SearchHistoryLoading)
                              _buildLoadingSkeleton()
                            else if (state is SearchHistoryLoaded) ...[
                              if (state.searches.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    'Chưa có lịch sử tìm kiếm',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: state.searches.map((search) {
                                    return _buildHistoryChip(
                                      context,
                                      search.searchKeyword,
                                      search.id,
                                    );
                                  }).toList(),
                                ),
                            ] else if (state is SearchHistoryError)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  'Không thể tải lịch sử',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  // 🔍 Skeleton Loading
  Widget _buildLoadingSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(3, (index) {
          return Container(
            width: 80 + (index * 20.0),
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          );
        }),
      ),
    );
  }

  // ✅ Build History Chip
  Widget _buildHistoryChip(BuildContext context, String keyword, String id) {
    // Truncate nếu quá dài
    final displayText = keyword.length > 20
        ? '${keyword.substring(0, 20)}...'
        : keyword;

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 0.5),
      ),
      child: InkWell(
        onTap: () {
          // ✅ Chọn item → Tìm kiếm
          _selectHistoryItem(keyword);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                displayText,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  // ✅ Xóa item - KHÔNG tắt dropdown
                  _deleteHistoryItem(context, id);
                },
                child: Icon(Icons.close, size: 14, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _hideOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      // ✅ Rebuild để cập nhật border về bình thường
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _deleteHistoryItem(BuildContext context, String id) {
    context.read<SearchHistoryCubit>().deleteSearchHistory(id);
    // ✅ CHỈ xóa item - KHÔNG động gì đến Overlay
  }

  void _clearAllHistory(BuildContext context) {
    context.read<SearchHistoryCubit>().deleteAllSearchHistory();
    // ✅ CHỈ xóa tất cả - KHÔNG động gì đến Overlay
  }

  void _selectHistoryItem(String keyword) {
    widget.controller.text = keyword;
    widget.onSearch?.call(keyword);

    // ✅ Thực hiện tìm kiếm → Đóng dropdown
    _performSearch();
  }

  // ✅ Helper method to perform search
  void _performSearch() {
    final query = widget.controller.text.trim();
    if (query.isEmpty) return;

    // ✅ Nhấn Enter/Search → Tắt dropdown ngay lập tức
    _hideOverlay();
    _focusNode.unfocus();

    // 💾 Save lịch sử tìm kiếm
    context.read<SearchHistoryCubit>().saveSearchHistory(query);

    // 🔍 Gọi callback tìm kiếm
    widget.onSearch?.call(query);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Check if search should be disabled (only when empty)
    final isSearchDisabled = widget.controller.text.trim().isEmpty;

    // ✅ Hiển thị dropdown border CHỈ KHI dropdown thực sự hiển thị
    final showDropdownBorder = _overlayEntry != null;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        key: _searchBarKey,
        height: 40,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 255, 255, 255),
          // ✅ Chỉ bo tròn góc TRÊN khi có dropdown
          borderRadius: showDropdownBorder
              ? const BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                )
              : BorderRadius.circular(20.0),
          // ✅ Khi có dropdown: bỏ border-bottom
          border: showDropdownBorder
              ? const Border(
                  top: BorderSide(
                    color: Color.fromARGB(255, 39, 29, 146),
                    width: 1.5,
                  ),
                  left: BorderSide(
                    color: Color.fromARGB(255, 39, 29, 146),
                    width: 1.5,
                  ),
                  right: BorderSide(
                    color: Color.fromARGB(255, 39, 29, 146),
                    width: 1.5,
                  ),
                )
              : Border.all(
                  color: _isHovered || _isFocused
                      ? const Color.fromARGB(255, 39, 29, 146)
                      : const Color.fromARGB(255, 228, 228, 228),
                  width: 1.5,
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                textAlignVertical: TextAlignVertical.center,
                // ✅ Add Enter key support
                onSubmitted: (_) => _performSearch(),
                decoration: const InputDecoration(
                  hintText: "Tìm kiếm một hàng bạn muốn",
                  hintStyle: TextStyle(
                    color: Color(0xFF757575),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(2.0),
              child: InkWell(
                // ✅ Only disable tap when empty
                onTap: isSearchDisabled ? null : _performSearch,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 39, 29, 146),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
