import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_state.dart';
import 'package:green_connect/features/13_account/Profile/form_support/screens/create_support_request_screen.dart';
import '../bloc/support_request_cubit.dart';
import '../bloc/support_request_state.dart';
import '../localization/support_localization.dart';
import '../widgets/support_request_card.dart';
import '../widgets/skeleton_support_card.dart';
import 'support_request_detail_screen.dart';

class SupportRequestListScreen extends StatefulWidget {
  final String? initialOrderCode; // 🆕 Mã đơn hàng điền sẵn khi tạo request
  final String? initialRequestType; // 🆕 Loại yêu cầu điền sẵn
  final String? initialPaymentMethod; // 🆕 Phương thức thanh toán

  const SupportRequestListScreen({
    Key? key,
    this.initialOrderCode,
    this.initialRequestType,
    this.initialPaymentMethod,
  }) : super(key: key);

  @override
  State<SupportRequestListScreen> createState() =>
      _SupportRequestListScreenState();
}

class _SupportRequestListScreenState extends State<SupportRequestListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Listen to tab changes (WSR pattern)
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && _currentUserId != null) {
        _loadCurrentTab();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Logic này chạy khi chuyển trang (Profile đã có sẵn)
    if (_currentUserId == null) {
      final userProfileState = context.read<UserProfileCubit>().state;
      if (userProfileState is UserProfileLoaded) {
        _currentUserId = userProfileState.user.id;
        _loadCurrentTab();
        _checkInitialParams();
      }
    }
  }

  // Tách hàm check params ra để dùng chung
  void _checkInitialParams() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialOrderCode != null ||
          widget.initialRequestType != null) {
        _openCreateRequestForm();
      }
    });
  }

  void _openCreateRequestForm() {
    // 🔹 Logic: Nếu initialRequestType là HOAN_TIEN → CHỈ giữ hoàn tiền, ẩn các option khác
    //          Ngược lại → hiển thị tất cả options trừ hoàn tiền
    final showOnlyRefund = widget.initialRequestType == 'HOAN_TIEN';

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            CreateSupportRequestScreen(
              initialOrderCode: widget.initialOrderCode,
              initialRequestType: widget.initialRequestType,
              hideRefundOption:
                  !showOnlyRefund, // 🔹 Ẩn khi KHÔNG phải từ nút trả hàng
              showOnlyRefund:
                  showOnlyRefund, // 🔹 CHỈ hiện hoàn tiền khi từ nút trả hàng
              paymentMethod: widget.initialPaymentMethod,
            ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  void _loadCurrentTab() {
    if (_currentUserId == null) return;

    final status = _tabController.index == 0
        ? 'DANG_XU_LY' // Tab 0: Processing
        : 'HOAN_THANH'; // Tab 1: Closed

    context.read<SupportRequestCubit>().loadRequestsForTab(
      userId: _currentUserId!,
      status: status,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      context.read<SupportRequestCubit>().loadMoreRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Dùng MultiBlocListener để nghe cả Profile (cho F5) và SupportRequest
    return MultiBlocListener(
      listeners: [
        // 1. Lắng nghe Profile load xong (Fix lỗi F5)
        BlocListener<UserProfileCubit, UserProfileState>(
          listener: (context, state) {
            if (state is UserProfileLoaded && _currentUserId == null) {
              setState(() {
                _currentUserId = state.user.id;
              });
              _loadCurrentTab(); // Load data ngay khi có ID
              _checkInitialParams();
            }
          },
        ),
        // 2. Lắng nghe sự kiện tạo request thành công (nếu cần)
        BlocListener<SupportRequestCubit, SupportRequestState>(
          listener: (context, state) {
            // Lắng nghe thành công tạo request mới → refresh tab hiện tại
            // (SupportRequestCubit đã tự động insert vào cache rồi)
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const SizedBox(height: 16),
            // Title with Back Button
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Stack(
                  children: [
                    // Back Button - Left
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.black87,
                          size: 24,
                        ),
                        onPressed: () {
                          // ✅ Navigate to /profile/support (tab index 6 = support)
                          context.go('/profile/support');
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                    // Title - Center
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        AppLocalizations.translate('support_requests'),
                        style: const TextStyle(
                          color: Color.fromARGB(255, 12, 43, 167),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Tab Bar
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 230, 240, 255),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: false,
                    indicatorSize: TabBarIndicatorSize.label,
                    indicator: UnderlineTabIndicator(
                      borderSide: BorderSide(
                        color: const Color.fromARGB(255, 0, 149, 255),
                        width: 3,
                      ),
                    ),
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    labelColor: const Color.fromARGB(255, 0, 149, 255),
                    unselectedLabelColor: const Color.fromARGB(255, 0, 0, 0),
                    tabs: [
                      Tab(text: AppLocalizations.translate('processing')),
                      Tab(text: AppLocalizations.translate('closed')),
                    ],
                  ),
                ),
              ),
            ),
            // Tab Content
            Expanded(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTabContent(context, 0),
                      _buildTabContent(context, 1),
                    ],
                  ),
                ),
              ),
            ),
            // Create New Button at Bottom
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // 🔹 Khi click button trong list → ẩn "Hoàn tiền", hiện các options khác
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  CreateSupportRequestScreen(
                                    initialOrderCode: widget.initialOrderCode,
                                    initialRequestType: null,
                                    hideRefundOption: true, // 🔹 Ẩn "Hoàn tiền"
                                    showOnlyRefund:
                                        false, // 🔹 Hiện tất cả options khác
                                    paymentMethod: widget.initialPaymentMethod,
                                  ),
                          transitionDuration: Duration.zero,
                          reverseTransitionDuration: Duration.zero,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 0, 115, 255),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Gửi yêu cầu mới',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ), // Scaffold
    ); // BlocListener
  }

  Widget _buildTabContent(BuildContext context, int tabIndex) {
    return BlocBuilder<SupportRequestCubit, SupportRequestState>(
      builder: (context, state) {
        // ✅ WSR Pattern: Nếu có data (cache hoặc loaded) → hiển thị ngay
        if (state is SupportRequestLoaded) {
          final requests = state.requests;

          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 64,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bạn không có yêu cầu hỗ trợ nào.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];

              return SupportRequestCard(
                request: request,
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          SupportRequestDetailScreen(request: request),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              );
            },
          );
        }
        // ✅ Loading more (có data rồi, đang load thêm)
        else if (state is SupportRequestLoadingMore) {
          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: state.currentRequests.length + 1,
            itemBuilder: (context, index) {
              if (index == state.currentRequests.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final request = state.currentRequests[index];
              return SupportRequestCard(
                request: request,
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          SupportRequestDetailScreen(request: request),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              );
            },
          );
        }
        // ✅ CHỈ show skeleton khi Initial (chưa có cache, chưa có data)
        else if (state is SupportRequestInitial) {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: 5,
            itemBuilder: (context, index) {
              return const SkeletonSupportCard();
            },
          );
        }
        // ✅ Error state
        else if (state is SupportRequestError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    _loadCurrentTab();
                  },
                  child: Text(AppLocalizations.translate('retry')),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
