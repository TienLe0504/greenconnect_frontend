import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_support/bloc/support_request_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_support/bloc/support_request_state.dart';
import 'package:green_connect/features/13_account/Profile/form_support/widgets/skeleton_support_card.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'support_request_detail_screen_mobile.dart';
import 'create_support_request_screen_mobile.dart';

class SupportRequestListScreenMobile extends StatefulWidget {
  const SupportRequestListScreenMobile({Key? key}) : super(key: key);

  @override
  State<SupportRequestListScreenMobile> createState() =>
      _SupportRequestListScreenMobileState();
}

class _SupportRequestListScreenMobileState
    extends State<SupportRequestListScreenMobile>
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

    // Load initial data after getting userId
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userCubit = context.read<UserProfileCubit>();
      final user = userCubit.getCurrentUser();
      if (user?.id != null) {
        _currentUserId = user!.id;
        _loadCurrentTab();
      }
    });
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
    return BlocListener<SupportRequestCubit, SupportRequestState>(
      listener: (context, state) {
        // Auto-refresh nếu có request mới được tạo
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            // Tab Bar
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFECF0F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: false,
                  indicatorSize: TabBarIndicatorSize.label,
                  indicator: UnderlineTabIndicator(
                    borderSide: const BorderSide(
                      color: Color(0xFF1951D2),
                      width: 3,
                    ),
                    insets: const EdgeInsets.symmetric(horizontal: 0),
                  ),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    fontFamily: 'Montserrat',
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    fontFamily: 'Montserrat',
                  ),
                  labelColor: const Color(0xFF1951D2),
                  unselectedLabelColor: Colors.black54,
                  tabs: const [
                    Tab(text: 'Đang xử lý'),
                    Tab(text: 'Đã đóng'),
                  ],
                ),
              ),
            ),
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTabContent(context, 0),
                  _buildTabContent(context, 1),
                ],
              ),
            ),
            // Bottom Button
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const CreateSupportRequestScreenMobile(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1951D2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Gửi yêu cầu mới',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Yêu cầu hỗ trợ',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1951D2),
          fontFamily: 'Montserrat',
        ),
      ),
      centerTitle: true,
    );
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
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Không có yêu cầu nào',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return _buildRequestCard(context, request);
            },
          );
        }
        // ✅ Loading more (có data rồi, đang load thêm)
        else if (state is SupportRequestLoadingMore) {
          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: state.currentRequests.length + 1,
            itemBuilder: (context, index) {
              if (index == state.currentRequests.length) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey[400]!,
                        ),
                      ),
                    ),
                  ),
                );
              }

              final request = state.currentRequests[index];
              return _buildRequestCard(context, request);
            },
          );
        }
        // ✅ CHỈ show skeleton khi Initial (chưa có cache, chưa có data)
        else if (state is SupportRequestInitial) {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    _loadCurrentTab();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1951D2),
                  ),
                  child: const Text(
                    'Thử lại',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildRequestCard(BuildContext context, OrderRequestModel request) {
    final isProcessing = request.status == RequestStatus.dangXuLy;
    final statusColor = isProcessing ? Colors.orange : Colors.green;
    final statusLabel = isProcessing ? 'Đang xử lý' : 'Đã đóng';
    final requestTypeLabel = _getRequestTypeVietnamese(request.requestType);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SupportRequestDetailScreenMobile(request: request),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    requestTypeLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Description/Reason
            Text(
              request.reason,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.4,
                fontFamily: 'Montserrat',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // Type + ID Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    requestTypeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF1951D2).withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Montserrat',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'ID: ${request.requestId ?? request.id ?? ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getRequestTypeVietnamese(String type) {
    switch (type) {
      case RequestType.hoTro:
        return 'Hỗ trợ';
      case RequestType.hoanTien:
        return 'Hoàn tiền';
      case RequestType.tuVan:
        return 'Tư vấn';
      case RequestType.loi:
        return 'Báo lỗi';
      case RequestType.gopY:
        return 'Góp ý';
      default:
        return 'Khác';
    }
  }
}
