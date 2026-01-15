// lib/features/13_account/Profile/widgets/address_list_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/address_model.dart';
import '../cubit/user_profile_cubit.dart';
import 'add_address_dialog.dart';

/// Dialog hiển thị danh sách địa chỉ đã lưu
/// Cho phép xem, chỉnh sửa, xóa, đặt mặc định và thêm địa chỉ mới
class AddressListDialog extends StatefulWidget {
  final List<Address> addresses;
  final Function(Address) onSetDefault;
  final Function(String addressId) onDelete;
  final Function(Address) onUpdate;
  final Function(Address) onAdd;

  const AddressListDialog({
    super.key,
    required this.addresses,
    required this.onSetDefault,
    required this.onDelete,
    required this.onUpdate,
    required this.onAdd,
  });

  @override
  State<AddressListDialog> createState() => _AddressListDialogState();
}

class _AddressListDialogState extends State<AddressListDialog> {
  late List<Address> _addresses;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addresses = List.from(widget.addresses);
  }

  Future<void> _handleAddAddress() async {
    // ✅ Lấy UserProfileCubit từ parent context TRƯỚC khi showDialog
    final userProfileCubit = context.read<UserProfileCubit>();

    final newAddress = await showDialog<Address>(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: userProfileCubit,
        child: AddAddressDialog(
          onSave: (address) async {
            // ✅ AddAddressDialog đã gọi UserProfileCubit.createUserAddress()
            // Callback này chỉ để legacy compatibility
            print('✅ [AddressListDialog] New address created: ${address.id}');
          },
        ),
      ),
    );

    if (newAddress != null && mounted) {
      setState(() {
        _addresses.add(newAddress);
      });
    }
  }

  Future<void> _handleSetDefault(Address address) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // ✅ Gọi callback để update backend
      await widget.onSetDefault(address);

      if (mounted) {
        setState(() {
          // ✅ Cập nhật trạng thái mặc định trong local state
          _addresses = _addresses.map((addr) {
            return addr.copyWith(isDefault: addr.id == address.id);
          }).toList();
          _isLoading = false;
        });

        // ✅ Hiển thị thông báo thành công
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '✅ Đã đặt địa chỉ mặc định. Đang cập nhật phí ship...',
            ),
            backgroundColor: Color(0xFF4CAF50),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // ✅ Hiển thị thông báo lỗi
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _handleDelete(String addressId) async {
    // Confirm dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa địa chỉ này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.onDelete(addressId);

      if (mounted) {
        setState(() {
          _addresses.removeWhere((addr) => addr.id == addressId);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleUpdate(Address address) async {
    // ✅ Lấy UserProfileCubit từ parent context TRƯỚC khi showDialog
    final userProfileCubit = context.read<UserProfileCubit>();

    final updatedAddress = await showDialog<Address>(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: userProfileCubit,
        child: AddAddressDialog(
          initialAddress: address,
          onSave: (addr) async {
            // ✅ AddAddressDialog đã gọi UserProfileCubit.updateUserAddress()
            // Callback này chỉ để legacy compatibility
            print('✅ [AddressListDialog] Address updated: ${addr.id}');
          },
        ),
      ),
    );

    if (updatedAddress != null && mounted) {
      setState(() {
        final index = _addresses.indexWhere((addr) => addr.id == address.id);
        if (index != -1) {
          _addresses[index] = updatedAddress;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sổ địa chỉ',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                  // Nút X để đóng
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: const Icon(
                        Icons.close,
                        size: 24,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Danh sách địa chỉ
            Expanded(
              child: _addresses.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _addresses.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final address = _addresses[index];
                        return _buildAddressCard(address);
                      },
                    ),
            ),

            const Divider(height: 1),

            // Nút thêm địa chỉ
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleAddAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0000CD),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Thêm địa chỉ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có địa chỉ nào',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thêm địa chỉ mới để tiện lợi hơn khi mua sắm',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Address address) {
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
          // Header với tên, badge mặc định, và nút hành động
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            address.fullName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                        if (address.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0000CD),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'Mặc định',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Số điện thoại
                    Row(
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          size: 13,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          address.phoneNumber,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Địa chỉ
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            address.fullAddress,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (address.instructions != null &&
                        address.instructions!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 13,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              address.instructions!,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                                fontStyle: FontStyle.italic,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Nút hành động (icons + text nhỏ, vertical)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nút Cập nhật
                  InkWell(
                    onTap: _isLoading ? null : () => _handleUpdate(address),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: _isLoading
                                ? Colors.grey.shade400
                                : const Color(0xFF0000CD),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Sửa',
                            style: TextStyle(
                              fontSize: 10,
                              color: _isLoading
                                  ? Colors.grey.shade400
                                  : const Color(0xFF0000CD),
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Nút Xóa
                  InkWell(
                    onTap: _isLoading ? null : () => _handleDelete(address.id),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: _isLoading
                                ? Colors.grey.shade400
                                : Colors.red,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Xóa',
                            style: TextStyle(
                              fontSize: 10,
                              color: _isLoading
                                  ? Colors.grey.shade400
                                  : Colors.red,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Nút Đặt mặc định
                  if (!address.isDefault)
                    InkWell(
                      onTap: _isLoading
                          ? null
                          : () => _handleSetDefault(address),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_border,
                              size: 16,
                              color: _isLoading
                                  ? Colors.grey.shade400
                                  : const Color(0xFF4CAF50),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Đặt mặc định',
                              style: TextStyle(
                                fontSize: 9,
                                color: _isLoading
                                    ? Colors.grey.shade400
                                    : const Color(0xFF4CAF50),
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Montserrat',
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
