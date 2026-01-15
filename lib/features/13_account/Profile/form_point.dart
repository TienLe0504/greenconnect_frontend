// lib/features/13_account/Profile/form_point.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:intl/intl.dart';

class FormPoint extends StatefulWidget {
  const FormPoint({Key? key}) : super(key: key);

  @override
  State<FormPoint> createState() => _FormPointState();
}

class _FormPointState extends State<FormPoint> {
  final ScrollController _scrollController = ScrollController();
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);

    // ✅ Gọi API để cập nhật loyalty info mới nhất (chỉ 2 trường: loyaltyPoints, totalPaymentAmount)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().fetchAndUpdateLoyaltyInfo();
    });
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
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        // Lấy dữ liệu từ AuthCubit
        double loyaltyPoints = 0;
        double totalPayment = 0;

        if (authState is AuthAuthenticated) {
          loyaltyPoints = authState.user.loyaltyPoints;
          totalPayment = authState.user.totalPaymentAmount ?? 0;
        }

        // ✅ Tính rank theo quy tắc mới
        String membershipTier = 'Đồng';
        IconData tierIcon = Icons.workspace_premium;
        Color tierColor = const Color(0xFFCD7F32);

        if (totalPayment >= 15000000) {
          // >= 15 triệu → Vàng
          membershipTier = 'Vàng';
          tierColor = const Color(0xFFFFD700);
          tierIcon = Icons.military_tech;
        } else if (totalPayment >= 5000000) {
          // >= 5 triệu và < 15 triệu → Bạc
          membershipTier = 'Bạc';
          tierColor = const Color(0xFFC0C0C0);
          tierIcon = Icons.stars;
        }
        // Còn lại < 5 triệu → Đồng (mặc định)

        // ✅ Format số tiền VNĐ (1.000.000đ)
        String formatCurrency(double value) {
          final formatter = NumberFormat('#,##0', 'vi_VN');
          return '${formatter.format(value.toInt())}đ';
        }

        return Container(
          color: const Color.fromARGB(255, 255, 255, 255),
          child: SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              // SỬA ĐỔI: Bọc bằng LayoutBuilder để thêm padding desktop
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 1160;

                  // Đây là nội dung chính (trước đây là child của SingleChildScrollView)
                  final mainContent = Padding(
                    padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SỬA ĐỔI: Thêm SizedBox 16px trước tiêu đề
                        const SizedBox(height: 16),
                        // Header
                        const Text(
                          'Điểm thưởng',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Card điểm chính - thiết kế tối giản
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Row điểm và hạng
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Tiền tích lũy
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tiền tích lũy',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: 'Montserrat',
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          formatCurrency(loyaltyPoints),
                                          style: const TextStyle(
                                            fontSize: 36,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1976D2),
                                            height: 1,
                                            fontFamily: 'Montserrat',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Hạng - thiết kế tối giản
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tierColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: tierColor.withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          tierIcon,
                                          color: tierColor,
                                          size: 24,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          membershipTier,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: tierColor,
                                            fontFamily: 'Montserrat',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Divider
                              Container(height: 1, color: Colors.grey.shade200),

                              const SizedBox(height: 20),

                              // Tổng tiền mua
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF4CAF50,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.payments_rounded,
                                      color: Color(0xFF4CAF50),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tổng tiền mua',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                            fontFamily: 'Montserrat',
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formatCurrency(totalPayment),
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'Montserrat',
                                            color: Color(0xFF4CAF50),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Mẹo tích điểm - tối giản
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFFFECB3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xFFF57C00),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Mỗi đơn hàng hoàn thành bạn sẽ nhận được điểm tích lũy',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade800,
                                    height: 1.4,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ✅ Thêm thông tin về rank tiers
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.shade200,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.emoji_events_rounded,
                                    color: Colors.blue.shade700,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Hạng thành viên',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.blue.shade700,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildRankInfo(
                                'Đồng',
                                'Dưới 5 triệu VNĐ',
                                const Color(0xFFCD7F32),
                              ),
                              const SizedBox(height: 8),
                              _buildRankInfo(
                                'Bạc',
                                'Từ 5 triệu đến dưới 15 triệu VNĐ',
                                const Color(0xFFC0C0C0),
                              ),
                              const SizedBox(height: 8),
                              _buildRankInfo(
                                'Vàng',
                                'Từ 15 triệu VNĐ trở lên',
                                const Color(0xFFFFD700),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 90),
                        const Footer(),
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
              ),
            ),
          ),
        );
      },
    );
  }

  /// ✨ Widget hiển thị thông tin từng rank
  Widget _buildRankInfo(String rank, String requirement, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$rank: ',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
            fontFamily: 'Montserrat',
          ),
        ),
        Expanded(
          child: Text(
            requirement,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ],
    );
  }
}
