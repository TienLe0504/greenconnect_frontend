// lib/models/userTestModel.dart

import 'dart:math';
import 'package:uuid/uuid.dart';

// --- Enums Dựa trên Schema ---

enum UserStatus { ACTIVE, INACTIVE, BANNED, PENDING_ACTIVATION }

enum UserRoleType {
  CUSTOMER,
  ADMIN,
  ORDER_MANAGER,
  PRODUCT_MANAGER,
  MARKETING_MANAGER,
  CUSTOMER_SUPPORT,
}

enum AuthProvider { LOCAL, GOOGLE }

enum OrderStatus { PENDING, PROCESSING, SHIPPED, DELIVERED, CANCELED }

// --- Class Model Mới ---
class BankAccount {
  final String accountHolderName;
  final String bankName;
  final String accountNumber;

  BankAccount({
    required this.accountHolderName,
    required this.bankName,
    required this.accountNumber,
  });
}

class Address {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String street;
  final String city;
  final String country;
  final bool isDefault;

  Address({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.street,
    required this.city,
    required this.country,
    this.isDefault = false,
  });
}

class Order {
  final String id;
  final String summary; // Tóm tắt sản phẩm
  final OrderStatus status;
  final double total;
  final DateTime orderDate;

  Order({
    required this.id,
    required this.summary,
    required this.status,
    required this.total,
    required this.orderDate,
  });
}

// --- Class Model Dựa trên Schema ---

class UserRole {
  final String id;
  final String userId;
  final UserRoleType role;
  final bool isPrimary;
  final DateTime assignedAt;

  UserRole({
    required this.id,
    required this.userId,
    required this.role,
    this.isPrimary = false,
    required this.assignedAt,
  });
}

class User {
  final String id;
  final int userCode;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String? avatarUrl;
  UserStatus status;
  final List<UserRole> roles;
  double loyaltyPoints;
  final double totalSpent;
  final DateTime createdAt;
  // Thêm dữ liệu mới
  final BankAccount? bankAccount;
  final List<Address> addresses;
  final List<Order> orders;

  User({
    required this.id,
    required this.userCode,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.avatarUrl,
    required this.status,
    required this.roles,
    required this.loyaltyPoints,
    required this.totalSpent,
    required this.createdAt,
    this.bankAccount,
    this.addresses = const [],
    this.orders = const [],
  });

  // Helper để lấy vai trò chính
  UserRole get primaryRole =>
      roles.firstWhere((r) => r.isPrimary, orElse: () => roles.first);

  // Helper để lấy địa chỉ mặc định
  Address? get defaultAddress {
    try {
      return addresses.firstWhere((a) => a.isDefault);
    } catch (e) {
      return addresses.isNotEmpty ? addresses.first : null;
    }
  }
}

// --- Tạo Dữ Liệu Giả ---

final Random _random = Random();
const Uuid _uuid = Uuid();

// Danh sách tên và họ để tạo dữ liệu ngẫu nhiên
const List<String> _firstNames = [
  'An',
  'Bình',
  'Chi',
  'Dũng',
  'Giang',
  'Hà',
  'Khánh',
  'Linh',
  'Minh',
  'Ngọc',
  'Phương',
  'Quân',
  'Sơn',
  'Thảo',
  'Uyên',
  'Vân',
  'Xuân',
  'Yến',
];
const List<String> _lastNames = [
  'Nguyễn',
  'Trần',
  'Lê',
  'Phạm',
  'Hoàng',
  'Huỳnh',
  'Võ',
  'Phan',
  'Trương',
  'Bùi',
  'Đặng',
  'Đỗ',
  'Ngô',
  'Hồ',
  'Dương',
];

const List<String> _bankNames = [
  'Vietcombank',
  'Techcombank',
  'ACB',
  'MB Bank',
  'VPBank',
  'BIDV',
];
const List<String> _productSummaries = [
  'Áo Thun Nam Basic Cotton...',
  'Quần Jean Nữ Skinny Fit...',
  'Giày Thể Thao Sneaker Trắng...',
  'Balo Laptop Chống Nước...',
  'Tai Nghe Bluetooth 5.0...',
];

// Hàm tạo đơn hàng giả
List<Order> _generateFakeOrders() {
  final int orderCount =
      5 + _random.nextInt(25); // Mỗi user có từ 5-29 đơn hàng
  return List.generate(orderCount, (index) {
    return Order(
      id: '#DH${_random.nextInt(900000) + 100000}',
      summary: _productSummaries[_random.nextInt(_productSummaries.length)],
      status: OrderStatus.values[_random.nextInt(OrderStatus.values.length)],
      total: (100 + _random.nextInt(1000)) * 1000.0,
      orderDate: DateTime.now().subtract(Duration(days: _random.nextInt(500))),
    );
  });
}

// Hàm tạo địa chỉ giả
List<Address> _generateFakeAddresses(String fullName, String phone) {
  final int addressCount = 1 + _random.nextInt(3); // 1-3 địa chỉ
  return List.generate(addressCount, (index) {
    return Address(
      id: _uuid.v4(),
      fullName: fullName,
      phoneNumber: phone,
      street:
          '${1 + _random.nextInt(500)} Đường ${_firstNames[_random.nextInt(_firstNames.length)]}',
      city: ['Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng'][_random.nextInt(3)],
      country: 'Việt Nam',
      isDefault: index == 0, // Địa chỉ đầu tiên là mặc định
    );
  });
}

List<User> generateTestUsers(int count) {
  return List.generate(count, (index) {
    final String firstName = _firstNames[_random.nextInt(_firstNames.length)];
    final String lastName = _lastNames[_random.nextInt(_lastNames.length)];
    final String fullName = '$lastName $firstName';
    final String email =
        '${firstName.toLowerCase()}${lastName.toLowerCase()}${_random.nextInt(99)}@example.com';
    final String userId = _uuid.v4();
    final String phoneNumber =
        '09${_random.nextInt(100000000).toString().padLeft(8, '0')}';

    // Tạo danh sách vai trò ngẫu nhiên cho người dùng (2-4 roles)
    final int roleCount = 2 + _random.nextInt(3); // 2, 3, hoặc 4 roles
    final Set<UserRoleType> selectedRoleTypes = {};

    // Thêm vai trò chính
    final primaryRoleType =
        UserRoleType.values[_random.nextInt(UserRoleType.values.length)];
    selectedRoleTypes.add(primaryRoleType);

    // Thêm các vai trò phụ (không trùng lặp)
    while (selectedRoleTypes.length < roleCount) {
      final roleType =
          UserRoleType.values[_random.nextInt(UserRoleType.values.length)];
      selectedRoleTypes.add(roleType);
    }

    // Tạo list UserRole từ Set
    final List<UserRole> userRoles = selectedRoleTypes.map((roleType) {
      final isPrimary = roleType == primaryRoleType;
      return UserRole(
        id: _uuid.v4(),
        userId: userId,
        role: roleType,
        isPrimary: isPrimary,
        assignedAt: DateTime.now().subtract(
          Duration(days: _random.nextInt(isPrimary ? 365 : 100)),
        ),
      );
    }).toList();

    return User(
      id: userId,
      userCode: 10000 + index,
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      avatarUrl: 'https://i.pravatar.cc/150?u=$userId',
      status: UserStatus.values[_random.nextInt(UserStatus.values.length)],
      roles: userRoles,
      loyaltyPoints: _random.nextDouble() * 5000,
      totalSpent: _random.nextDouble() * 20000000,
      createdAt: DateTime.now().subtract(Duration(days: _random.nextInt(730))),
      // Thêm dữ liệu giả mới
      bankAccount: BankAccount(
        accountHolderName: fullName.toUpperCase(),
        bankName: _bankNames[_random.nextInt(_bankNames.length)],
        accountNumber: (_random.nextInt(900000000) + 100000000).toString(),
      ),
      addresses: _generateFakeAddresses(fullName, phoneNumber),
      orders: _generateFakeOrders(),
    );
  });
}

// Helper để hiển thị tên enum đẹp hơn
String enumToString(Object o) => o.toString().split('.').last;

String orderStatusToString(OrderStatus status) {
  switch (status) {
    case OrderStatus.PENDING:
      return 'Chờ xử lý';
    case OrderStatus.PROCESSING:
      return 'Đang xử lý';
    case OrderStatus.SHIPPED:
      return 'Đang giao';
    case OrderStatus.DELIVERED:
      return 'Đã giao';
    case OrderStatus.CANCELED:
      return 'Đã hủy';
  }
}

// Sample list of users
final List<User> testUsers = generateTestUsers(100); // Tạo 100 người dùng giả
