import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/widgets/address_list_dialog.dart';
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository_impl.dart';
import 'package:green_connect/features/18_payment/cubit/payment_cubit.dart';
import 'package:green_connect/features/18_payment/cubit/payment_state.dart';
import 'package:green_connect/features/13_account/Profile/services/address_converter.dart';

class DeliveryInfoSectionMobile extends StatefulWidget {
  final PaymentLoaded state;

  const DeliveryInfoSectionMobile({Key? key, required this.state})
    : super(key: key);

  @override
  State<DeliveryInfoSectionMobile> createState() =>
      _DeliveryInfoSectionMobileState();
}

class _DeliveryInfoSectionMobileState extends State<DeliveryInfoSectionMobile> {
  String? _address34Display;

  @override
  void initState() {
    super.initState();
    _loadAddress34Display();
  }

  @override
  void didUpdateWidget(covariant DeliveryInfoSectionMobile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload when delivery address changes
    if (widget.state.deliveryAddress != oldWidget.state.deliveryAddress) {
      _loadAddress34Display();
    }
  }

  /// Load địa chỉ 34 tỉnh từ mapping 63→34
  Future<void> _loadAddress34Display() async {
    final address = widget.state.deliveryAddress;
    if (address == null) {
      setState(() => _address34Display = null);
      return;
    }

    // Nếu địa chỉ là 34 tỉnh (isPreMerge = false) thì không cần convert
    if (!address.isPreMerge) {
      // Đã là 34 tỉnh - hiển thị địa chỉ 63 đã lưu (nếu có)
      if (address.province63 != null && address.ward63 != null) {
        final parts = <String>[
          if (address.ward63?.isNotEmpty == true) address.ward63!,
          if (address.district63?.isNotEmpty == true) address.district63!,
          if (address.province63?.isNotEmpty == true) address.province63!,
        ];
        setState(() => _address34Display = '(63 tỉnh: ${parts.join(", ")})');
      } else {
        setState(() => _address34Display = null);
      }
      return;
    }

    // Địa chỉ là 63 tỉnh - convert sang 34 tỉnh
    try {
      final converted = await AddressConverter.convertFrom63To34(
        provinceCode63: address.provinceCode ?? '',
        districtCode63: address.districtCode ?? '',
        wardCode63: address.wardCode ?? '',
        provinceName63: address.province,
        districtName63: address.district,
        wardName63: address.ward,
      );

      if (converted != null && mounted) {
        // Hiển thị dạng "(34 tỉnh: Phường X, Tỉnh Y)"
        final parts = <String>[
          if (converted.wardName63.isNotEmpty) converted.wardName63,
          if (converted.provinceName63.isNotEmpty) converted.provinceName63,
        ];
        setState(() => _address34Display = '(34 tỉnh: ${parts.join(", ")})');
      } else {
        setState(() => _address34Display = null);
      }
    } catch (e) {
      debugPrint('⚠️ [DeliveryInfoSectionMobile] Error converting 63→34: $e');
      setState(() => _address34Display = null);
    }
  }

  /// ✅ Mở AddressListDialog để chọn địa chỉ giao hàng (giống web)
  Future<void> _showAddressListDialog(BuildContext context) async {
    final paymentCubit = context.read<PaymentCubit>();

    // ✅ Lấy addresses từ AuthCubit (single source of truth)
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state is! AuthAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để xem địa chỉ'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final currentUser = (authCubit.state as AuthAuthenticated).user;

    // ✅ Cho phép mở dialog ngay cả khi chưa có địa chỉ (để thêm mới)
    final hasAddresses =
        currentUser.addresses != null && currentUser.addresses!.isNotEmpty;

    // ✅ Tạo UserProfileCubit tạm thời để handle address operations
    final userProfileCubit = UserProfileCubit(
      authRepository: AuthRepositoryImpl(),
      authCubit: authCubit,
    );

    // Convert addresses từ dynamic sang Address model (có thể rỗng)
    final addresses = hasAddresses
        ? currentUser.addresses!
              .where((addr) => addr is Map)
              .map(
                (addr) =>
                    Address.fromAddressResponse(addr as Map<String, dynamic>),
              )
              .toList()
        : <Address>[];

    await showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: userProfileCubit,
        child: AddressListDialog(
          addresses: addresses,
          onSetDefault: (address) async {
            debugPrint(
              '🔄 [DeliveryInfoMobile] Setting default address: ${address.id}',
            );

            // 1. Update default address trên server + sync cache
            await userProfileCubit.setDefaultAddress(address.id);

            // 2. Broadcast address mới đến PaymentCubit (sẽ tự động tính phí ship)
            await paymentCubit.selectDeliveryAddress(address);

            debugPrint(
              '✅ [DeliveryInfoMobile] Address updated and shipping fee recalculated',
            );
          },
          onDelete: (addressId) async {
            debugPrint('🗑️ [DeliveryInfoMobile] Deleting address: $addressId');

            // ✅ Xóa address qua UserProfileCubit (đã sync cache)
            await userProfileCubit.deleteUserAddress(addressId);

            // Sau khi xóa, kiểm tra xem có còn địa chỉ nào không
            final currentState = authCubit.state;
            if (currentState is AuthAuthenticated) {
              final updatedAddresses = currentState.user.addresses;
              if (updatedAddresses != null && updatedAddresses.isNotEmpty) {
                // Tìm địa chỉ default mới
                for (var addr in updatedAddresses) {
                  if (addr is Map && addr['isDefault'] == true) {
                    final newDefaultAddress = Address.fromAddressResponse(addr);
                    await paymentCubit.selectDeliveryAddress(newDefaultAddress);
                    debugPrint(
                      '✅ [DeliveryInfoMobile] Switched to new default address',
                    );
                    break;
                  }
                }
              }
            }
          },
          onUpdate: (address) async {
            debugPrint(
              '✏️ [DeliveryInfoMobile] Updating address: ${address.id}',
            );
            // ✅ Address đã được update qua AddAddressDialog → UserProfileCubit (đã sync cache)
            // Chỉ cần update PaymentCubit để tính lại phí ship
            await paymentCubit.selectDeliveryAddress(address);
            debugPrint(
              '✅ [DeliveryInfoMobile] Address updated and shipping fee recalculated',
            );
          },
          onAdd: (address) async {
            debugPrint('➕ [DeliveryInfoMobile] Adding new address');
            // ✅ Address đã được tạo qua AddAddressDialog → UserProfileCubit (đã sync cache)
            // Nếu đây là địa chỉ mới được thêm và được set default, update PaymentCubit
            if (address.isDefault) {
              await paymentCubit.selectDeliveryAddress(address);
              debugPrint(
                '✅ [DeliveryInfoMobile] New default address set and shipping fee calculated',
              );
            }
          },
        ),
      ),
    );

    // ✅ SAU KHI DIALOG ĐÓNG: Reload default address từ AuthCubit mới nhất
    debugPrint(
      '🔄 [DeliveryInfoMobile] Dialog closed - syncing latest address to PaymentCubit',
    );
    final latestAuthState = authCubit.state;
    if (latestAuthState is AuthAuthenticated) {
      final latestAddresses = latestAuthState.user.addresses;
      if (latestAddresses != null && latestAddresses.isNotEmpty) {
        // Tìm địa chỉ default
        for (var addr in latestAddresses) {
          if (addr is Map && addr['isDefault'] == true) {
            final defaultAddress = Address.fromAddressResponse(
              addr as Map<String, dynamic>,
            );
            await paymentCubit.selectDeliveryAddress(defaultAddress);
            debugPrint(
              '✅ [DeliveryInfoMobile] PaymentCubit synced with latest default address',
            );
            break;
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Header với icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0EA5E9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF0EA5E9),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Thông tin giao hàng',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ✅ Tên người nhận
          _buildFieldGroup(
            label: 'Tên người nhận',
            value: widget.state.deliveryAddress?.fullName,
            placeholder: 'Ví dụ: Nguyễn Văn A',
          ),
          const SizedBox(height: 10),

          // ✅ Số điện thoại
          _buildFieldGroup(
            label: 'Thông tin liên lạc',
            value: widget.state.deliveryAddress?.phoneNumber,
            placeholder: 'Ví dụ: 0912345678',
          ),
          const SizedBox(height: 10),

          // ✅ Địa chỉ giao hàng
          _buildFieldGroup(
            label: 'Địa chỉ giao hàng',
            value: widget.state.deliveryAddress != null
                ? _buildAddressString(widget.state.deliveryAddress!)
                : null,
            placeholder: 'Ví dụ: 123 Đường Nguyễn Huệ, Quận 1, TPHCM',
            maxLines: 2,
          ),
          // ✅ Hiển thị địa chỉ 34/63 tỉnh mapping (nhỏ, không nổi bật)
          if (_address34Display != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                _address34Display!,
                style: TextStyle(
                  fontSize: 10.0,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),

          // ✅ Hướng dẫn giao hàng
          _buildFieldGroup(
            label: 'Hướng dẫn giao hàng (không bắt buộc)',
            value: widget.state.deliveryAddress?.instructions,
            placeholder: 'Ví dụ: Nhà số 5 cạnh cửa hàng xanh',
          ),
          const SizedBox(height: 10),

          // ✅ Nút chỉnh sửa
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => _showAddressListDialog(context),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF0EA5E9),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: const Text(
                'Chỉnh sửa',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Montserrat',
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldGroup({
    required String label,
    required String? value,
    required String placeholder,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value ?? placeholder,
            style: TextStyle(
              fontSize: 12,
              color: value != null
                  ? const Color(0xFF6B7280)
                  : const Color(0xFFB0B0B0),
              height: 1.5,
              fontFamily: 'Montserrat',
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _buildAddressString(dynamic address) {
    List<String> parts = [];
    if (address.detailAddress != null && address.detailAddress.isNotEmpty) {
      parts.add(address.detailAddress);
    }
    if (address.ward != null && address.ward.isNotEmpty) {
      parts.add(address.ward);
    }
    if (address.district != null && address.district.isNotEmpty) {
      parts.add(address.district);
    }
    if (address.province != null && address.province.isNotEmpty) {
      parts.add(address.province);
    }
    return parts.join(', ');
  }
}
