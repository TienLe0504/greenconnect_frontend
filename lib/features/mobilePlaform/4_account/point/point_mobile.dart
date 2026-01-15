// lib/features/mobilePlaform/4_account/point/point_mobile.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:intl/intl.dart';

class PointMobile extends StatelessWidget {
  const PointMobile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const _PointMobileView();
  }
}

class _PointMobileView extends StatefulWidget {
  const _PointMobileView({Key? key}) : super(key: key);

  @override
  State<_PointMobileView> createState() => _PointMobileViewState();
}

class _PointMobileViewState extends State<_PointMobileView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: _buildAppBar(),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          // ✅ Lấy dữ liệu thực từ AuthCubit
          double loyaltyPoints = 0;
          double totalPayment = 0;

          if (authState is AuthAuthenticated) {
            loyaltyPoints = authState.user.loyaltyPoints;
            totalPayment = authState.user.totalPaymentAmount ?? 0;
          }

          // ✅ Tính rank theo quy tắc (giống web)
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

          // ✅ Format số tiền VNĐ giống web (1.000.000đ)
          String formatCurrency(double value) {
            final formatter = NumberFormat('#,##0', 'vi_VN');
            return '${formatter.format(value.toInt())}đ';
          }

          return RefreshIndicator(
            onRefresh: () async {
              // ✅ Lấy thông tin mới nhất từ server và sync vào AuthCubit
              if (authState is AuthAuthenticated) {
                try {
                  // 1️⃣ Lấy email người dùng
                  final email = await context.read<AuthCubit>().getUserEmail();

                  if (email != null) {
                    // 2️⃣ Gọi ProfileCubit để fetch từ server (có SWR)
                    await context.read<ProfileCubit>().getProfileByEmail(email);

                    // 3️⃣ Lấy dữ liệu mới từ ProfileCubit state
                    final profileState = context.read<ProfileCubit>().state;

                    // 4️⃣ Sync loyalty info vào AuthCubit (update cache + state)
                    if (profileState is ProfileLoaded) {
                      await context.read<AuthCubit>().updateUserLoyaltyInfo(
                        loyaltyPoints: profileState.profile.loyaltyPoints ?? 0,
                        totalPaymentAmount:
                            profileState.profile.totalPaymentAmount ?? 0,
                      );
                      print(
                        '✅ Đã sync loyalty info: ${profileState.profile.loyaltyPoints ?? 0}đ',
                      );
                    }
                  }
                } catch (e) {
                  print('⚠️ Error refreshing user data: $e');
                  // Không hiển thị lỗi, silent fail để UX tốt hơn
                }
              }
            },
            color: const Color(0xFF1976D2),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tiền tích lũy (giống web)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                    Icon(tierIcon, color: tierColor, size: 24),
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

                          // Tổng tiền mua (giống web)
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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

                    // ✅ Thêm thông tin về rank tiers (giống web)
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

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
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
        'Điểm tích lũy',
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

  /// ✨ Widget hiển thị thông tin từng rank (giống web)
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
