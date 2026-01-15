class OrderModel {
  final String id;
  final String productName;
  final double price;
  final int quantity;
  final String status; // pending, processing, shipped, delivered, cancelled
  final DateTime orderDate;
  final DateTime?
  actualDeliveryDate; // Ngày giao hàng thực tế (khi status = delivered)
  final String image;
  final String shopName;
  final String? variant;
  final double? originalPrice;
  final List<TimelineEvent>? timeline;
  final AddressInfo? addressInfo;
  final PaymentInfo? paymentInfo;
  final List<ProductInfo>? products;

  OrderModel({
    required this.id,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.status,
    required this.orderDate,
    required this.image,
    this.shopName = '',
    this.actualDeliveryDate,
    this.variant,
    this.originalPrice,
    this.timeline,
    this.addressInfo,
    this.paymentInfo,
    this.products,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? '',
      productName: json['productName'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      status: json['status'] ?? 'pending',
      orderDate: DateTime.parse(json['orderDate'] ?? DateTime.now().toString()),
      actualDeliveryDate: json['actualDeliveryDate'] != null
          ? DateTime.parse(json['actualDeliveryDate'])
          : null,
      image: json['image'] ?? '',
      shopName: json['shopName'] ?? '',
      variant: json['variant'],
      originalPrice: json['originalPrice']?.toDouble(),
      timeline: json['timeline'] != null
          ? (json['timeline'] as List)
                .map((e) => TimelineEvent.fromJson(e))
                .toList()
          : null,
      addressInfo: json['addressInfo'] != null
          ? AddressInfo.fromJson(json['addressInfo'])
          : null,
      paymentInfo: json['paymentInfo'] != null
          ? PaymentInfo.fromJson(json['paymentInfo'])
          : null,
      products: json['products'] != null
          ? (json['products'] as List)
                .map((e) => ProductInfo.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'status': status,
      'orderDate': orderDate.toIso8601String(),
      'actualDeliveryDate': actualDeliveryDate?.toIso8601String(),
      'image': image,
      'shopName': shopName,
      'variant': variant,
      'originalPrice': originalPrice,
      'timeline': timeline?.map((e) => e.toJson()).toList(),
      'addressInfo': addressInfo?.toJson(),
      'paymentInfo': paymentInfo?.toJson(),
      'products': products?.map((e) => e.toJson()).toList(),
    };
  }
}

class TimelineEvent {
  final String time;
  final String date;
  final String description;
  final bool isCompleted;

  TimelineEvent({
    required this.time,
    required this.date,
    required this.description,
    required this.isCompleted,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      time: json['time'] ?? '',
      date: json['date'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'date': date,
      'description': description,
      'isCompleted': isCompleted,
    };
  }
}

class AddressInfo {
  final String name;
  final String phone;
  final String address;

  AddressInfo({required this.name, required this.phone, required this.address});

  factory AddressInfo.fromJson(Map<String, dynamic> json) {
    return AddressInfo(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'phone': phone, 'address': address};
  }
}

class PaymentInfo {
  final double subtotal;
  final double shippingFee;
  final double discount;
  final double total;

  PaymentInfo({
    required this.subtotal,
    required this.shippingFee,
    required this.discount,
    required this.total,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      shippingFee: (json['shippingFee'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'discount': discount,
      'total': total,
    };
  }
}

class ProductInfo {
  final String productName;
  final String image;
  final double price;
  final int quantity;
  final String? variant;
  final double? originalPrice;

  ProductInfo({
    required this.productName,
    required this.image,
    required this.price,
    required this.quantity,
    this.variant,
    this.originalPrice,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) {
    return ProductInfo(
      productName: json['productName'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      variant: json['variant'],
      originalPrice: json['originalPrice']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productName': productName,
      'image': image,
      'price': price,
      'quantity': quantity,
      'variant': variant,
      'originalPrice': originalPrice,
    };
  }
}
