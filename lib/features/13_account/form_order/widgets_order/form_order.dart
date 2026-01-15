// lib/features/13_account/Profile/form_order/form_order_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/repositories/form_order_repository_impl.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderDetailView.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderListView.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';

class FormOrderScreen extends StatelessWidget {
  const FormOrderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Cung cấp Cubit cho các widget con cần nó (chủ yếu là OrderListView)
    return BlocProvider(
      create: (context) => FormOrderCubit(
        repository: FormOrderRepositoryImpl(
          orderRepository: OrderRepositoryImpl(),
        ),
      ),
      child: const _FormOrderView(),
    );
  }
}

class _FormOrderView extends StatefulWidget {
  const _FormOrderView({Key? key}) : super(key: key);

  @override
  State<_FormOrderView> createState() => _FormOrderViewState();
}

class _FormOrderViewState extends State<_FormOrderView> {
  String? _selectedOrderId;
  final ScrollController _listScrollController = ScrollController();
  final ScrollController _detailScrollController = ScrollController();
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    // Listen signal broadcast khi cần reset scroll
    scrollSignal.addListener(_onScrollResetSignal);
  }

  void _onScrollResetSignal() {
    // Chỉ reset khi signal thay đổi (timestamp mới)
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      _resetScroll();
    }
  }

  void _resetScroll() {
    // Reset cả 2 scroll controller về đầu trang
    if (_listScrollController.hasClients) {
      _listScrollController.jumpTo(0);
    }
    if (_detailScrollController.hasClients) {
      _detailScrollController.jumpTo(0);
    }
    // Clear selected order ID
    setState(() {
      _selectedOrderId = null;
    });
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _listScrollController.dispose();
    _detailScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cache MediaQuery một lần
    final screenWidth = MediaQuery.of(context).size.width;

    // Dùng Stack để đè lớp chi tiết lên trên lớp danh sách
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              // Lớp 1 (Nền): Luôn hiển thị danh sách đơn hàng với scroll riêng + Footer
              RepaintBoundary(
                child: SingleChildScrollView(
                  controller: _listScrollController,
                  child: Column(
                    children: [
                      OrderListView(
                        scrollController: _listScrollController,
                        onOrderSelected: (orderId) {
                          setState(() {
                            _selectedOrderId = orderId;
                          });
                          // Reset scroll của detail view về đầu trang
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (_detailScrollController.hasClients) {
                              _detailScrollController.jumpTo(0);
                            }
                          });
                        },
                      ),
                      const Footer(),
                    ],
                  ),
                ),
              ),

              // Lớp 2 (Đè lên): Chỉ hiển thị khi có một đơn hàng được chọn.
              // AnimatedPositioned tạo hiệu ứng trượt vào mượt mà.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                top: 0,
                bottom: 0,
                left: _selectedOrderId != null ? 0 : screenWidth,
                right: _selectedOrderId != null ? 0 : -screenWidth,
                child: IgnorePointer(
                  ignoring: _selectedOrderId == null,
                  child: Material(
                    color: Colors.white,
                    child: SingleChildScrollView(
                      controller: _detailScrollController,
                      child: Column(
                        children: [
                          OrderDetailView(
                            // Dùng orderId làm key để widget rebuild khi ID thay đổi
                            key: ValueKey(_selectedOrderId),
                            orderId: _selectedOrderId,
                            onBack: () {
                              // 🔙 Restore list state before closing detail
                              context.read<FormOrderCubit>().restoreListState();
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
          ),
        ),
      ],
    );
  }
}
