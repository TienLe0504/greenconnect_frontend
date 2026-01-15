import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/customer/customer_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer/customer_state.dart';
import 'package:green_connect/BLoCPattern/core/mappers/status_mapper.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'
    as api_user;
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/manage/user/screen/customer_screen_state_manager.dart';
import 'package:green_connect/BLoCPattern/core/repositories/users/user_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/user_cache_service.dart';

// Bảng màu
class _AdminColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color background = Color(0xFFFAFAFA);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
}

class AdminCustomerViewScreen extends StatefulWidget {
  final String userId;
  const AdminCustomerViewScreen({Key? key, required this.userId})
    : super(key: key);

  @override
  State<AdminCustomerViewScreen> createState() =>
      _AdminCustomerViewScreenState();
}

class _AdminCustomerViewScreenState extends State<AdminCustomerViewScreen> {
  final LoggerService _logger = LoggerService();
  final CustomerScreenStateManager _stateManager = CustomerScreenStateManager();
  final UserRepositoryImpl _userRepository = UserRepositoryImpl();
  final UserCacheService _cacheService = UserCacheService();

  api_user.UserModel? _user;
  bool _isLoading = true;
  bool _isLoadingAddress = false;
  bool _isRevalidating = false; // SWR: Đang fetch data mới ở background

  // Trạng thái tạm cho chỉnh sửa
  String? _tempStatus;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();

    _logger.info(
      '📍 [Customer View Screen] Init - Loading user data from API',
      'CUSTOMER_VIEW',
    );

    // ✅ GỌI TRỰC TIẾP API để lấy user data (không phụ thuộc vào Cubit state)
    _fetchUserData();
  }

  /// ✅ SWR: Load user data với cache + background revalidation
  Future<void> _fetchUserData() async {
    _logger.info(
      '📋 [Customer View] Loading user data with SWR pattern for userId: ${widget.userId}',
      'CUSTOMER_VIEW',
    );

    // 1️⃣ STALE: Kiểm tra cache trước
    final cachedUser = await _loadFromCache();

    if (cachedUser != null) {
      _logger.info(
        '💾 [Customer View] Loaded from CACHE: ${cachedUser.fullName}',
        'CUSTOMER_VIEW',
      );

      // Hiển thị cache ngay lập tức
      if (mounted) {
        setState(() {
          _user = cachedUser;
          _isLoading = false;
        });
      }

      // 2️⃣ REVALIDATE: Âm thầm fetch data mới từ API
      _revalidateUserData(cachedUser);
    } else {
      // 3️⃣ FETCH: Không có cache → Fetch từ server
      _logger.info(
        '📡 [Customer View] No cache - Fetching from server',
        'CUSTOMER_VIEW',
      );

      await _fetchFromServer();
    }
  }

  /// 💾 Load user từ cache
  Future<api_user.UserModel?> _loadFromCache() async {
    try {
      final params = {'userId': widget.userId};
      final cachedData = await _cacheService.get<Map<String, dynamic>>(
        params,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        return api_user.UserModel.fromJson(cachedData);
      }
    } catch (e) {
      _logger.warning(
        '⚠️ [Customer View] Cache load failed: $e',
        'CUSTOMER_VIEW',
      );
    }
    return null;
  }

  /// 🔄 REVALIDATE: Âm thầm fetch data mới và so sánh với cache
  Future<void> _revalidateUserData(api_user.UserModel cachedUser) async {
    try {
      setState(() {
        _isRevalidating = true;
      });

      _logger.info(
        '🔄 [Customer View] Revalidating user data in background...',
        'CUSTOMER_VIEW',
      );

      final dynamic response = await _userRepository.getUserById(widget.userId);

      if (response == null) {
        _logger.warning(
          '⚠️ [Customer View] Revalidation returned null',
          'CUSTOMER_VIEW',
        );
        setState(() {
          _isRevalidating = false;
        });
        return;
      }

      // Parse response
      final userData =
          response is Map<String, dynamic> && response.containsKey('data')
          ? response['data']
          : response;

      if (userData == null) {
        _logger.warning(
          '⚠️ [Customer View] User data is null',
          'CUSTOMER_VIEW',
        );
        setState(() {
          _isRevalidating = false;
        });
        return;
      }

      final freshUser = api_user.UserModel.fromJson(userData);

      // So sánh data mới với cache
      if (_hasUserDataChanged(cachedUser, freshUser)) {
        _logger.info(
          '🔄 [Customer View] Data changed - Updating UI and cache',
          'CUSTOMER_VIEW',
        );

        // Cập nhật UI với data mới
        if (mounted) {
          setState(() {
            _user = freshUser;
            _isRevalidating = false;
          });
        }

        // Lưu vào cache
        await _saveToCache(freshUser);
      } else {
        _logger.info(
          '✅ [Customer View] Data unchanged - Cache is fresh',
          'CUSTOMER_VIEW',
        );

        setState(() {
          _isRevalidating = false;
        });
      }
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [Customer View] Revalidation failed: $e',
        e,
        stackTrace,
        'CUSTOMER_VIEW',
      );

      setState(() {
        _isRevalidating = false;
      });
    }
  }

  /// 📡 Fetch user từ server (không có cache)
  Future<void> _fetchFromServer() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final dynamic response = await _userRepository.getUserById(widget.userId);

      if (response == null) {
        _logger.error(
          '❌ [Customer View] API returned null response',
          'CUSTOMER_VIEW',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không tìm thấy thông tin khách hàng'),
              backgroundColor: _AdminColors.error,
            ),
          );
          context.go('/manage/customers', extra: {'fromChild': true});
        }
        return;
      }

      // Parse response
      final userData =
          response is Map<String, dynamic> && response.containsKey('data')
          ? response['data']
          : response;

      if (userData == null) {
        _logger.error('❌ [Customer View] User data is null', 'CUSTOMER_VIEW');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không tìm thấy thông tin khách hàng'),
              backgroundColor: _AdminColors.error,
            ),
          );
          context.go('/manage/customers', extra: {'fromChild': true});
        }
        return;
      }

      final user = api_user.UserModel.fromJson(userData);

      _logger.info(
        '✅ [Customer View] Successfully fetched user: ${user.fullName}',
        'CUSTOMER_VIEW',
      );

      // Cập nhật UI
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }

      // Lưu vào cache
      await _saveToCache(user);
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [Customer View] Error fetching user data: $e',
        e,
        stackTrace,
        'CUSTOMER_VIEW',
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi tải thông tin khách hàng: $e'),
            backgroundColor: _AdminColors.error,
            duration: const Duration(seconds: 5),
          ),
        );

        context.go('/manage/customers', extra: {'fromChild': true});
      }
    }
  }

  /// 💾 Lưu user vào cache
  Future<void> _saveToCache(api_user.UserModel user) async {
    try {
      final params = {'userId': widget.userId};
      await _cacheService.set(params, user.toJson());
      _logger.info(
        '💾 [Customer View] Saved to cache: ${user.fullName}',
        'CUSTOMER_VIEW',
      );
    } catch (e) {
      _logger.warning(
        '⚠️ [Customer View] Cache save failed: $e',
        'CUSTOMER_VIEW',
      );
    }
  }

  /// 🔍 So sánh 2 user xem có thay đổi không
  bool _hasUserDataChanged(
    api_user.UserModel oldUser,
    api_user.UserModel newUser,
  ) {
    return oldUser.fullName != newUser.fullName ||
        oldUser.email != newUser.email ||
        oldUser.phoneNumber != newUser.phoneNumber ||
        oldUser.status != newUser.status ||
        oldUser.avatarUrl != newUser.avatarUrl ||
        oldUser.loyaltyPoints != newUser.loyaltyPoints ||
        _hasAddressChanged(oldUser.defaultAddress, newUser.defaultAddress);
  }

  /// 🔍 So sánh địa chỉ
  bool _hasAddressChanged(dynamic oldAddress, dynamic newAddress) {
    if (oldAddress == null && newAddress == null) return false;
    if (oldAddress == null || newAddress == null) return true;

    return oldAddress.recipientName != newAddress.recipientName ||
        oldAddress.recipientPhone != newAddress.recipientPhone ||
        oldAddress.streetAddress != newAddress.streetAddress ||
        oldAddress.ward != newAddress.ward ||
        oldAddress.district != newAddress.district ||
        oldAddress.city != newAddress.city;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _user == null) {
      return AdminLayout(
        currentRoute: '/manage/customers/${widget.userId}',
        pageTitle: 'Chi tiết khách hàng',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return AdminLayout(
      currentRoute: '/manage/customers/${widget.userId}',
      pageTitle: 'Chi Tiết Khách Hàng',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            _buildPersonalInfoCard(),
                            const SizedBox(height: 20),
                            _buildAdminActionsCard(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            _buildAddressCard(),
                            const SizedBox(height: 20),
                            _buildLoyaltyPointsCard(),
                          ],
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildPersonalInfoCard(),
                      const SizedBox(height: 20),
                      _buildAddressCard(),
                      const SizedBox(height: 20),
                      _buildAdminActionsCard(),
                      const SizedBox(height: 20),
                      _buildLoyaltyPointsCard(),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Navigate về màn hình danh sách với flag `fromChild`
  void _navigateBackToList() {
    _logger.info(
      '🔙 [Customer View Screen] Navigate back to list',
      'CUSTOMER_VIEW',
    );

    // ✅ Gửi tín hiệu refresh TRƯỚC khi navigate
    _stateManager.triggerRefresh();

    // ✅ Navigate với extra flag để báo "đây là quay lại từ trang con"
    context.go('/manage/customers', extra: {'fromChild': true});
  }

  // =========================================================================
  // ==                CÁC WIDGET - THEO MẪU GIAO DIỆN                       ==
  // =========================================================================

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _navigateBackToList,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _user!.fullName,
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _AdminColors.textPrimary,
                  ),
                ),
                // 🔄 Hiển thị indicator khi đang revalidate
                if (_isRevalidating) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _AdminColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Text(
              'Khách hàng #${_user!.id}',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: _AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _AdminColors.border),
      ),
      elevation: 0,
      color: _AdminColors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _AdminColors.textPrimary,
              ),
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _AdminColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 10,
                    color: _AdminColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    final vietnameseStatus = StatusMapper.toVietnamese(_user!.status);

    return _buildInfoCard(
      title: 'Thông tin cá nhân',
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage:
                    _user!.avatarUrl != null && _user!.avatarUrl!.isNotEmpty
                    ? NetworkImage(_user!.avatarUrl!)
                    : null,
                child: _user!.avatarUrl == null || _user!.avatarUrl!.isEmpty
                    ? Text(
                        _user!.fullName.isNotEmpty
                            ? _user!.fullName[0].toUpperCase()
                            : 'U',
                        style: GoogleFonts.montserrat(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              _buildStatusBadge(_user!.status),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoRow(Icons.person, 'Tên', _user!.fullName),
        _buildInfoRow(Icons.email, 'Email', _user!.email),
        _buildInfoRow(
          Icons.phone,
          'SĐT',
          _user!.phoneNumber ?? 'Chưa cập nhật',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            children: [
              const Icon(Icons.star, size: 18, color: _AdminColors.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vai trò',
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        color: _AdminColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Khách hàng',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _buildInfoRow(
          Icons.calendar_today,
          'Ngày tạo',
          DateFormat('dd/MM/yyyy').format(DateTime.parse(_user!.createdAt)),
        ),
      ],
    );
  }

  Widget _buildAddressCard() {
    // Lấy địa chỉ mặc định từ user (backend đã trả về defaultAddress)
    final defaultAddress = _user!.defaultAddress;

    return _buildInfoCard(
      title: 'Địa chỉ giao hàng ',
      children: [
        if (defaultAddress != null) ...[
          _buildInfoRow(
            Icons.person_outline,
            'Người nhận',
            defaultAddress.recipientName,
          ),
          _buildInfoRow(
            Icons.phone_outlined,
            'SĐT',
            defaultAddress.recipientPhone,
          ),
          _buildInfoRow(
            Icons.location_on_outlined,
            'Địa chỉ',
            _formatAddress(defaultAddress),
          ),
          if (defaultAddress.isDefault)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _AdminColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Địa chỉ mặc định',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _AdminColors.primary,
                    ),
                  ),
                ),
              ),
            ),
        ] else
          Text(
            'Chưa có địa chỉ giao hàng',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: _AdminColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  /// Format địa chỉ từ AddressResponse
  String _formatAddress(dynamic address) {
    if (address == null) return 'Chưa cập nhật';

    final parts = <String>[];

    // Thêm địa chỉ đường
    if (address.streetAddress != null && address.streetAddress.isNotEmpty) {
      parts.add(address.streetAddress);
    }

    // Thêm phường/xã
    if (address.ward != null && address.ward.isNotEmpty) {
      parts.add(address.ward);
    }

    // Ưu tiên districtNew và cityNew (mới hơn)
    if (address.districtNew != null && address.districtNew.isNotEmpty) {
      parts.add(address.districtNew);
    } else if (address.district != null && address.district.isNotEmpty) {
      parts.add(address.district);
    }

    if (address.cityNew != null && address.cityNew.isNotEmpty) {
      parts.add(address.cityNew);
    } else if (address.city != null && address.city.isNotEmpty) {
      parts.add(address.city);
    }

    return parts.isEmpty ? 'Chưa cập nhật' : parts.join(', ');
  }

  Widget _buildAdminActionsCard() {
    final currentTempStatus =
        _tempStatus ?? StatusMapper.toVietnamese(_user!.status);

    return _buildInfoCard(
      title: 'Thao tác quản trị',
      children: [
        // Chỉnh sửa trạng thái
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trạng thái tài khoản',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                _buildStatusBadgeFromVietnamese(currentTempStatus),
              ],
            ),
            ElevatedButton(
              onPressed: _showEditStatusDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: _AdminColors.primary,
                foregroundColor: _AdminColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: const Text('Chỉnh sửa'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Nút áp dụng
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _hasChanges ? _applyChanges : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _AdminColors.success,
              foregroundColor: _AdminColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('Áp dụng thay đổi'),
          ),
        ),
      ],
    );
  }

  void _showEditStatusDialog() {
    final vietnameseStatus =
        _tempStatus ?? StatusMapper.toVietnamese(_user!.status);
    String selectedStatus = vietnameseStatus;

    // Chỉ cho phép chọn ACTIVE hoặc INACTIVE
    final List<String> availableStatuses = ['Hoạt động', 'Không hoạt động'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                'Chỉnh sửa trạng thái',
                style: GoogleFonts.montserrat(),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: availableStatuses.map((status) {
                  return RadioListTile<String>(
                    title: Text(status),
                    value: status,
                    groupValue: selectedStatus,
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedStatus = value!;
                      });
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _tempStatus = selectedStatus;
                      _hasChanges =
                          _tempStatus !=
                          StatusMapper.toVietnamese(_user!.status);
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _applyChanges() async {
    if (_user == null) return;

    // So sánh với dữ liệu gốc
    final originalStatus = StatusMapper.toVietnamese(_user!.status);

    // Kiểm tra status có thay đổi không
    if (_tempStatus == null || _tempStatus == originalStatus) {
      _logger.info('⚠️ [Customer View] No changes detected', 'CUSTOMER_VIEW');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Không có thay đổi nào để áp dụng',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.warning,
          ),
        );
      }
      return;
    }

    try {
      // Hiển thị loading dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      // Convert Vietnamese to English
      final statusEnglish = StatusMapper.toEnglish(_tempStatus!);

      _logger.info(
        '🔧 [Customer View] Updating status from $originalStatus to $_tempStatus',
        'CUSTOMER_VIEW',
      );

      // Gọi API updateUserStatus
      final response = await context.read<CustomerCubit>().updateUserStatus(
        email: _user!.email,
        status: statusEnglish,
        reason: 'Cập nhật từ Admin Panel',
      );

      // Đóng loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Cập nhật user hiện tại với data mới từ response
      setState(() {
        _user = response.user;
        _tempStatus = StatusMapper.toVietnamese(response.user.status);
        _hasChanges = false;
      });

      // ✅ Cập nhật cache với user data mới
      await _saveToCache(response.user);

      _logger.info(
        '✅ [Customer View] Successfully updated status and cache',
        'CUSTOMER_VIEW',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã cập nhật trạng thái tài khoản từ ${response.previousStatus} sang ${response.newStatus}',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.success,
          ),
        );
      }
    } catch (e) {
      _logger.error(
        '❌ [Customer View] Error updating status: $e',
        null,
        null,
        'CUSTOMER_VIEW',
      );

      // Đóng loading dialog nếu đang mở
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Có lỗi xảy ra khi cập nhật trạng thái: ${e.toString()}',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Widget _buildLoyaltyPointsCard() {
    // Lấy điểm tích lũy từ user
    final loyaltyPoints = _user!.loyaltyPoints ?? 0;

    // Format số tiền: 44045 -> "44.045đ"
    final formattedPoints = NumberFormat(
      '#,##0',
      'vi_VN',
    ).format(loyaltyPoints).replaceAll(',', '.');

    return _buildInfoCard(
      title: 'Tiền tích lũy',
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Số tiền hiện tại:',
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
            Text(
              '${formattedPoints}đ',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _AdminColors.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    final vietnameseStatus = StatusMapper.toVietnamese(status);
    return _buildStatusBadgeFromVietnamese(vietnameseStatus);
  }

  Widget _buildStatusBadgeFromVietnamese(String vietnameseStatus) {
    Color color;

    if (vietnameseStatus.contains('Hoạt động')) {
      color = _AdminColors.success;
    } else if (vietnameseStatus.contains('Không hoạt động')) {
      color = _AdminColors.warning;
    } else if (vietnameseStatus.contains('Bị cấm')) {
      color = _AdminColors.error;
    } else if (vietnameseStatus.contains('Chờ kích hoạt')) {
      color = _AdminColors.info;
    } else {
      color = _AdminColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        vietnameseStatus,
        style: GoogleFonts.montserrat(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
