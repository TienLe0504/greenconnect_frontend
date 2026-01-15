// lib/features/13_account/Profile/form_discount.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/voucher_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/voucher_respository_impl.dart';
import 'package:green_connect/features/13_account/voucher/widgets/voucher_list_view.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';

class FormDiscount extends StatelessWidget {
  // ✅ FIX: Thêm userId vào constructor
  final String? userId;

  const FormDiscount({Key? key, this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = VouchersCubit(repository: VoucherRepositoryImpl());

        // ✅ FIX: Sử dụng userId được truyền vào trực tiếp
        if (userId != null) {
          cubit.loadVouchersWithUserUsage(userId: userId!, page: 0, size: 20);
        }

        return cubit;
      },
      child: const _FormDiscountView(),
    );
  }
}

class _FormDiscountView extends StatefulWidget {
  const _FormDiscountView({Key? key}) : super(key: key);

  @override
  State<_FormDiscountView> createState() => _FormDiscountViewState();
}

class _FormDiscountViewState extends State<_FormDiscountView> {
  final ScrollController _scrollController = ScrollController();
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);
  }

  void _onScrollResetSignal() {
    // Reset scroll khi signal phát
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SỬA ĐỔI: Bọc bằng _buildMainContent để thêm logic desktop
          _buildMainContent(context),
          const Footer(),
        ],
      ),
    );
  }

  // BỔ SUNG: Widget mới để chứa LayoutBuilder
  Widget _buildMainContent(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1160;

        // Đây là nội dung gốc (Padding)
        final mainContent = Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // VoucherListView sẽ chứa tiêu đề
              VoucherListView(scrollController: _scrollController),
            ],
          ),
        );

        // SỬA ĐỔI: Áp dụng logic Row/SizedBox cho desktop
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: mainContent),
            if (isDesktop) const SizedBox(width: 60),
          ],
        );
      },
    );
  }
}
