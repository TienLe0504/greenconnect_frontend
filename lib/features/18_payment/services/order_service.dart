// lib/features/18_payment/services/order_service.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/orders/orders_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/user/user_repository.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../cubit/payment_state.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/order_success_mobile.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/payment_webview.dart';
import 'package:green_connect/features/18_payment/screens/order_success_screen.dart';

class OrderService {
  static Future<void> createOrder(
    BuildContext context,
    PaymentLoaded state,
  ) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF10B981)),
        ),
      );

      // Get user info
      final authState = context.read<AuthCubit>().state;
      if (authState is! AuthAuthenticated) {
        Navigator.pop(context);
        _showErrorDialog(context, 'Vui lòng đăng nhập để đặt hàng');
        return;
      }

      // Validate delivery address
      if (state.deliveryAddress == null) {
        Navigator.pop(context);
        _showErrorDialog(context, 'Vui lòng chọn địa chỉ giao hàng');
        return;
      }

      // Validate delivery date
      if (state.estimatedDeliveryDate == null) {
        Navigator.pop(context);
        _showErrorDialog(context, 'Không thể xác định ngày giao hàng');
        return;
      }

      // Calculate totals (round all values to avoid VNPay error 71)
      final subtotal = state.pricing.subtotal.roundToDouble();
      final tax = (subtotal * 0.1).roundToDouble();
      final shippingFee = state.pricing.shippingFee.roundToDouble();

      // Calculate rank discount
      final rankDiscount = _calculateRankDiscount(
        authState,
        subtotal,
      ).roundToDouble();

      // Calculate membership discount
      double membershipDiscount = 0;
      if (state.membershipTier != null) {
        membershipDiscount =
            (subtotal * (state.membershipTier!.discountPercent) / 100)
                .roundToDouble();
      }

      // Calculate total voucher discount from VoucherModel list
      double totalVoucherDiscount = 0;
      for (final voucher in state.appliedVouchers) {
        // Calculate based on voucher type
        if (voucher.voucherType == 'PERCENTAGE') {
          double discount = (subtotal * (voucher.discountValue / 100))
              .roundToDouble();
          if (voucher.maxDiscountAmount != null &&
              discount > voucher.maxDiscountAmount!) {
            discount = voucher.maxDiscountAmount!.roundToDouble();
          }
          totalVoucherDiscount += discount;
        } else {
          totalVoucherDiscount += voucher.discountValue.roundToDouble();
        }
      }

      // Total discount
      final totalDiscount =
          (membershipDiscount +
                  rankDiscount +
                  state.appliedPointValue +
                  totalVoucherDiscount)
              .roundToDouble();

      // Total payment (MUST be integer for VNPay - no decimal places)
      // ✅ If COD and total < 0 → set to 0 (server validation requires non-negative)
      final rawTotalPayment = (subtotal + tax + shippingFee - totalDiscount)
          .roundToDouble();
      final isCOD = state.selectedPaymentMethod.id.toLowerCase() == 'cash';
      final totalPayment = (isCOD && rawTotalPayment < 0)
          ? 0.0
          : rawTotalPayment;

      // ✅ Validate: Ensure all financial values are integers (no .5 decimals)
      print('\n💰 [OrderService] Financial values validation:');
      print('  Subtotal: $subtotal (rounded)');
      print('  Tax: $tax (rounded)');
      print('  Shipping: $shippingFee (rounded)');
      print('  Rank Discount: $rankDiscount (rounded)');
      print('  Membership Discount: $membershipDiscount (rounded)');
      print('  Voucher Discount: $totalVoucherDiscount (rounded)');
      print('  Total Discount: $totalDiscount (rounded)');
      print('  Total Payment: $totalPayment (rounded)');
      print('  ✅ All values are integers for VNPay');

      // Build order items from CartItem objects matching OrderItemRequest format
      final orderItems = state.cartItems.map((item) {
        // Calculate discount percentage if applicable
        double? discountPercentage;
        if (item.discountPrice != null && item.originalPrice > 0) {
          discountPercentage =
              ((item.originalPrice - item.discountPrice!) /
                  item.originalPrice) *
              100;
        }

        return {
          'productVariantId':
              item.variantId ??
              item.id, // UUID - Required (use variantId if available, fallback to id)
          'quantity': item.quantity, // Integer - Required (min: 1, max: 999)
          // Optional snapshot fields (server can auto-fill)
          'productName': item.name,
          'productImageUrl': item.imageUrl,
          'unit': item.unit,
          'originalPricePerUnit': item.originalPrice
              .roundToDouble(), // BigDecimal (rounded)
          'sellingPricePerUnit': item.finalPrice
              .roundToDouble(), // BigDecimal (rounded)
          'discountPercentage': discountPercentage
              ?.roundToDouble(), // BigDecimal (0-100, rounded)
        };
      }).toList();

      // Extract voucher IDs from appliedVouchers (VoucherModel list)
      print('\n🎟️ [OrderService] Processing vouchers:');
      print('  Applied vouchers count: ${state.appliedVouchers.length}');

      final voucherIds = <String>[];
      for (final voucher in state.appliedVouchers) {
        print(
          '    - Code: ${voucher.voucherCode}, Type: ${voucher.voucherType}, ID: ${voucher.id}',
        );
        print(
          '      Discount: ${voucher.discountValue}, Max: ${voucher.maxDiscountAmount ?? "N/A"}',
        );
        voucherIds.add(voucher.id); // VoucherModel always has id
        print('      ✅ Added voucher ID: ${voucher.id}');
      }

      print(
        '  📋 Final voucherIds list: $voucherIds (${voucherIds.length} vouchers)',
      );

      // Build order request matching Java backend format
      final orderData = {
        'voucherIds': voucherIds, // List<UUID>
        'recipientName':
            state.deliveryAddress!.fullName, // From Address.fullName
        'recipientPhone': state
            .deliveryAddress!
            .phoneNumber, // From Address.phoneNumber (non-nullable)
        'deliveryAddress': state
            .deliveryAddress!
            .fullAddress, // Use Address.fullAddress getter
        'customerNote':
            state.deliveryAddress!.instructions ??
            '', // ✅ Delivery instructions from address
        'deliveryDate': state.estimatedDeliveryDate!.toIso8601String().split(
          'T',
        )[0], // LocalDate format: YYYY-MM-DD
        'orderItems': orderItems,
        'totalProductMoney': subtotal, // BigDecimal
        'shippingFee': shippingFee, // BigDecimal
        'discountAmount': totalDiscount, // BigDecimal
        'tax': tax, // BigDecimal
        'totalPayment': totalPayment, // BigDecimal
        'paymentMethod': state.selectedPaymentMethod.id == 'cash'
            ? 'COD'
            : 'VNPAY', // PaymentMethod enum - COD or VIETQR
        'loyaltyPoints': state.appliedPointValue, // BigDecimal - points used
        'rankPoints': rankDiscount, // BigDecimal - rank discount amount
      };

      print('\n📤 [OrderService] Sending order to API:');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('  voucherIds: $voucherIds (${voucherIds.length} items)');
      print('  recipientName: ${orderData['recipientName']}');
      print('  recipientPhone: ${orderData['recipientPhone']}');
      print('  deliveryAddress: ${orderData['deliveryAddress']}');
      print('  deliveryDate: ${orderData['deliveryDate']}');
      final items = orderData['orderItems'] as List?;
      print('  orderItems: ${items?.length ?? 0} items');
      if (items != null) {
        for (int i = 0; i < items.length; i++) {
          final item = items[i] as Map<String, dynamic>;
          print('    [$i] productVariantId: ${item['productVariantId']}');
          print('        productName: ${item['productName']}');
          print('        quantity: ${item['quantity']}');
        }
      }
      print('  totalProductMoney: ${orderData['totalProductMoney']}');
      print('  shippingFee: ${orderData['shippingFee']}');
      print('  discountAmount: ${orderData['discountAmount']}');
      print('  tax: ${orderData['tax']}');
      print('  totalPayment: ${orderData['totalPayment']}');
      print('  paymentMethod: ${orderData['paymentMethod']}');
      print('  loyaltyPoints: ${orderData['loyaltyPoints']}');
      print('  rankPoints: ${orderData['rankPoints']}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      // 🔀 Kiểm tra phương thức thanh toán
      final isOnlinePayment = state.selectedPaymentMethod.id == 'online';

      if (isOnlinePayment) {
        // 💳 THANH TOÁN ONLINE - VNPay
        print('\n💳 [OrderService] Creating VNPay order...');

        final vnpayResult = await context.read<OrdersCubit>().createVnpayOrder(
          orderData,
        );

        // Close loading dialog
        if (context.mounted) {
          Navigator.pop(context);
        }

        if (vnpayResult != null &&
            vnpayResult['paymentUrl'] != null &&
            vnpayResult['orderId'] != null) {
          print('✅ [OrderService] VNPay payment URL received');
          print('  Order ID: ${vnpayResult['orderId']}');
          print('  Order Code: ${vnpayResult['orderCode']}');
          print('  Payment URL: ${vnpayResult['paymentUrl']}');

          // ✅ Kiểm tra nền tảng để mở VNPay
          if (context.mounted) {
            if (kIsWeb) {
              // 🖥️ WEB: Mở trong browser tab mới
              print(
                '🖥️ [OrderService] Platform: Web - Opening VNPay in browser',
              );
              await _openVnpayPayment(
                context,
                vnpayResult['paymentUrl'] as String,
                vnpayResult['orderId'] as String,
              );
            } else {
              // 📱 MOBILE: Mở WebView
              print(
                '📱 [OrderService] Platform: Mobile - Opening VNPay in WebView',
              );
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PaymentWebView(
                    paymentUrl: vnpayResult['paymentUrl'] as String,
                    orderId: vnpayResult['orderId'] as String,
                    orderCode: vnpayResult['orderCode'] as String?,
                  ),
                ),
              );
            }
          }
        } else {
          if (context.mounted) {
            _showErrorDialog(
              context,
              'Không thể tạo đơn hàng VNPay. Vui lòng thử lại.',
            );
          }
        }
      } else {
        // 💵 THANH TOÁN COD
        print('\n💵 [OrderService] Creating COD order...');

        final result = await context.read<OrdersCubit>().createOrder(orderData);

        // Close loading dialog
        if (context.mounted) {
          Navigator.pop(context);
        }

        if (result != null) {
          debugPrint('✅ Order created successfully: $result');

          // ✅ Cập nhật loyalty points và total payment amount mới nhất
          if (context.mounted) {
            debugPrint(
              '🔄 [OrderService] Starting loyalty info update for user: ${authState.user.id}',
            );
            await _updateUserLoyaltyInfo(context, authState.user.id);
            debugPrint('✅ [OrderService] Loyalty info update completed');
          } else {
            debugPrint(
              '⚠️ [OrderService] Context not mounted, skip loyalty update',
            );
          }

          // Navigate to success page
          if (context.mounted) {
            // ✅ Kiểm tra nền tảng: web hay mobile
            if (kIsWeb) {
              // 🖥️ Web: Use GoRouter
              debugPrint('🖥️ [OrderService] Platform: Web - Using GoRouter');
              try {
                context.go('/order-success', extra: result);
              } catch (e) {
                debugPrint('❌ [OrderService] GoRouter error: $e');
                // Fallback: Use Navigator if GoRouter fails
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderSuccessScreen(orderData: result),
                  ),
                );
              }
            } else {
              // 📱 Mobile: Show fullscreen dialog
              debugPrint(
                '📱 [OrderService] Platform: Mobile - Show success dialog',
              );
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => WillPopScope(
                  onWillPop: () async => false, // Prevent back button
                  child: OrderSuccessMobile(
                    orderData: result,
                    onBackToHome: () {
                      // Close dialog and pop all payment screens
                      Navigator.of(dialogContext).pop(); // Close dialog
                      Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst); // Back to home
                    },
                  ),
                ),
              );
            }
          }
        } else {
          if (context.mounted) {
            _showErrorDialog(
              context,
              'Không thể tạo đơn hàng. Vui lòng thử lại.',
            );
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error creating order: $e');

      // Close loading dialog if still showing
      if (context.mounted) {
        Navigator.pop(context);
        _showErrorDialog(context, 'Có lỗi xảy ra: ${e.toString()}');
      }
    }
  }

  static double _calculateRankDiscount(
    AuthAuthenticated authState,
    double subtotal,
  ) {
    final totalPaymentAmount = authState.user.totalPaymentAmount ?? 0.0;

    if (totalPaymentAmount >= 15000000) {
      return subtotal * 0.015; // 1.5%
    } else if (totalPaymentAmount >= 5000000) {
      return subtotal * 0.005; // 0.5%
    }
    return 0;
  }

  /// 💰 Cập nhật loyalty info mới nhất từ API và cache
  static Future<void> _updateUserLoyaltyInfo(
    BuildContext context,
    String userId,
  ) async {
    try {
      print('🔄 [OrderService] Fetching latest loyalty info for user: $userId');

      // ✅ Delay nhỏ để đảm bảo backend đã update xong
      await Future.delayed(const Duration(milliseconds: 500));
      print('⏱️ [OrderService] Waited 500ms for backend to process order');

      final userRepository = UserRepository();
      final response = await userRepository.getUserLoyaltyInfo(userId);

      if (response.success && response.data != null) {
        final loyaltyPoints = response.data!['loyaltyPoints'] ?? 0.0;
        final totalPaymentAmount = response.data!['totalPaymentAmount'] ?? 0.0;

        print('✅ [OrderService] Loyalty info fetched from API:');
        print('  Loyalty Points: $loyaltyPoints');
        print('  Total Payment: $totalPaymentAmount');

        // ✅ Cập nhật vào AuthCubit (memory cache)
        if (context.mounted) {
          print(
            '📝 [OrderService] Updating AuthCubit with new loyalty info...',
          );
          await context.read<AuthCubit>().updateUserLoyaltyInfo(
            loyaltyPoints: loyaltyPoints,
            totalPaymentAmount: totalPaymentAmount,
          );
          print('✅ [OrderService] AuthCubit updated');
        }

        // ✅ Cập nhật vào Secure Storage (persistent cache)
        print('💾 [OrderService] Updating AuthCacheService...');
        final authCacheService = AuthCacheService();
        await authCacheService.updateLoyaltyInfo(
          loyaltyPoints: loyaltyPoints,
          totalPaymentAmount: totalPaymentAmount,
        );
        print('✅ [OrderService] AuthCacheService updated');

        print('💾 [OrderService] Loyalty info saved to cache');

        // ✅ Verify update by reading back from cache
        final verifyLoginData = await authCacheService.getLoginData();
        if (verifyLoginData != null) {
          print('🔍 [OrderService] Verification - Cache read back:');
          print('  Loyalty Points: ${verifyLoginData.data.user.loyaltyPoints}');
          print(
            '  Total Payment: ${verifyLoginData.data.user.totalPaymentAmount}',
          );
        }
      } else {
        print(
          '❌ [OrderService] Failed to fetch loyalty info: ${response.message}',
        );
      }
    } catch (e) {
      print('❌ [OrderService] Error updating loyalty info: $e');
    }
  }

  /// 💳 Mở VNPay payment URL (Cross-platform)
  static Future<void> _openVnpayPayment(
    BuildContext context,
    String paymentUrl,
    String orderId,
  ) async {
    print('\n💳 [OrderService] Opening VNPay payment...');
    print('  Payment URL: $paymentUrl');
    print('  Order ID: $orderId');

    try {
      // ✅ Lưu orderId vào SharedPreferences (đa nền tảng)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vnpay_order_id', orderId);
      print('  💾 Saved orderId to SharedPreferences');

      // ✅ Mở URL bằng url_launcher (hỗ trợ Web, Mobile, Desktop)
      final uri = Uri.parse(paymentUrl);

      // ⚠️ Cảnh báo: Nếu URL chứa localhost, sẽ không hoạt động trên mobile thật
      if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
        print(
          '⚠️ WARNING: VNPay URL contains localhost - may not work on physical devices!',
        );
        print('   Consider using Ngrok for mobile testing.');
      }

      // 🚀 Launch URL - Bỏ qua canLaunchUrl để tránh false negative trên một số thiết bị
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, // Mở trong browser/app riêng
        );

        if (launched) {
          print('✅ Opened VNPay payment URL successfully');
        } else {
          print('⚠️ launchUrl returned false but no exception thrown');
        }
      } catch (launchError) {
        print('❌ launchUrl failed: $launchError');
        throw Exception('Không thể mở trình duyệt: $launchError');
      }
    } catch (e) {
      print('❌ Error opening VNPay: $e');
      if (context.mounted) {
        _showErrorDialog(
          context,
          'Không thể mở trang thanh toán VNPay.\n\n'
          'Chi tiết: ${e.toString()}\n\n'
          'Vui lòng kiểm tra:\n'
          '• Kết nối Internet\n'
          '• Cài đặt trình duyệt trên thiết bị',
        );
      }
    }
  }

  static void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          '⚠️ Lỗi',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Montserrat'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Đóng',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
