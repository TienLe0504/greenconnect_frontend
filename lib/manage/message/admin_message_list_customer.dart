import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/conversation_list_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/conversation_list_state.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/conversation_model.dart';

class AdminMessageListCustomer extends StatefulWidget {
  final String? selectedCustomerId;
  final Function(String? customerId, String customerName) onCustomerSelected;
  final VoidCallback onNoCustomers;
  final Function(String firstCustomerId, String firstCustomerName)
  onCustomersAvailable;

  const AdminMessageListCustomer({
    Key? key,
    this.selectedCustomerId,
    required this.onCustomerSelected,
    required this.onNoCustomers,
    required this.onCustomersAvailable,
  }) : super(key: key);

  @override
  State<AdminMessageListCustomer> createState() =>
      _AdminMessageListCustomerState();
}

class _AdminMessageListCustomerState extends State<AdminMessageListCustomer> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _hasNotifiedParent = false;
  String? _userRole; // Lưu role để dùng cho refresh/reload

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // ✅ Tải danh sách conversations với role tự động detect
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConversationsWithRole();
    });
  }

  /// 🔍 Tự động detect role và load conversations
  /// ⭐ KHÔNG gọi initializeGlobalListeners nữa (đã được gọi ở main_web.dart)
  /// ⭐ SILENT REFRESH: Nếu đã có dữ liệu, chỉ refresh ngầm không hiện loading
  Future<void> _loadConversationsWithRole() async {
    final authState = context.read<AuthCubit>().state;

    if (authState is! AuthAuthenticated) {
      print('⚠️ [AdminMessageListCustomer] User not authenticated');
      return;
    }

    final user = authState.user;
    final primaryRole = user.primaryRole.toUpperCase();
    final userRoles = user.roles.map((r) => r.toUpperCase()).toList();

    print('🔍 [AdminMessageListCustomer] User roles: $userRoles');
    print('🔍 [AdminMessageListCustomer] Primary role: $primaryRole');

    // ✅ Kiểm tra xem user có role ADMIN hoặc CUSTOMER_SUPPORT không
    // (Ưu tiên primaryRole, fallback sang roles array)
    String? effectiveRole;
    if (primaryRole == 'ADMIN' || primaryRole == 'CUSTOMER_SUPPORT') {
      effectiveRole = primaryRole;
    } else if (userRoles.contains('ADMIN')) {
      effectiveRole = 'ADMIN';
    } else if (userRoles.contains('CUSTOMER_SUPPORT')) {
      effectiveRole = 'CUSTOMER_SUPPORT';
    }

    if (effectiveRole != null) {
      _userRole = effectiveRole; // Lưu lại để dùng cho refresh

      final cubit = context.read<ConversationListCubit>();

      // ⭐ KIỂM TRA: Nếu state đã có dữ liệu → chỉ refresh ngầm
      // Điều này xảy ra khi user quay lại trang tin nhắn từ trang khác
      // ConversationListCubit (global) đã có dữ liệu được cập nhật realtime
      if (cubit.state is ConversationListLoaded) {
        final loadedState = cubit.state as ConversationListLoaded;
        print(
          '♻️ [AdminMessageListCustomer] UI Re-entered: Using existing state (${loadedState.conversations.length} conversations)',
        );
        print('   → ConversationListCubit đã có dữ liệu đồng bộ từ WebSocket');

        // ⭐ AUTO-SELECT: Khi quay lại trang, notify parent về conversations
        // BlocConsumer.listener không được trigger vì state không thay đổi
        // Nên phải notify thủ công ở đây
        if (loadedState.conversations.isNotEmpty && !_hasNotifiedParent) {
          // ⭐ Nếu đã có selectedCustomerId từ parent → giữ nguyên selection
          // ⭐ Nếu chưa có → chọn conversation đầu tiên
          if (widget.selectedCustomerId != null) {
            // Tìm conversation đã chọn trước đó
            final selectedConv = loadedState.conversations.firstWhere(
              (c) => c.conversationId == widget.selectedCustomerId,
              orElse: () => loadedState.conversations.first,
            );
            print(
              '   → Restoring selected: ${selectedConv.conversationId} (${selectedConv.customer.name})',
            );
            widget.onCustomersAvailable(
              selectedConv.conversationId,
              selectedConv.customer.name,
            );
          } else {
            // Chọn conversation đầu tiên
            final firstConv = loadedState.conversations.first;
            print(
              '   → Auto-selecting first: ${firstConv.conversationId} (${firstConv.customer.name})',
            );
            widget.onCustomersAvailable(
              firstConv.conversationId,
              firstConv.customer.name,
            );
          }
          _hasNotifiedParent = true;
        } else if (loadedState.conversations.isEmpty) {
          widget.onNoCustomers();
          _hasNotifiedParent = true;
        }

        // ⭐ KHÔNG cần gọi refresh() vì dữ liệu đã được cập nhật realtime
        // Chỉ cần để UI rebuild với state hiện tại
        // Nếu muốn refresh từ server, bỏ comment dòng dưới:
        // cubit.refresh();
      } else {
        // ⭐ State chưa có dữ liệu → Load lần đầu
        print(
          '✅ [AdminMessageListCustomer] First load for role: $effectiveRole',
        );
        cubit.loadConversations(userRole: effectiveRole);
      }
    } else {
      print(
        '❌ [AdminMessageListCustomer] User does not have ADMIN or CUSTOMER_SUPPORT role',
      );
      print('   Available roles: $userRoles');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      final cubit = context.read<ConversationListCubit>();
      final state = cubit.state;

      if (state is ConversationListLoaded &&
          state.hasMoreData &&
          !state.isLoadingMore) {
        cubit.loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConversationListCubit, ConversationListState>(
      listener: (context, state) {
        // ✅ Tự động select customer đầu tiên khi load xong
        if (state is ConversationListLoaded && !_hasNotifiedParent) {
          if (state.conversations.isEmpty) {
            widget.onNoCustomers();
          } else {
            final firstConv = state.conversations.first;
            widget.onCustomersAvailable(
              firstConv.conversationId,
              firstConv.customer.name,
            );
          }
          _hasNotifiedParent = true;
        }
      },
      builder: (context, state) {
        if (state is ConversationListLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0D58A2)),
          );
        }

        if (state is ConversationListError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  'Lỗi: ${state.message}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    if (_userRole != null) {
                      context.read<ConversationListCubit>().loadConversations(
                        userRole: _userRole!,
                      );
                    } else {
                      _loadConversationsWithRole();
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D58A2),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is ConversationListLoaded) {
          final conversations = state.conversations;

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
            ),
            child: Column(
              children: [
                // Header
                _buildHeader(conversations.length),

                // Search bar
                _buildSearchBar(),

                // Customer list with RefreshIndicator
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      if (_userRole != null) {
                        await context.read<ConversationListCubit>().refresh();
                      } else {
                        await _loadConversationsWithRole();
                      }
                    },
                    color: const Color(0xFF0D58A2),
                    child: conversations.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount:
                                conversations.length +
                                (state.hasMoreData ? 1 : 0),
                            itemBuilder: (context, index) {
                              // Loading indicator at bottom
                              if (index == conversations.length) {
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  alignment: Alignment.center,
                                  child: const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF0D58A2),
                                    ),
                                  ),
                                );
                              }

                              final conversation = conversations[index];
                              final isSelected =
                                  conversation.conversationId ==
                                  widget.selectedCustomerId;

                              return _buildCustomerItem(
                                conversation,
                                isSelected,
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          );
        }

        // Default fallback
        return const SizedBox();
      },
    );
  }

  Widget _buildHeader(int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!, width: 1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_outline, color: Color(0xFF0D58A2)),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tin nhắn khách hàng',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0D58A2).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D58A2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return BlocBuilder<ConversationListCubit, ConversationListState>(
      builder: (context, state) {
        final isSearching =
            state is ConversationListLoaded && state.isSearching;

        return Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                // ✅ Bắt đầu search: Reset selected customer → Hiện empty state
                widget.onCustomerSelected(null, ''); // Clear selection
                context.read<ConversationListCubit>().searchConversations(
                  value.trim(),
                );
              }
            },
            decoration: InputDecoration(
              hintText: 'Tìm kiếm khách hàng...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: isSearching
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ConversationListCubit>().clearSearch();
                      },
                      tooltip: 'Xóa tìm kiếm',
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(
          height: 400,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Chưa có tin nhắn nào',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Khi khách hàng gửi tin nhắn,\nsẽ hiển thị ở đây',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerItem(ConversationModel conversation, bool isSelected) {
    final hasUnread = conversation.unreadMessages > 0;

    return Material(
      color: isSelected
          ? const Color(0xFF0D58A2).withOpacity(0.05)
          : Colors.white,
      child: InkWell(
        onTap: () {
          // ✅ Đánh dấu đã đọc ngay khi click
          if (hasUnread) {
            context.read<ConversationListCubit>().markConversationAsRead(
              conversation.conversationId,
            );
          }

          // Notify parent để load chat messages
          widget.onCustomerSelected(
            conversation.conversationId,
            conversation.customer.name,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey[200]!, width: 1),
            ),
          ),
          child: Row(
            children: [
              // Avatar với badge nếu có tin nhắn mới
              Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: conversation.customer.avatarUrl != null
                        ? NetworkImage(conversation.customer.avatarUrl!)
                        : null,
                    backgroundColor: const Color(0xFF0D58A2),
                    child: conversation.customer.avatarUrl == null
                        ? Text(
                            conversation.customer.name.isNotEmpty
                                ? conversation.customer.name[0].toUpperCase()
                                : 'K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          )
                        : null,
                  ),
                  if (hasUnread)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          conversation.unreadMessages > 9
                              ? '9+'
                              : conversation.unreadMessages.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Tên và tin nhắn
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.customer.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (conversation.lastMessageTime != null)
                          Text(
                            _formatTime(conversation.lastMessageTime!),
                            style: TextStyle(
                              fontSize: 11,
                              color: hasUnread
                                  ? const Color(0xFF0D58A2)
                                  : Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.lastMessageContent ??
                                'Chưa có tin nhắn',
                            style: TextStyle(
                              fontSize: 13,
                              color: hasUnread
                                  ? const Color(0xFF1A1A1A)
                                  : Colors.grey[600],
                              fontWeight: hasUnread
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // ✅ Tag "Mới" cho tin nhắn chưa đọc
                        if (hasUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Mới',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}p';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${time.day}/${time.month}';
    }
  }
}
