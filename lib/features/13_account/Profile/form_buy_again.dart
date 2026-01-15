// lib/features/13_account/Profile/form_buy_again.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_state.dart';
import 'package:green_connect/features/13_account/form_order/repositories/form_order_repository_impl.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCard.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCardSkeleton.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderDetailView.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';

class FormBuyAgain extends StatelessWidget {
  const FormBuyAgain({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FormOrderCubit(
        repository: FormOrderRepositoryImpl(
          orderRepository: OrderRepositoryImpl(),
        ),
      ),
      child: const _FormBuyAgainView(),
    );
  }
}

class _FormBuyAgainView extends StatefulWidget {
  const _FormBuyAgainView({Key? key}) : super(key: key);

  @override
  State<_FormBuyAgainView> createState() => _FormBuyAgainViewState();
}

class _FormBuyAgainViewState extends State<_FormBuyAgainView> {
  String? _selectedOrderId;
  final ScrollController _listScrollController = ScrollController();
  final ScrollController _detailScrollController = ScrollController();
  bool? _cachedHeaderIsNarrow;
  double? _cachedHeaderWidth;
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);

    // Chỉ load đơn hàng đã giao thành công (DA_GIAO)
    context.read<FormOrderCubit>().loadOrders(
      dateFilter: 'all',
      statusFilter: 'DA_GIAO',
      page: 0,
    );
    _listScrollController.addListener(_onScroll);
  }

  void _onScrollResetSignal() {
    // Reset scroll khi signal phát
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_listScrollController.hasClients) {
        _listScrollController.jumpTo(0);
      }
      if (_detailScrollController.hasClients) {
        _detailScrollController.jumpTo(0);
      }
      setState(() {
        _selectedOrderId = null;
      });
    }
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _listScrollController.removeListener(_onScroll);
    _listScrollController.dispose();
    _detailScrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<FormOrderCubit>().loadMoreOrders();
    }
  }

  bool get _isBottom {
    if (!_listScrollController.hasClients) return false;
    final maxScroll = _listScrollController.position.maxScrollExtent;
    final currentScroll = _listScrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lớp 1: Danh sách đơn hàng đã giao + Footer
        SingleChildScrollView(
          controller: _listScrollController,
          child: Column(
            children: [
              // SỬA ĐỔI: Thay thế Padding bằng _buildMainContent
              _buildMainContent(),
              const Footer(),
            ],
          ),
        ),

        // Lớp 2: Chi tiết đơn hàng (slide in)
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          top: 0,
          bottom: 0,
          left: _selectedOrderId != null
              ? 0
              : MediaQuery.of(context).size.width,
          right: _selectedOrderId != null
              ? 0
              : -MediaQuery.of(context).size.width,
          child: IgnorePointer(
            ignoring: _selectedOrderId == null,
            child: Material(
              color: Colors.white,
              child: SingleChildScrollView(
                controller: _detailScrollController,
                child: Column(
                  children: [
                    OrderDetailView(
                      key: ValueKey(_selectedOrderId),
                      orderId: _selectedOrderId,
                      breadcrumbTitle: 'Mua lại',
                      onBack: () {
                        setState(() {
                          _selectedOrderId = null;
                        });
                      },
                    ),
                    const Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // BỔ SUNG: Widget mới để chứa LayoutBuilder
  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1160;

        // Nội dung chính (trước đây nằm trong Padding)
        final contentColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildContent(),
          ],
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                // Giữ lại padding gốc cho nội dung
                padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                child: contentColumn,
              ),
            ),
            // Thêm SizedBox 60px cho desktop
            if (isDesktop) const SizedBox(width: 60),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cache isNarrow với threshold 30px để tránh rebuild liên tục
        final currentWidth = constraints.maxWidth;
        if (_cachedHeaderWidth == null ||
            (currentWidth - _cachedHeaderWidth!).abs() > 30) {
          _cachedHeaderWidth = currentWidth;
          _cachedHeaderIsNarrow = currentWidth < 600;
        }
        final isNarrow = _cachedHeaderIsNarrow ?? (currentWidth < 600);

        if (isNarrow) {
          return RepaintBoundary(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mua lại',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 12),
                BlocBuilder<FormOrderCubit, FormOrderState>(
                  builder: (context, state) {
                    if (state is FormOrderLoaded) {
                      return Text(
                        '${state.orders.length} đơn đã giao',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          fontFamily: 'Montserrat',
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          );
        }

        // Layout ngang cho desktop
        return RepaintBoundary(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Mua lại',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ),
              BlocBuilder<FormOrderCubit, FormOrderState>(
                builder: (context, state) {
                  if (state is FormOrderLoaded) {
                    return Text(
                      '${state.orders.length} đơn đã giao',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        fontFamily: 'Montserrat',
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return BlocBuilder<FormOrderCubit, FormOrderState>(
      builder: (context, state) {
        if (state is FormOrderLoading) {
          // Loading lần đầu
          return Column(
            children: List.generate(
              3,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: const OrderCardSkeleton(),
              ),
            ),
          );
        }

        if (state is FormOrderLoaded) {
          final orders = state.orders;

          if (orders.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              // Render các đơn hàng
              ...orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildBuyAgainOrderCard(order),
                ),
              ),

              // Thông báo hết đơn hàng - BỎ ĐI
            ],
          );
        }

        if (state is FormOrderLoadingMore) {
          final orders = state.currentOrders;
          return Column(
            children: [
              // Render các đơn hàng hiện tại
              ...orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildBuyAgainOrderCard(order),
                ),
              ),

              // Loading more skeleton
              ...List.generate(
                2,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: const OrderCardSkeleton(),
                ),
              ),
            ],
          );
        }

        if (state is FormOrderError) {
          return _buildErrorState(state.message);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildBuyAgainOrderCard(Map<String, dynamic> order) {
    return RepaintBoundary(
      child: OrderCard(
        key: ValueKey(order['id']),
        orderData: order,
        onTap: () {
          setState(() {
            _selectedOrderId = order['id'];
          });
          // Reset scroll detail về đầu
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_detailScrollController.hasClients) {
              _detailScrollController.jumpTo(0);
            }
          });
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          // Hình minh họa
          Image.asset(
            'lib/Image/cart0.png',
            width: 280,
            height: 280,
            errorBuilder: (context, error, stackTrace) {
              // Fallback nếu chưa có hình
              return Icon(
                Icons.shopping_cart_outlined,
                size: 120,
                color: Colors.blue.shade700,
              );
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Chưa có đơn hàng nào',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Các đơn hàng đã giao sẽ xuất hiện ở đây',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Navigate to shopping page
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 25, 81, 210),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Bắt đầu Mua sắm',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                fontFamily: 'Montserrat',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<FormOrderCubit>().loadOrders(
                  dateFilter: 'all',
                  statusFilter: 'DA_GIAO',
                  page: 0,
                );
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00897B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
