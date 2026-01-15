import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/widgets/payment_method_dialog.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository_impl.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import '../utils/responsive_utils.dart';

class PaymentMethodSection extends StatelessWidget {
  final PaymentLoaded state;

  const PaymentMethodSection({Key? key, required this.state}) : super(key: key);

  /// ✅ Show PaymentMethodDialog để chọn phương thức thanh toán (Checkout flow)
  /// Đồng bộ với Profile settings qua UserProfileCubit
  Future<void> _showPaymentMethodDialog(
    BuildContext context,
    PaymentLoaded state,
  ) async {
    final paymentCubit = context.read<PaymentCubit>();
    final authCubit = context.read<AuthCubit>();

    // ✅ Lưu phương thức hiện tại trước khi mở dialog
    final currentAuthState = authCubit.state;
    String? oldPaymentMethod;
    if (currentAuthState is AuthAuthenticated) {
      oldPaymentMethod = currentAuthState.user.preferredPaymentMethod;
    }

    // ✅ Tạo UserProfileCubit tạm thời
    final userProfileCubit = UserProfileCubit(
      authRepository: AuthRepositoryImpl(),
      authCubit: authCubit,
    );

    await showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: userProfileCubit,
        child: const PaymentMethodDialog(),
      ),
    );

    // ✅ Sau khi dialog đóng, kiểm tra xem payment method có thay đổi không
    final newAuthState = authCubit.state;
    if (newAuthState is AuthAuthenticated) {
      final newPaymentMethod = newAuthState.user.preferredPaymentMethod;

      // Nếu có thay đổi, cập nhật PaymentCubit
      if (newPaymentMethod != null && newPaymentMethod != oldPaymentMethod) {
        debugPrint(
          '🔄 [PaymentMethodSection] Payment method changed: $oldPaymentMethod → $newPaymentMethod',
        );
        final methodId = newPaymentMethod.toUpperCase() == 'COD'
            ? 'cash'
            : 'online';
        paymentCubit.selectPaymentMethod(methodId);
        debugPrint(
          '✅ [PaymentMethodSection] PaymentCubit updated with method: $methodId',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Wrap với BlocBuilder để rebuild khi AuthCubit thay đổi (payment method update)
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) {
        // ✅ Rebuild khi payment method thay đổi
        if (previous is AuthAuthenticated && current is AuthAuthenticated) {
          return previous.user.preferredPaymentMethod !=
              current.user.preferredPaymentMethod;
        }
        return true;
      },
      builder: (context, authState) {
        // ✅ Đọc payment method từ AuthCubit và sync với PaymentCubit
        if (authState is AuthAuthenticated) {
          final preferredMethod = authState.user.preferredPaymentMethod;
          if (preferredMethod != null) {
            final methodId = preferredMethod.toUpperCase() == 'COD'
                ? 'cash'
                : 'online';
            // Sync với PaymentCubit nếu cần
            final currentMethodId = state.selectedPaymentMethod.id;
            if (currentMethodId != methodId) {
              // Schedule microtask để tránh setState trong build
              Future.microtask(() {
                context.read<PaymentCubit>().selectPaymentMethod(methodId);
              });
            }
          }
        }
        return _buildContent(context);
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final deviceType = ResponsiveUtils.getDeviceType(screenWidth);
    final isMobile = deviceType == DeviceType.mobile;

    // Determine icon and name based on selected method
    IconData selectedIcon = Icons.account_balance_wallet_outlined;
    String selectedMethodName = '';
    Color selectedColor = const Color(0xFF0088CC);

    if (state.selectedPaymentMethod.id == 'online') {
      selectedIcon = Icons.account_balance_wallet_outlined;
      selectedMethodName = 'Thanh toán online';
      selectedColor = const Color(0xFF0088CC);
    } else if (state.selectedPaymentMethod.id == 'cash') {
      selectedIcon = Icons.payments_outlined;
      selectedMethodName = 'Tiền mặt';
      selectedColor = const Color(0xFF4CAF50);
    }

    final containerPadding = isMobile
        ? const EdgeInsets.all(12)
        : const EdgeInsets.all(16);

    final headerFontSize = isMobile ? 16.0 : 18.0;
    final methodFontSize = isMobile ? 13.0 : 14.0;
    final iconSize = isMobile ? 18.0 : 20.0;
    final fieldPadding = isMobile
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 14, vertical: 10);

    return Container(
      padding: containerPadding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromARGB(255, 221, 221, 221),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phương thức thanh toán',
            style: TextStyle(
              fontSize: headerFontSize,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
              fontFamily: 'Montserrat',
            ),
          ),
          SizedBox(height: isMobile ? 8.0 : 10.0),
          // ✅ Card dạng input field - click để hiện PaymentMethodDialog
          InkWell(
            onTap: () => _showPaymentMethodDialog(context, state),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: fieldPadding,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Row(
                children: [
                  if (selectedMethodName.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Icon(
                        selectedIcon,
                        size: iconSize,
                        color: selectedColor,
                      ),
                    ),
                    SizedBox(width: isMobile ? 10.0 : 12.0),
                  ],
                  Expanded(
                    child: Text(
                      selectedMethodName.isNotEmpty
                          ? selectedMethodName
                          : 'Chọn phương thức thanh toán',
                      style: TextStyle(
                        fontSize: methodFontSize,
                        fontWeight: FontWeight.w600,
                        color: selectedMethodName.isNotEmpty
                            ? const Color(0xFF484848)
                            : const Color(0xFFB0B0B0),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: isMobile ? 18 : 20,
                    color: const Color(0xFF9CA3AF),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
