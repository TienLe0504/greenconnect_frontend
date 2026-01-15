// // lib/features/mobilePlaform/4_account/order_mobile.dart/order_boy_mobilde.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
// import 'package:green_connect/features/13_account/form_order/repositories/form_order_repository_impl.dart';
// import 'package:green_connect/features/mobilePlaform/4_account/order_mobile.dart/order_header_mobile.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';
// import 'order_list_mobile.dart';
// import 'order_detail_mobile.dart';

// /// Trang Đơn hàng của tôi cho Mobile Platform
// class OrderScreenMobile extends StatefulWidget {
//   const OrderScreenMobile({super.key});

//   @override
//   State<OrderScreenMobile> createState() => _OrderScreenMobileState();
// }

// class _OrderScreenMobileState extends State<OrderScreenMobile> {
//   String? _selectedOrderId;
//   final ScrollController _listScrollController = ScrollController();
//   final ScrollController _detailScrollController = ScrollController();
//   bool _showBorder = false;

//   @override
//   void initState() {
//     super.initState();
//     _listScrollController.addListener(_onScroll);
//   }

//   void _onScroll() {
//     final showBorder = _listScrollController.offset > 10.0;
//     if (_showBorder != showBorder) {
//       setState(() {
//         _showBorder = showBorder;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _listScrollController.removeListener(_onScroll);
//     _listScrollController.dispose();
//     _detailScrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => FormOrderCubit(
//         repository: FormOrderRepositoryImpl(
//           orderRepository: OrderRepositoryImpl(),
//         ),
//       ),
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: OrderHeaderMobile(showBorder: _showBorder),
//         body: Stack(
//           children: [
//             // Lớp 1: Danh sách đơn hàng
//             RepaintBoundary(
//               child: OrderListMobile(
//                 scrollController: _listScrollController,
//                 onOrderSelected: (orderId) {
//                   setState(() {
//                     _selectedOrderId = orderId;
//                   });
//                 },
//               ),
//             ),

//             // Lớp 2: Chi tiết đơn hàng (hiện khi có order được chọn)
//             AnimatedPositioned(
//               duration: const Duration(milliseconds: 300),
//               curve: Curves.easeInOut,
//               top: _selectedOrderId != null
//                   ? 0
//                   : MediaQuery.of(context).size.height,
//               left: 0,
//               right: 0,
//               bottom: 0,
//               child: _selectedOrderId != null
//                   ? OrderDetailMobile(
//                       orderId: _selectedOrderId!,
//                       scrollController: _detailScrollController,
//                       onClose: () {
//                         setState(() {
//                           _selectedOrderId = null;
//                         });
//                       },
//                     )
//                   : const SizedBox.shrink(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
