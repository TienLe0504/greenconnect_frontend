// lib/features/18_payment/services/payment_cache_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service để cache payment session (cart items, địa chỉ đang chọn, payment method)
/// Giúp phục hồi state sau khi F5/reload browser
class PaymentCacheService {
  static const String _keyCartItems = 'payment_cart_items';
  static const String _keyDeliveryAddressId = 'payment_delivery_address_id';
  static const String _keyPaymentMethodId = 'payment_method_id';
  static const String _keyAppliedPoints = 'payment_applied_points';
  static const String _keyAppliedPromos = 'payment_applied_promos';

  /// Lưu cart items vào cache
  Future<void> saveCartItems(List<dynamic> cartItems) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Convert cart items to JSON
      final jsonList = cartItems.map((item) {
        if (item is Map) {
          return item;
        } else {
          // Nếu là object, convert sang Map
          return {
            'id': item.id ?? '',
            'name': item.name ?? '',
            'imageUrl': item.imageUrl ?? '',
            'originalPrice': item.originalPrice ?? 0.0,
            'discountPrice': item.discountPrice,
            'quantity': item.quantity ?? 1,
            'unit': item.unit ?? 'kg',
          };
        }
      }).toList();

      await prefs.setString(_keyCartItems, jsonEncode(jsonList));
      print('✅ [PaymentCache] Saved ${cartItems.length} cart items');
    } catch (e) {
      print('❌ [PaymentCache] Error saving cart items: $e');
    }
  }

  /// Lấy cart items từ cache
  Future<List<Map<String, dynamic>>?> getCartItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_keyCartItems);

      if (jsonString == null || jsonString.isEmpty) {
        return null;
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      final items = jsonList
          .map((item) => item as Map<String, dynamic>)
          .toList();

      print('✅ [PaymentCache] Loaded ${items.length} cart items from cache');
      return items;
    } catch (e) {
      print('❌ [PaymentCache] Error loading cart items: $e');
      return null;
    }
  }

  /// Lưu delivery address ID đang chọn
  Future<void> saveDeliveryAddressId(String addressId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyDeliveryAddressId, addressId);
      print('✅ [PaymentCache] Saved delivery address ID: $addressId');
    } catch (e) {
      print('❌ [PaymentCache] Error saving address ID: $e');
    }
  }

  /// Lấy delivery address ID
  Future<String?> getDeliveryAddressId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyDeliveryAddressId);
    } catch (e) {
      print('❌ [PaymentCache] Error loading address ID: $e');
      return null;
    }
  }

  /// Lưu payment method ID đang chọn
  Future<void> savePaymentMethodId(String methodId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPaymentMethodId, methodId);
      print('✅ [PaymentCache] Saved payment method: $methodId');
    } catch (e) {
      print('❌ [PaymentCache] Error saving payment method: $e');
    }
  }

  /// Lấy payment method ID
  Future<String?> getPaymentMethodId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyPaymentMethodId);
    } catch (e) {
      print('❌ [PaymentCache] Error loading payment method: $e');
      return null;
    }
  }

  /// Lưu applied points
  Future<void> saveAppliedPoints(double pointValue) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyAppliedPoints, pointValue);
      print('✅ [PaymentCache] Saved applied points: $pointValue');
    } catch (e) {
      print('❌ [PaymentCache] Error saving applied points: $e');
    }
  }

  /// Lấy applied points
  Future<double> getAppliedPoints() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_keyAppliedPoints) ?? 0.0;
    } catch (e) {
      print('❌ [PaymentCache] Error loading applied points: $e');
      return 0.0;
    }
  }

  /// Lưu applied promos
  Future<void> saveAppliedPromos(List<Map<String, dynamic>> promos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAppliedPromos, jsonEncode(promos));
      print('✅ [PaymentCache] Saved ${promos.length} applied promos');
    } catch (e) {
      print('❌ [PaymentCache] Error saving applied promos: $e');
    }
  }

  /// Lấy applied promos
  Future<List<Map<String, dynamic>>> getAppliedPromos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_keyAppliedPromos);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => item as Map<String, dynamic>).toList();
    } catch (e) {
      print('❌ [PaymentCache] Error loading applied promos: $e');
      return [];
    }
  }

  /// Xóa toàn bộ payment cache (sau khi hoàn tất đơn hàng hoặc cancel)
  Future<void> clearPaymentCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyCartItems);
      await prefs.remove(_keyDeliveryAddressId);
      await prefs.remove(_keyPaymentMethodId);
      await prefs.remove(_keyAppliedPoints);
      await prefs.remove(_keyAppliedPromos);
      print('✅ [PaymentCache] Cleared all payment cache');
    } catch (e) {
      print('❌ [PaymentCache] Error clearing cache: $e');
    }
  }

  /// Kiểm tra có payment session đang tồn tại không
  Future<bool> hasActivePaymentSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_keyCartItems);
    } catch (e) {
      return false;
    }
  }
}
