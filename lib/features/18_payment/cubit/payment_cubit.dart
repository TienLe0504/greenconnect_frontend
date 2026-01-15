// lib/features/18_payment/cubit/payment_cubit.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import '../models/payment_model.dart';
import '../models/cart_item.dart';
import '../services/payment_cache_service.dart';
import '../services/shipping_fee_service.dart';
import '../utils/delivery_date_calculator.dart';
import 'payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  final AuthCubit _authCubit;
  final PaymentCacheService _cacheService = PaymentCacheService();
  final ShippingFeeService _shippingFeeService = ShippingFeeService();
  StreamSubscription<AuthState>? _authSubscription;

  PaymentCubit(this._authCubit) : super(PaymentInitial()) {
    // ✅ Lắng nghe AuthCubit để update loyalty points khi có thay đổi
    _authSubscription = _authCubit.stream.listen((authState) {
      if (authState is AuthAuthenticated && state is PaymentLoaded) {
        final currentState = state as PaymentLoaded;
        final newPoints = authState.user.loyaltyPoints.toInt();

        // ✅ Chỉ update nếu points thực sự thay đổi
        if (currentState.availablePoints != newPoints) {
          debugPrint(
            '💰 [PaymentCubit] AuthCubit loyalty points changed: ${currentState.availablePoints} → $newPoints',
          );

          // ✅ Emit state mới với loyalty points được cập nhật
          emit(currentState.copyWith(availablePoints: newPoints));
        }
      }
    });
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }

  // Khởi tạo trang thanh toán
  Future<void> initializePayment({
    required double subtotal,
    List<dynamic>? cartItems,
    Address? defaultAddress,
    int availablePoints = 0,
    MembershipDiscount? membershipTier,
  }) async {
    try {
      emit(PaymentLoading());

      // ✅ 1. Kiểm tra cache trước (cho trường hợp F5/reload)
      List<dynamic>? finalCartItems = cartItems;
      if (cartItems == null || cartItems.isEmpty) {
        final cachedItems = await _cacheService.getCartItems();
        if (cachedItems != null && cachedItems.isNotEmpty) {
          finalCartItems = cachedItems;
          debugPrint(
            '✅ [PaymentCubit] Restored ${cachedItems.length} cart items from cache',
          );
        }
      } else {
        // Lưu cart items vào cache cho lần sau
        await _cacheService.saveCartItems(cartItems);
      }

      // ✅ 2. Adapter: Load địa chỉ mặc định và payment method từ AuthCubit
      Address? deliveryAddress = defaultAddress;
      String? preferredPayment;

      final authState = _authCubit.state;
      if (authState is AuthAuthenticated) {
        final userData = authState.user;

        // Load địa chỉ mặc định
        if (deliveryAddress == null && userData.addresses != null) {
          for (var addr in userData.addresses!) {
            if (addr is Map && (addr['isDefault'] == true)) {
              deliveryAddress = Address.fromAddressResponse(addr);
              debugPrint(
                '✅ [PaymentCubit] Loaded default address: ${deliveryAddress.id}',
              );
              break;
            }
          }
        }

        // Load payment method mặc định
        preferredPayment = userData.preferredPaymentMethod;
        debugPrint('✅ [PaymentCubit] Preferred payment: $preferredPayment');
      }

      // ✅ 3. Restore cached selections (F5 scenario)
      final cachedAddressId = await _cacheService.getDeliveryAddressId();
      if (cachedAddressId != null &&
          deliveryAddress == null &&
          authState is AuthAuthenticated) {
        final userData = authState.user;
        if (userData.addresses != null) {
          for (var addr in userData.addresses!) {
            if (addr is Map && addr['_id'] == cachedAddressId) {
              deliveryAddress = Address.fromAddressResponse(addr);
              debugPrint(
                '✅ [PaymentCubit] Restored address from cache: $cachedAddressId',
              );
              break;
            }
          }
        }
      }

      final cachedMethodId = await _cacheService.getPaymentMethodId();
      if (cachedMethodId != null) {
        preferredPayment = cachedMethodId == 'cash' ? 'COD' : 'VNPAY';
        debugPrint(
          '✅ [PaymentCubit] Restored payment method from cache: $cachedMethodId',
        );
      }

      // ✅ 4. Tạo selectedPaymentMethod dựa trên preferredPaymentMethod
      // Nếu user có preferredPaymentMethod (COD/VNPAY), dùng nó
      // Nếu không, mặc định là online
      final String initialMethodId;
      if (preferredPayment == 'COD') {
        initialMethodId = 'cash';
      } else if (preferredPayment == 'VNPAY') {
        initialMethodId = 'online';
      } else {
        initialMethodId = 'online'; // Default
      }

      final selectedMethod = PaymentMethod(
        id: initialMethodId,
        name: initialMethodId == 'cash' ? 'Tiền mặt' : 'Thanh toán online',
        description: initialMethodId == 'cash'
            ? 'Thanh toán khi nhận hàng'
            : 'Thanh toán qua VNPAY',
        isSelected: true,
      );

      debugPrint(
        '✅ [PaymentCubit] Selected payment method: ${selectedMethod.id}',
      );

      // Tạo time slots
      final slot1Available = _isTimeSlotAvailable(9);
      final slot2Available = _isTimeSlotAvailable(14);
      final slot3Available = _isTimeSlotAvailable(19);

      final timeSlots = [
        DeliveryTimeSlot(
          id: 'slot1',
          timeRange: '9h - 12h',
          label: 'Sáng hôm nay',
          isAvailable: slot1Available,
          isSelected: slot1Available, // ✅ Selected nếu available
        ),
        DeliveryTimeSlot(
          id: 'slot2',
          timeRange: '14h - 17h',
          label: 'Chiều hôm nay',
          isAvailable: slot2Available,
          isSelected: !slot1Available && slot2Available,
        ),
        DeliveryTimeSlot(
          id: 'slot3',
          timeRange: '19h - 22h',
          label: 'Tối hôm nay',
          isAvailable: slot3Available,
          isSelected: !slot1Available && !slot2Available && slot3Available,
        ),
      ];

      // ✅ Validate time slots
      if (timeSlots.isEmpty) {
        throw Exception('Không có khung giờ giao hàng');
      }

      // ✅ Tính số lượng items từ finalCartItems
      int cartCount = 0;
      if (finalCartItems != null && finalCartItems.isNotEmpty) {
        debugPrint(
          '📦 [PaymentCubit] Processing ${finalCartItems.length} cart items',
        );
        for (final item in finalCartItems) {
          try {
            // ✅ FIXED FOR WEB RELEASE: Không dùng runtimeType.toString() vì bị minify
            if (item is Map) {
              // Map từ JSON
              final rawQty = item['quantity'];
              int qty = 1;
              if (rawQty is int) {
                qty = rawQty;
              } else if (rawQty is num) {
                qty = rawQty.toInt();
              } else if (rawQty != null) {
                qty = int.tryParse(rawQty.toString()) ?? 1;
              }
              cartCount += qty;
              debugPrint('  ✅ Map: ${item['name']} x$qty');
            } else if (item != null) {
              // CartItem class - access via dynamic
              final dynamic dynItem = item;
              int qty = 1;
              try {
                final rawQty = dynItem.quantity;
                if (rawQty is int) {
                  qty = rawQty;
                } else if (rawQty is num) {
                  qty = rawQty.toInt();
                } else if (rawQty != null) {
                  qty = int.tryParse(rawQty.toString()) ?? 1;
                }
              } catch (e) {
                debugPrint('    ⚠️ Error parsing quantity: $e');
              }
              cartCount += qty;
              debugPrint('  ✅ CartItem: ${dynItem.name} x$qty');
            }
          } catch (e) {
            debugPrint('❌ Lỗi tính số lượng item: $e');
          }
        }
      }

      debugPrint(
        '📊 [PaymentCubit] Subtotal: ₫$subtotal, CartCount: $cartCount',
      );

      // Tính toán giá
      final tax = subtotal * 0.1; // 10% thuế
      final shippingFee = 0.0; // Có thể tính theo địa chỉ
      final total = subtotal + tax + shippingFee;

      final pricing = PricingBreakdown(
        subtotal: subtotal,
        tax: tax,
        shippingFee: shippingFee,
        total: total,
      );

      // ✅ Lấy slot được selected (luôn có 1 slot được selected)
      final selectedSlot = timeSlots.firstWhere(
        (t) => t.isSelected,
        orElse: () => timeSlots.first,
      );

      // ✅ 5. Restore cached points and vouchers
      final cachedPoints = await _cacheService.getAppliedPoints();
      // ⚠️ TODO: Restore full vouchers from cache (for now, empty list)
      // Cache currently stores simplified data, need to fetch full vouchers from API
      final restoredVouchers = <VoucherWithUsageResponse>[];

      if (restoredVouchers.isNotEmpty) {
        debugPrint(
          '✅ [PaymentCubit] Restored ${restoredVouchers.length} vouchers from cache',
        );
      }

      // ✅ 6. Lấy loyalty points mới nhất từ AuthCubit (không dùng parameter cũ)
      int currentAvailablePoints = availablePoints;
      if (authState is AuthAuthenticated) {
        final loyaltyPoints = authState.user.loyaltyPoints;
        currentAvailablePoints = loyaltyPoints.toInt();
        debugPrint(
          '💰 [PaymentCubit] Current loyalty points from AuthCubit: $currentAvailablePoints',
        );
      } else {
        debugPrint(
          '⚠️ [PaymentCubit] User not authenticated, using param points: $availablePoints',
        );
      }

      // ✅ 7. Reset appliedPointValue nếu availablePoints = 0 (user đã dùng hết điểm)
      double finalAppliedPointValue = cachedPoints;
      if (currentAvailablePoints == 0) {
        finalAppliedPointValue = 0;
        debugPrint(
          '🔄 [PaymentCubit] Reset appliedPointValue to 0 (no points available)',
        );
      }

      // ✅ Truyền cartItems (từ param hoặc cache)
      final items = finalCartItems ?? [];
      debugPrint(
        '✅ [PaymentCubit] Using ${items.length} CartItem (from ${cartItems != null ? "param" : "cache"})',
      );

      final loadedState = PaymentLoaded(
        deliveryAddress: deliveryAddress,
        selectedPaymentMethod: selectedMethod,
        selectedTimeSlot: selectedSlot,
        availableTimeSlots: timeSlots,
        pricing: pricing,
        availablePoints:
            currentAvailablePoints, // ✅ Dùng loyalty points mới nhất từ AuthCubit
        membershipTier: membershipTier,
        cartItemCount: cartCount,
        itemsTotal: subtotal,
        cartItems: _convertDynamicToCartItems(items), // ✅ Convert từ properties
        preferredPaymentMethod: preferredPayment,
        appliedPointValue:
            finalAppliedPointValue, // ✅ Reset về 0 nếu availablePoints = 0
        appliedVouchers:
            restoredVouchers, // ✅ Restore vouchers (VoucherModel list)
      );

      emit(loadedState);

      // ✅ Tính phí ship nếu có địa chỉ
      if (deliveryAddress != null) {
        debugPrint('🚚 [PaymentCubit] Calculating initial shipping fee...');
        await _calculateShippingFeeForAddress(deliveryAddress, loadedState);
      } else {
        debugPrint(
          '⚠️  [PaymentCubit] No delivery address, skip shipping fee calculation',
        );
      }
    } catch (e) {
      emit(PaymentError('Lỗi tải trang thanh toán: $e'));
    }
  }

  // Kiểm tra time slot có sẵn không
  bool _isTimeSlotAvailable(int hour) {
    final now = DateTime.now();
    final currentHour = now.hour;

    if (hour == 9) return currentHour < 8;
    if (hour == 14) return currentHour < 13;
    if (hour == 19) return currentHour < 17;

    return false;
  }

  // ✅ Chuyển các loại item khác nhau thành CartItem model
  // ✅ Convert List<dynamic> CartItem từ checkout → List<CartItem> trong payment
  // ✅ CHỈ DÙNG imageUrl - ảnh tải sau, không block UI
  List<CartItem> _convertDynamicToCartItems(List<dynamic>? items) {
    if (items == null || items.isEmpty) {
      debugPrint('⚠️  [PaymentCubit] CartItems rỗng');
      return [];
    }

    print(
      '\n💳 [PaymentCubit] Processing ${items.length} items from checkout...',
    );
    final result = <CartItem>[];
    for (final item in items) {
      try {
        print('  📦 Processing item: ${item.name}');

        // ✅ Extract variantId from different possible sources
        String? variantId;
        try {
          // Try: item.variantId (direct property from CheckOutScreen CartItem)
          if (item.variantId != null) {
            variantId = item.variantId as String?;
            print('    ✅ Got variantId from item.variantId: $variantId');
          }
          // Try: item.productVariant.id (CartItemResponse structure from API)
          else if (item.productVariant != null) {
            variantId = item.productVariant.id as String?;
            print(
              '    ✅ Got variantId from item.productVariant.id: $variantId',
            );
          } else {
            print('    ⚠️ No variantId source found!');
          }
        } catch (e) {
          print('    ❌ Error extracting variantId: $e');
        }

        // ✅ FIXED: Xử lý giá đúng cách - hỗ trợ cả double và num
        double originalPrice = 0.0;
        double? discountPrice;

        try {
          // originalPrice có thể là double, num, hoặc null
          final rawOriginalPrice = item.originalPrice;
          if (rawOriginalPrice is double) {
            originalPrice = rawOriginalPrice;
          } else if (rawOriginalPrice is num) {
            originalPrice = rawOriginalPrice.toDouble();
          } else if (rawOriginalPrice != null) {
            originalPrice = double.tryParse(rawOriginalPrice.toString()) ?? 0.0;
          }
          print(
            '    💰 originalPrice: $originalPrice (from ${rawOriginalPrice.runtimeType})',
          );

          // discountPrice có thể là double, num, hoặc null
          final rawDiscountPrice = item.discountPrice;
          if (rawDiscountPrice is double) {
            discountPrice = rawDiscountPrice;
          } else if (rawDiscountPrice is num) {
            discountPrice = rawDiscountPrice.toDouble();
          } else if (rawDiscountPrice != null) {
            discountPrice = double.tryParse(rawDiscountPrice.toString());
          }
          print(
            '    💰 discountPrice: $discountPrice (from ${rawDiscountPrice?.runtimeType})',
          );
        } catch (e) {
          print('    ❌ Error parsing prices: $e');
        }

        // ✅ FIXED: Ép kiểu quantity an toàn cho Web Release
        int quantity = 1;
        try {
          final rawQty = item.quantity;
          if (rawQty is int) {
            quantity = rawQty;
          } else if (rawQty is num) {
            quantity = rawQty.toInt();
          } else if (rawQty != null) {
            quantity = int.tryParse(rawQty.toString()) ?? 1;
          }
        } catch (e) {
          print('    ⚠️ Error parsing quantity: $e');
        }

        // ✅ FIXED: Ép kiểu stockQuantity an toàn cho Web Release
        int stockQuantity = 0;
        try {
          final rawStock = item.stockQuantity;
          if (rawStock is int) {
            stockQuantity = rawStock;
          } else if (rawStock is num) {
            stockQuantity = rawStock.toInt();
          } else if (rawStock != null) {
            stockQuantity = int.tryParse(rawStock.toString()) ?? 0;
          }
        } catch (e) {
          print('    ⚠️ Error parsing stockQuantity: $e');
        }

        final newCartItem = CartItem(
          id: item.id?.toString() ?? '',
          variantId: variantId, // ⭐ Product variant UUID for order creation
          name: item.name?.toString() ?? 'Unknown',
          imageUrl:
              item.imageUrl?.toString() ?? '', // ✅ Chỉ dùng URL, ảnh tải sau
          originalPrice: originalPrice, // ✅ FIXED: Đã parse đúng cách
          discountPrice: discountPrice, // ✅ FIXED: Đã parse đúng cách
          unit: item.unit?.toString() ?? '',
          quantity: quantity, // ✅ FIXED: Đã parse an toàn
          isSelected: item.isSelected == true, // ✅ FIXED: Boolean safe
          minPurchase: null, // ✅ Simplified - avoid casting issues
          stockQuantity: stockQuantity, // ✅ FIXED: Đã parse an toàn
        );
        result.add(newCartItem);
        print(
          '    ✅ Created CartItem: variantId=${variantId ?? "NULL"}, qty=${newCartItem.quantity}',
        );
      } catch (e) {
        print('    ❌ Error processing item: $e');
      }
    }

    debugPrint(
      '✅ [PaymentCubit] Lấy được ${result.length} CartItem từ checkout',
    );
    return result;
  }

  // Chọn địa chỉ giao hàng
  Future<void> selectDeliveryAddress(Address address) async {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;

      // ✅ Emit ngay với địa chỉ mới (UI update nhanh)
      emit(loaded.copyWith(deliveryAddress: address));

      // ✅ Save to cache
      await _cacheService.saveDeliveryAddressId(address.id);

      // ✅ Tính phí ship async (không block UI)
      await _calculateShippingFeeForAddress(address, loaded);
    }
  }

  // ✅ Tính phí ship dựa trên địa chỉ
  Future<void> _calculateShippingFeeForAddress(
    Address address,
    PaymentLoaded currentState,
  ) async {
    try {
      debugPrint('🚚 [PaymentCubit] Calculating shipping fee for address...');

      // Lấy địa chỉ 63 tỉnh (ưu tiên province63, fallback sang province)
      final province = address.province63 ?? address.province;
      final district = address.district63 ?? address.district;
      final ward = address.ward63 ?? address.ward;

      debugPrint('   Province: $province');
      debugPrint('   District: $district');
      debugPrint('   Ward: $ward');

      // Gọi API tính phí ship
      final result = await _shippingFeeService.calculateShippingFee(
        province: province,
        district: district,
        ward: ward,
      );

      if (result['success'] == true) {
        final fee = result['fee'] as double;
        final distance = result['distance'] as double;
        final message = result['message'] as String;

        debugPrint('✅ [PaymentCubit] Shipping fee: ₫$fee (${distance}km)');
        debugPrint('   Message: $message');

        // ✅ Tính ngày giao dự kiến dựa trên area, transport và distance
        final area = result['area'] as String?;
        final transport = result['transport'] as String?;
        final estimatedDate =
            DeliveryDateCalculator.calculateEstimatedDeliveryDate(
              pickDate: DateTime.now(),
              area: area,
              transport: transport,
              distance: distance,
            );

        if (estimatedDate != null) {
          final formattedDate = DeliveryDateCalculator.formatDeliveryDate(
            estimatedDate,
          );
          final timeRange = DeliveryDateCalculator.getDeliveryTimeRange(
            area: area,
            transport: transport,
            distance: distance,
          );
          debugPrint(
            '📅 [PaymentCubit] Estimated delivery: $formattedDate ($timeRange)',
          );
        }

        // Cập nhật pricing với phí ship mới
        final newPricing = currentState.pricing.copyWith(
          shippingFee: fee,
          total:
              currentState.pricing.subtotal +
              currentState.pricing.tax +
              fee -
              currentState.pricing.discount -
              currentState.appliedPointValue +
              currentState.pricing.tip,
        );

        // Emit state mới với pricing và ngày giao dự kiến đã update
        if (state is PaymentLoaded) {
          emit(
            (state as PaymentLoaded).copyWith(
              pricing: newPricing,
              estimatedDeliveryDate: estimatedDate,
            ),
          );
        }
      } else {
        debugPrint('❌ [PaymentCubit] Failed to calculate shipping fee');
      }
    } catch (e) {
      debugPrint('❌ [PaymentCubit] Error calculating shipping fee: $e');
      // Không emit error, giữ nguyên phí ship = 0
    }
  }

  // Chọn phương thức thanh toán
  void selectPaymentMethod(String methodId) {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;
      final updatedMethods = loaded.selectedPaymentMethod.id != methodId;

      if (updatedMethods) {
        // ✅ Save to cache
        _cacheService.savePaymentMethodId(methodId);
        final newMethod = PaymentMethod(
          id: methodId,
          name: methodId == 'online'
              ? 'Thanh toán online'
              : 'Thanh toán bằng tiền mặt',
          description: methodId == 'online'
              ? 'Thanh toán qua thẻ tín dụng, ví điện tử'
              : 'Thanh toán khi nhận hàng',
          isSelected: true,
        );

        emit(loaded.copyWith(selectedPaymentMethod: newMethod));
      }
    }
  }

  // Chọn time slot
  void selectTimeSlot(String slotId) {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;
      final updatedSlots = loaded.availableTimeSlots.map((slot) {
        return slot.copyWith(isSelected: slot.id == slotId);
      }).toList();

      // ✅ Lấy slot được selected (luôn tồn tại)
      final selectedSlot = updatedSlots.firstWhere(
        (s) => s.isSelected,
        orElse: () => updatedSlots.first,
      );

      emit(
        loaded.copyWith(
          selectedTimeSlot: selectedSlot,
          availableTimeSlots: updatedSlots,
        ),
      );
    }
  }

  // Áp dụng tiền tích lũy (loyalty points)
  // ✅ availablePoints là TIỀN (VD: 500700 = 500.700đ), không phải số điểm
  void applyPoints(int loyaltyPointsAmount) {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;
      // ✅ Sử dụng trực tiếp giá trị tiền, không nhân với 50
      final pointValue = loyaltyPointsAmount.toDouble();

      // ✅ Cập nhật appliedPointValue và emit state mới (kể cả khi points = 0)
      emit(loaded.copyWith(appliedPointValue: pointValue));
      // ✅ Save to cache
      _cacheService.saveAppliedPoints(pointValue);
    }
  }

  // Áp dụng mã khuyến mãi
  void applyPromoCode(String code) {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;
      // TODO: Gọi API để validate promo code
      // Tạm thời giả sử giảm 10%
      final discount = loaded.pricing.subtotal * 0.1;

      final newPricing = loaded.pricing.copyWith(
        discount: discount,
        total:
            loaded.pricing.subtotal +
            loaded.pricing.tax +
            loaded.pricing.shippingFee -
            discount -
            loaded.appliedPointValue +
            loaded.pricing.tip,
      );

      emit(
        loaded.copyWith(
          promoCode: code,
          promoDiscount: discount,
          pricing: newPricing,
        ),
      );
    }
  }

  // ✅ Áp dụng nhiều vouchers cùng lúc (VoucherWithUsageResponse list from API)
  void applyMultipleVouchers(List<VoucherWithUsageResponse> vouchers) {
    debugPrint(
      '💳 [PaymentCubit] applyMultipleVouchers: ${vouchers.length} vouchers',
    );

    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;

      // Tính tổng discount từ tất cả vouchers
      double totalVoucherDiscount = 0;
      for (final voucher in vouchers) {
        // Calculate discount based on voucher type
        double discount = 0;
        if (voucher.voucherType == 'PERCENTAGE') {
          discount = loaded.pricing.subtotal * (voucher.discountValue / 100);
          // Cap by maxDiscountAmount if exists
          if (voucher.maxDiscountAmount != null &&
              discount > voucher.maxDiscountAmount!) {
            discount = voucher.maxDiscountAmount!;
          }
        } else {
          // FIXED_AMOUNT
          discount = voucher.discountValue;
        }
        totalVoucherDiscount += discount;
        debugPrint(
          '  - ${voucher.voucherCode}: ${voucher.discountValue} (${voucher.voucherType}) = ${discount}đ',
        );
      }

      debugPrint('💰 Total voucher discount: $totalVoucherDiscount');

      // Cập nhật pricing
      final newPricing = loaded.pricing.copyWith(
        discount: totalVoucherDiscount,
        total:
            loaded.pricing.subtotal +
            loaded.pricing.tax +
            loaded.pricing.shippingFee -
            totalVoucherDiscount -
            loaded.appliedPointValue +
            loaded.pricing.tip,
      );

      debugPrint('📤 Emit new state with ${vouchers.length} applied vouchers');
      emit(
        loaded.copyWith(
          promoDiscount: totalVoucherDiscount,
          pricing: newPricing,
          appliedVouchers: vouchers,
        ),
      );
      // ✅ Save to cache (voucher IDs for restore)
      _cacheService.saveAppliedPromos(
        vouchers
            .map(
              (v) => {
                'id': v.id,
                'code': v.voucherCode,
                'type': v.voucherType,
                'value': v.discountValue,
              },
            )
            .toList(),
      );
    } else {
      debugPrint('❌ State không phải PaymentLoaded: ${state.runtimeType}');
    }
  }

  // Thêm tip
  void addTip(double tipAmount) {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;
      final newPricing = loaded.pricing.copyWith(
        tip: tipAmount,
        total:
            loaded.pricing.subtotal +
            loaded.pricing.tax +
            loaded.pricing.shippingFee -
            loaded.pricing.discount -
            loaded.appliedPointValue +
            tipAmount,
      );

      emit(loaded.copyWith(pricing: newPricing));
    }
  }

  // ✅ Cập nhật ghi chú từ khách hàng
  void updateCustomerNote(String note) {
    if (state is PaymentLoaded) {
      final loaded = state as PaymentLoaded;
      emit(loaded.copyWith(customerNote: note));
      debugPrint(
        '✅ [PaymentCubit] Customer note updated: ${note.isEmpty ? "(empty)" : note}',
      );
    }
  }

  // Xử lý đặt hàng
  Future<void> placeOrder() async {
    try {
      emit(PaymentProcessing());

      // TODO: Gọi API để xử lý đặt hàng
      await Future.delayed(const Duration(seconds: 2));

      final orderId = 'ORDER${DateTime.now().millisecondsSinceEpoch}';

      // ✅ Clear payment cache after successful order
      await _cacheService.clearPaymentCache();
      debugPrint('✅ [PaymentCubit] Payment cache cleared after order $orderId');

      emit(PaymentSuccess(orderId));
    } catch (e) {
      emit(PaymentError('Lỗi đặt hàng: $e'));
    }
  }
}
