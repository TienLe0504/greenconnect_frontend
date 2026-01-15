import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/18_payment/cubit/payment_cubit.dart';
import 'package:green_connect/features/18_payment/cubit/payment_state.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/widgets/delivery_info_section_mobile.dart';
import 'package:green_connect/features/18_payment/widgets/payment_method_section.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_time_section.dart';
import 'package:green_connect/features/18_payment/widgets/QuarterCirclePainter.dart';

const Color darkTan = Color(0xFF8B6914);
const Color lightTan = Color(0xFFF4E4A6);
const Color borderColor = Color(0xFF8B6914);
const Color letterColor = Color(0xFF8B6914);

class PaymentLeftSectionMobile extends StatelessWidget {
  final PaymentLoaded state;

  const PaymentLeftSectionMobile({Key? key, required this.state})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaymentCubit, PaymentState>(
      builder: (context, paymentState) {
        if (paymentState is! PaymentLoaded) {
          return const SizedBox.shrink();
        }

        final state = paymentState; // ✅ Lấy state mới nhất từ BlocBuilder

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),

            // ✅ Header với Avatar
            _buildHeader(),
            const SizedBox(height: 16),

            // 1. Thông tin giao hàng (Mobile version - tự động update khi địa chỉ thay đổi)
            DeliveryInfoSectionMobile(state: state),
            const SizedBox(height: 16),

            // 2. Phương thức thanh toán
            PaymentMethodSection(state: state),
            const SizedBox(height: 16),

            // 3. Thời gian giao hàng
            DeliveryTimeSection(state: state),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar "G"
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                painter: QuarterCirclePainter(
                  topLeftColor: darkTan,
                  bottomRightColor: lightTan,
                  topRightColor: darkTan,
                  bottomLeftColor: lightTan,
                ),
                size: const Size(50, 50),
              ),
              const Text(
                'G',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: letterColor,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Title + Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thanh toán',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Cảm ơn bạn đã trở thành thành viên Green Connect',
                style: TextStyle(
                  fontSize: 11,
                  color: Color.fromARGB(255, 102, 62, 3),
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Montserrat',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
