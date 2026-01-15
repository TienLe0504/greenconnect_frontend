import 'package:flutter/material.dart';
import 'package:green_connect/features/17_Product_hint/form_product_hint.dart';
import 'package:green_connect/features/11_footer/Footer.dart';

class FormHistoryOrder extends StatefulWidget {
  const FormHistoryOrder({Key? key}) : super(key: key);

  @override
  State<FormHistoryOrder> createState() => _FormHistoryOrderState();
}

class _FormHistoryOrderState extends State<FormHistoryOrder> {
  late ScrollController _scrollController;
  bool _showProductHint = false; // ✅ Track khi scroll hết

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Check if scroll hết lịch sử đơn hàng
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      // Nếu scroll gần cuối (90%), hiển thị product hint
      final shouldShow = maxScroll > 0 && currentScroll >= (maxScroll * 0.9);

      if (shouldShow != _showProductHint) {
        setState(() {
          _showProductHint = shouldShow;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lịch sử đơn hàng',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Lịch sử đơn hàng của bạn sẽ được hiển thị tại đây',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ✅ Chỉ hiển thị khi scroll gần cuối (90%)
          if (_showProductHint) const FormProductHint(),

          const Footer(),
        ],
      ),
    );
  }
}
