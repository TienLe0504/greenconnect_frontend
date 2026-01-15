import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/chat_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/conversations/chat_repository_impl.dart';
import 'admin_message_list_customer.dart';
import 'admin_list_message.dart';

class AdminMessageScreen extends StatefulWidget {
  const AdminMessageScreen({Key? key}) : super(key: key);

  @override
  State<AdminMessageScreen> createState() => _AdminMessageScreenState();
}

class _AdminMessageScreenState extends State<AdminMessageScreen> {
  String? _selectedCustomerId;
  String _selectedCustomerName = '';
  bool _hasCustomers = true; // Track if there are any customers
  bool _showCustomerListOnMobile = true; // Control mobile view

  // ⭐ CACHE ChatCubit theo conversationId để không tạo mới mỗi lần chọn kênh
  // Điều này giúp:
  // 1. Không hiện loading khi chuyển về kênh đã load trước đó
  // 2. Giữ nguyên tin nhắn realtime đã nhận khi chuyển kênh
  // 3. Cache tin nhắn được sync đầy đủ (load more + new messages)
  final Map<String, ChatCubit> _chatCubitCache = {};

  /// ⭐ Lấy hoặc tạo ChatCubit cho conversation
  ChatCubit _getOrCreateChatCubit(String conversationId) {
    if (!_chatCubitCache.containsKey(conversationId)) {
      print(
        '🆕 [AdminMessageScreen] Creating new ChatCubit for: $conversationId',
      );
      _chatCubitCache[conversationId] = ChatCubit(
        repository: ChatRepositoryImpl(),
      );
    } else {
      print(
        '♻️ [AdminMessageScreen] Reusing cached ChatCubit for: $conversationId',
      );
    }
    return _chatCubitCache[conversationId]!;
  }

  @override
  void dispose() {
    // ⭐ Dispose tất cả cached ChatCubit khi screen bị dispose
    print(
      '🧹 [AdminMessageScreen] Disposing ${_chatCubitCache.length} cached ChatCubits',
    );
    for (final cubit in _chatCubitCache.values) {
      cubit.close();
    }
    _chatCubitCache.clear();
    super.dispose();
  }

  void _onCustomerSelected(String? customerId, String customerName) {
    setState(() {
      _selectedCustomerId = customerId;
      _selectedCustomerName = customerName;
      // On mobile, hide customer list when a customer is selected
      if (MediaQuery.of(context).size.width < 768) {
        _showCustomerListOnMobile = false;
      }
    });
  }

  void _onNoCustomers() {
    setState(() {
      _hasCustomers = false;
    });
  }

  void _onCustomersAvailable(String firstCustomerId, String firstCustomerName) {
    // Auto-select first customer if none selected
    if (_selectedCustomerId == null) {
      setState(() {
        _selectedCustomerId = firstCustomerId;
        _selectedCustomerName = firstCustomerName;
        _hasCustomers = true;
      });
    }
  }

  void _backToCustomerList() {
    setState(() {
      _showCustomerListOnMobile = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    // ⭐ KHÔNG cần BlocProvider cho ConversationListCubit nữa
    // Vì đã có trong BLoCProvidersWrapper (global singleton)
    return AdminLayout(
      pageTitle: 'Tin nhắn hỗ trợ',
      currentRoute: '/manage/messages',
      child: Container(
        height: MediaQuery.of(context).size.height - 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      ),
    );
  }

  // Desktop layout: 2 columns side by side
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left: Customer list (25% width)
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.25,
          child: AdminMessageListCustomer(
            selectedCustomerId: _selectedCustomerId,
            onCustomerSelected: (id, name) => _onCustomerSelected(id, name),
            onNoCustomers: _onNoCustomers,
            onCustomersAvailable: _onCustomersAvailable,
          ),
        ),

        // Right: Chat messages (75% width)
        // ⭐ Dùng BlocProvider.value để REUSE cached ChatCubit
        // Điều này tránh tạo mới ChatCubit mỗi lần chuyển kênh
        Expanded(
          child: !_hasCustomers
              ? _buildNoCustomersState()
              : _selectedCustomerId == null
              ? _buildEmptyState()
              : BlocProvider.value(
                  value: _getOrCreateChatCubit(_selectedCustomerId!),
                  child: AdminListMessage(
                    key: ValueKey(
                      _selectedCustomerId,
                    ), // ⭐ Force rebuild khi đổi kênh
                    customerId: _selectedCustomerId!,
                    customerName: _selectedCustomerName,
                  ),
                ),
        ),
      ],
    );
  }

  // Mobile layout: Stack with conditional display
  Widget _buildMobileLayout() {
    if (!_hasCustomers) {
      return _buildNoCustomersState();
    }

    // ✅ Nếu đang có conversation được chọn → hiện conversation
    // ✅ Nếu chưa chọn hoặc đã back → hiện list
    final shouldShowConversation =
        _selectedCustomerId != null && !_showCustomerListOnMobile;

    return Stack(
      children: [
        // Customer list (show when no conversation selected or back button pressed)
        if (!shouldShowConversation)
          AdminMessageListCustomer(
            selectedCustomerId: _selectedCustomerId,
            onCustomerSelected: (id, name) => _onCustomerSelected(id, name),
            onNoCustomers: _onNoCustomers,
            onCustomersAvailable: _onCustomersAvailable,
          ),

        // Chat messages (show when customer selected)
        if (shouldShowConversation)
          Column(
            children: [
              // Back button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _backToCustomerList,
                      color: const Color(0xFF0D58A2),
                    ),
                    const Text(
                      'Quay lại danh sách',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Chat content
              // ⭐ Dùng BlocProvider.value để REUSE cached ChatCubit
              Expanded(
                child: BlocProvider.value(
                  value: _getOrCreateChatCubit(_selectedCustomerId!),
                  child: AdminListMessage(
                    key: ValueKey(
                      _selectedCustomerId,
                    ), // ⭐ Force rebuild khi đổi kênh
                    customerId: _selectedCustomerId!,
                    customerName: _selectedCustomerName,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0D58A2).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 64,
                color: Color(0xFF0D58A2),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Chọn khách hàng để bắt đầu trò chuyện',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Chọn một khách hàng từ danh sách bên trái',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoCustomersState() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inbox_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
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
              'Khi khách hàng gửi tin nhắn, sẽ hiển thị ở đây',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}
