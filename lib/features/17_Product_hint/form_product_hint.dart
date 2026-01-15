import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/17_Product_hint/cubit/product_hint_cubit.dart';
import 'package:green_connect/features/17_Product_hint/widgets/product_hint_section.dart';

/// Form wrapper cho Product Hint section
/// ✅ Load 15 sản phẩm một lần (KHÔNG infinite scroll)
/// Xuất hiện sau khi scroll hết lịch sử đơn hàng
class FormProductHint extends StatelessWidget {
  const FormProductHint({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductHintCubit(),
      child: const _FormProductHintView(),
    );
  }
}

class _FormProductHintView extends StatelessWidget {
  const _FormProductHintView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(0, 0, 0, 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [ProductHintSection()],
      ),
    );
  }
}
