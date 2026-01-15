import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/widgets/address_list_dialog.dart';
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository_impl.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import '../utils/responsive_utils.dart';
import 'package:green_connect/features/13_account/Profile/services/address_converter.dart';

class DeliveryInfoSection extends StatefulWidget {
  final PaymentLoaded state;

  const DeliveryInfoSection({Key? key, required this.state}) : super(key: key);

  @override
  State<DeliveryInfoSection> createState() => _DeliveryInfoSectionState();
}

class _DeliveryInfoSectionState extends State<DeliveryInfoSection> {
  String? _address34Display;

  /// ✅ Mở AddressListDialog để chọn địa chỉ giao hàng
  Future<void> _showAddressListDialog(BuildContext context) async {
    debugPrint('🔍 [DeliveryInfoSection] _showAddressListDialog called');

    final paymentCubit = context.read<PaymentCubit>();

    // ✅ Lấy addresses từ AuthCubit (single source of truth)
    AuthCubit? authCubit;
    try {
      authCubit = context.read<AuthCubit>();
    } catch (e) {
      debugPrint('❌ [DeliveryInfoSection] AuthCubit not found in context: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi: Không tìm thấy thông tin xác thực'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (authCubit.state is! AuthAuthenticated) {
      debugPrint('❌ [DeliveryInfoSection] User not authenticated');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để xem địa chỉ'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final currentUser = (authCubit.state as AuthAuthenticated).user;

    // 🔍 DEBUG: Log addresses từ AuthCubit
    debugPrint(
      '🔍 [DeliveryInfoSection] currentUser.addresses = ${currentUser.addresses}',
    );
    debugPrint(
      '🔍 [DeliveryInfoSection] currentUser.addresses?.length = ${currentUser.addresses?.length}',
    );
    debugPrint(
      '🔍 [DeliveryInfoSection] currentUser.addresses?.runtimeType = ${currentUser.addresses?.runtimeType}',
    );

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
              '🔄 [DeliveryInfo] Setting default address: ${address.id}',
            );

            // 1. Update default address trên server + sync cache
            await userProfileCubit.setDefaultAddress(address.id);

            // 2. Broadcast address mới đến PaymentCubit (sẽ tự động tính phí ship)
            await paymentCubit.selectDeliveryAddress(address);

            debugPrint(
              '✅ [DeliveryInfo] Address updated and shipping fee recalculated',
            );
          },
          onDelete: (addressId) async {
            debugPrint('🗑️ [DeliveryInfo] Deleting address: $addressId');

            // ✅ Xóa address qua UserProfileCubit (đã sync cache)
            await userProfileCubit.deleteUserAddress(addressId);

            // Sau khi xóa, kiểm tra xem có còn địa chỉ nào không
            // Nếu địa chỉ bị xóa là địa chỉ đang dùng, cần chọn địa chỉ khác
            final currentState = authCubit!.state;
            if (currentState is AuthAuthenticated) {
              final updatedAddresses = currentState.user.addresses;
              if (updatedAddresses != null && updatedAddresses.isNotEmpty) {
                // Tìm địa chỉ default mới
                for (var addr in updatedAddresses) {
                  if (addr is Map && addr['isDefault'] == true) {
                    final newDefaultAddress = Address.fromAddressResponse(addr);
                    await paymentCubit.selectDeliveryAddress(newDefaultAddress);
                    debugPrint(
                      '✅ [DeliveryInfo] Switched to new default address',
                    );
                    break;
                  }
                }
              }
            }
          },
          onUpdate: (address) async {
            debugPrint('✏️ [DeliveryInfo] Updating address: ${address.id}');
            // ✅ Address đã được update qua AddAddressDialog → UserProfileCubit (đã sync cache)
            // Chỉ cần update PaymentCubit để tính lại phí ship
            await paymentCubit.selectDeliveryAddress(address);
            debugPrint(
              '✅ [DeliveryInfo] Address updated and shipping fee recalculated',
            );
          },
          onAdd: (address) async {
            debugPrint('➕ [DeliveryInfo] Adding new address');
            // ✅ Address đã được tạo qua AddAddressDialog → UserProfileCubit (đã sync cache)
            // Nếu đây là địa chỉ mới được thêm và được set default, update PaymentCubit
            if (address.isDefault) {
              await paymentCubit.selectDeliveryAddress(address);
              debugPrint(
                '✅ [DeliveryInfo] New default address set and shipping fee calculated',
              );
            }
          },
        ),
      ),
    );

    // ✅ SAU KHI DIALOG ĐÓNG: Reload default address từ AuthCubit mới nhất
    debugPrint(
      '🔄 [DeliveryInfo] Dialog closed - syncing latest address to PaymentCubit',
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
              '✅ [DeliveryInfo] PaymentCubit synced with latest default address',
            );
            break;
          }
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAddress34Display();
  }

  @override
  void didUpdateWidget(covariant DeliveryInfoSection oldWidget) {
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
      debugPrint('⚠️ [DeliveryInfoSection] Error converting 63→34: $e');
      setState(() => _address34Display = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final deviceType = ResponsiveUtils.getDeviceType(screenWidth);
    final isMobile = deviceType == DeviceType.mobile;

    final containerPadding = isMobile
        ? const EdgeInsets.all(12)
        : const EdgeInsets.all(16);

    final headerFontSize = isMobile ? 16.0 : 18.0;
    final labelFontSize = isMobile ? 13.0 : 14.0;
    final errorFontSize = isMobile ? 11.0 : 12.0;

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
          // ✅ Header
          Row(
            children: [
              Text(
                'Thông tin giao hàng',
                style: TextStyle(
                  fontSize: headerFontSize,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.error,
                size: isMobile ? 14 : 16,
                color: Colors.red.shade500,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Vui lòng cập nhật thông tin trước khi thanh toán.',
                  style: TextStyle(
                    fontSize: errorFontSize,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 12.0 : 16.0),

          // ✅ Tên (full width)
          _buildFieldGroup(
            label: 'Tên người nhận',
            value: widget.state.deliveryAddress?.fullName,
            placeholder: 'Ví dụ: Nguyễn Văn A',
            isMobile: isMobile,
            labelFontSize: labelFontSize,
          ),
          SizedBox(height: isMobile ? 10.0 : 14.0),

          // ✅ Số điện thoại (full width)
          _buildFieldGroup(
            label: 'Thông tin liên lạc',
            value: widget.state.deliveryAddress?.phoneNumber,
            placeholder: 'Ví dụ: 0912345678',
            sublabel:
                'Chúng tôi sẽ dùng số điện thoại của bạn cho mục đích liên hệ.',
            isMobile: isMobile,
            labelFontSize: labelFontSize,
          ),
          SizedBox(height: isMobile ? 10.0 : 14.0),

          // ✅ Địa chỉ giao hàng (full width)
          _buildFieldGroup(
            label: 'Địa chỉ giao hàng',
            value: widget.state.deliveryAddress != null
                ? _buildAddressString(widget.state.deliveryAddress!)
                : null,
            placeholder: 'Ví dụ: 123 Đường Nguyễn Huệ, Quận 1, TPHCM',
            maxLines: 2,
            isMobile: isMobile,
            labelFontSize: labelFontSize,
          ),
          // ✅ Hiển thị địa chỉ 34/63 tỉnh mapping (nhỏ, không nổi bật)
          if (_address34Display != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                _address34Display!,
                style: TextStyle(
                  fontSize: isMobile ? 10.0 : 11.0,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ],
          SizedBox(height: isMobile ? 10.0 : 14.0),

          // ✅ Hướng dẫn giao hàng (không bắt buộc) - hiển thị instructions từ địa chỉ
          _buildFieldGroup(
            label: 'Hướng dẫn giao hàng (không bắt buộc)',
            value: widget.state.deliveryAddress?.instructions,
            placeholder: 'Ví dụ: Nhà số 5 cạnh cửa hàng xanh',
            sublabel:
                'Điều này sẽ giúp người giao hàng hoàn thành đơn hàng cho bạn\n*Hướng dẫn chỉ áp dụng cho dịch vụ giao hàng địa phương',
            isMobile: isMobile,
            labelFontSize: labelFontSize,
          ),
          SizedBox(height: isMobile ? 10.0 : 14.0),

          // ✅ Hướng dẫn chỉnh sửa
          Text(
            'Muốn sửa thông tin? Hãy nhấn nút "Chỉnh sửa" dưới để cập nhật địa chỉ giao hàng của bạn.',
            style: TextStyle(
              fontSize: isMobile ? 11.0 : 12.0,
              color: const Color(0xFF6B7280),
              fontStyle: FontStyle.italic,
              height: 1.5,
              fontFamily: 'Montserrat',
            ),
          ),
          SizedBox(height: isMobile ? 10.0 : 12.0),

          // ✅ Nút chỉnh sửa - mở AddressListDialog
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => _showAddressListDialog(context),
              style: TextButton.styleFrom(
                foregroundColor: const Color.fromARGB(255, 5, 46, 116),
                overlayColor: Colors.transparent,
              ),
              child: Text(
                'Chỉnh sửa',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Montserrat',
                  fontSize: isMobile ? 13.0 : 14.0,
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
    String? sublabel,
    int maxLines = 1,
    bool isMobile = false,
    double labelFontSize = 14,
  }) {
    final fieldFontSize = isMobile ? labelFontSize - 1 : labelFontSize;
    final sublabelFontSize = isMobile ? 11.0 : 12.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fieldFontSize,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
        if (sublabel != null) ...[
          SizedBox(height: isMobile ? 2.0 : 4.0),
          Text(
            sublabel,
            style: TextStyle(
              fontSize: sublabelFontSize,
              color: const Color(0xFF0EA5E9),
              fontWeight: FontWeight.w500,
              height: 1.4,
              fontFamily: 'Montserrat',
            ),
          ),
        ],
        SizedBox(height: isMobile ? 6.0 : 8.0),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isMobile ? 10.0 : 13.0,
          ),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 233, 239, 255),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value ?? placeholder,
            style: TextStyle(
              fontSize: fieldFontSize,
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
