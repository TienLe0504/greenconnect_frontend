import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_state.dart';
import 'package:shimmer/shimmer.dart';

class SearchBarWithHistory extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSearch;

  const SearchBarWithHistory({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  @override
  State<SearchBarWithHistory> createState() => _SearchBarWithHistoryState();
}

class _SearchBarWithHistoryState extends State<SearchBarWithHistory> {
  final FocusNode _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink(); // Dùng để liên kết vị trí

  final List<Map<String, dynamic>> _popularSearches = [
    {'text': 'nước mắm', 'icon': Icons.local_fire_department_rounded},
    {'text': 'rau', 'icon': Icons.grass_rounded},
    {'text': 'bánh tráng', 'icon': Icons.local_fire_department_rounded},
    {'text': 'gạo'},
    {'text': 'chôm chôm'},
    {'text': 'gà'},
    {'text': 'cá'},
    {'text': 'sầu riêng'},
    {'text': 'tôm'},
    {'text': 'giá'},
  ];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);

    // 🔍 Load search history khi widget khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchHistoryCubit>().loadRecentSearches();
    });
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _removeOverlay(); // Đảm bảo overlay được xóa khi widget bị hủy
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      // ✅ Load search history khi focus (để có dữ liệu mới nhất)
      context.read<SearchHistoryCubit>().loadRecentSearches();

      // ✅ CHỈ MỞ dropdown khi có focus
      _showOverlay();
    }
    // ✅ KHÔNG đóng dropdown khi mất focus - để GestureDetector nền xử lý
  }

  // ✅ TẠO VÀ HIỂN THỊ OVERLAY
  void _showOverlay() {
    if (_overlayEntry != null) return;

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          // ✅ Click bên ngoài dropdown → Tắt dropdown
          _removeOverlay();
          _focusNode.unfocus();
        },
        child: Stack(
          children: [
            Positioned(
              width: _layerLink.leaderSize?.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0, 8),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    // ✅ Ngăn chặn event propagation - Click vào dropdown không làm gì
                  },
                  child: _buildDropdownContent(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    overlay.insert(_overlayEntry!);
  }

  // ✅ XÓA OVERLAY
  void _removeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      // ✅ Rebuild để cập nhật border về bình thường
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _submitSearch(String query) {
    if (query.isNotEmpty) {
      // 💾 Save search history
      context.read<SearchHistoryCubit>().saveSearchHistory(query);

      widget.onSearch(query);

      // ✅ KHÔNG tắt dropdown ở đây - để caller tự quản lý
    }
  }

  // ✅ Submit search từ Enter hoặc Button - Tắt dropdown ngay
  void _submitSearchAndClose(String query) {
    _submitSearch(query);
    // ✅ Tắt dropdown ngay
    _removeOverlay();
    _focusNode.unfocus();
  }

  // ✅ Xóa 1 lịch sử tìm kiếm - CHỈ gọi Cubit
  void _removeFromHistory(String historyId) {
    context.read<SearchHistoryCubit>().deleteSearchHistory(historyId);
    // ✅ CHỈ xóa item - KHÔNG động gì đến Overlay
  }

  // ✅ Xóa tất cả lịch sử tìm kiếm - CHỈ gọi Cubit
  void _clearAllHistory() {
    context.read<SearchHistoryCubit>().deleteAllSearchHistory();
    // ✅ CHỈ xóa tất cả - KHÔNG động gì đến Overlay
  }

  @override
  Widget build(BuildContext context) {
    // ✅ CompositedTransformTarget: Đánh dấu vị trí cho dropdown bám theo
    return CompositedTransformTarget(
      link: _layerLink,
      child: _buildSearchBar(),
    );
  }

  // Widget cho thanh tìm kiếm (không thay đổi nhiều)
  Widget _buildSearchBar() {
    // ✅ Hiển thị dropdown border CHỈ KHI dropdown thực sự hiển thị
    bool isDropdownVisible = _overlayEntry != null;

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        // ✅ Chỉ bo tròn góc TRÊN khi có dropdown
        borderRadius: isDropdownVisible
            ? const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              )
            : BorderRadius.circular(24),
        // ✅ Khi có dropdown: bỏ border-bottom, khi không có: border đầy đủ
        border: isDropdownVisible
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
                color: const Color.fromARGB(255, 39, 29, 146),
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
              decoration: const InputDecoration(
                hintText: "Tìm kiếm một hàng bạn muốn",
                hintStyle: TextStyle(
                  color: Color(0xFF757575),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 20),
                isDense: true,
              ),
              onSubmitted: _submitSearchAndClose, // ✅ Enter → Tắt dropdown
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(2.0),
            child: InkWell(
              onTap: () => _submitSearchAndClose(
                widget.controller.text.trim(),
              ), // ✅ Button → Tắt dropdown
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 39, 29, 146),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.search, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Widget cho toàn bộ nội dung dropdown (giờ nằm trong Overlay)
  Widget _buildDropdownContent() {
    return Material(
      color: Colors.white,
      elevation: 4.0,
      shadowColor: Colors.black.withOpacity(0.1),
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          border: Border.all(
            color: const Color.fromARGB(255, 39, 29, 146),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: BlocBuilder<SearchHistoryCubit, SearchHistoryState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔍 History Section
                _buildHistorySection(state),
                const SizedBox(height: 16),
                // 🔥 Popular Searches Section
                _buildPopularSearchesSection(),
              ],
            );
          },
        ),
      ),
    );
  }

  // ✅ Build History Section với Cubit State
  Widget _buildHistorySection(SearchHistoryState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Lịch sử tìm kiếm',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
                fontFamily: 'Montserrat',
              ),
            ),
            if (state is SearchHistoryLoaded && state.searches.isNotEmpty)
              IconButton(
                onPressed: _clearAllHistory,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.black87,
                  size: 22,
                ),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
          ],
        ),
        const SizedBox(height: 12),

        // 🔍 Loading Skeleton
        if (state is SearchHistoryLoading) _buildLoadingSkeleton(),

        // ✅ Loaded - Hiển thị history
        if (state is SearchHistoryLoaded) ...[
          if (state.searches.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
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
              spacing: 8.0,
              runSpacing: 8.0,
              children: state.searches
                  .map(
                    (search) =>
                        _buildHistoryChip(search.searchKeyword, search.id),
                  )
                  .toList(),
            ),
        ],

        // ❌ Error - Fallback
        if (state is SearchHistoryError)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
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
    );
  }

  // 🔍 Skeleton Loading (3 chips xám)
  Widget _buildLoadingSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        children: List.generate(3, (index) {
          return Container(
            width: 80 + (index * 20.0),
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPopularSearchesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Những tìm kiếm phổ biến',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: _popularSearches
              .map((item) => _buildPopularChip(item))
              .toList(),
        ),
      ],
    );
  }

  // ✅ Build History Chip với ID để xóa
  Widget _buildHistoryChip(String text, String id) {
    // ✅ Truncate text nếu quá dài (4 chữ trở lên)
    final displayText = text.length > 20 ? '${text.substring(0, 20)}...' : text;

    return Material(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          // ✅ Chọn item → Set text và thực hiện tìm kiếm
          widget.controller.text = text;

          // ✅ Thực hiện tìm kiếm → Đóng dropdown
          _submitSearchAndClose(text);
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                displayText,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  // ✅ Xóa item - KHÔNG tắt dropdown
                  _removeFromHistory(id);
                },
                borderRadius: BorderRadius.circular(12),
                child: const Icon(Icons.close, size: 18, color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularChip(Map<String, dynamic> item) {
    return Material(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          // ✅ Click popular → Set text và thực hiện tìm kiếm
          widget.controller.text = item['text'];

          // ✅ Thực hiện tìm kiếm → Đóng dropdown
          _submitSearchAndClose(item['text']);
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item['icon'] != null) ...[
                Icon(item['icon'], size: 16, color: Colors.redAccent),
                const SizedBox(width: 6),
              ],
              Text(
                item['text'],
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
