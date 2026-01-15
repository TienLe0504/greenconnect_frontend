/// Mock data mở rộng cho các danh mục cụ thể
class MockCategoryProducts {
  /// Dữ liệu giả cho danh mục - mapping từ tên danh mục sang categoryName
  static Map<String, String> getCategoryMapping() {
    return {
      'Tiệc Lẩu': 'Hotpot',
      'Giá Tốt Mỗi Ngày': 'Daily Deals',
      'Trái cây': 'Fruits',
      'Rau': 'Vegetables',
      'Thịt': 'Meat',
      'Hải sản': 'Seafood',
      'Thực phẩm đóng gói': 'Packaged Foods',
      'Đồ ăn liền': 'Instant Foods',
      'Các loại bánh': 'Bakery',
      'Ăn vặt': 'Snacks',
      'Đồ uống': 'Beverages',
      'Tủ sữa & trứng': 'Dairy & Eggs',
      'Đồ chay': 'Vegan',
    };
  }

  /// Lấy category name để query từ tên danh mục hiển thị
  static String? getCategoryName(String displayName) {
    return getCategoryMapping()[displayName];
  }

  /// JSON mở rộng với nhiều sản phẩm cho các danh mục
  static const String extendedProductsJson = '''
{
  "data": [
    {
      "id": "prod-hotpot-001",
      "name": "Combo Lẩu Thái Chua Cay",
      "description": "Combo lẩu Thái đầy đủ gia vị và nguyên liệu tươi ngon",
      "slug": "combo-lau-thai",
      "categoryId": "cat-hotpot-001",
      "categoryName": "Hotpot",
      "supplierId": "sup-001",
      "supplierName": "VeeFood",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.8,
      "reviewCount": 156,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-hotpot-001",
        "name": "Set 4-6 người",
        "sku": "HOTPOT-SET-001",
        "price": 450.00,
        "discountPercentage": 20.0,
        "stockQuantity": 50,
        "unit": "set",
        "isActive": true
      }
    },
    {
      "id": "prod-fruit-001",
      "name": "Sầu Riêng Ri6 Chuẩn Ngon",
      "description": "Sầu riêng Ri6 chín cây, thịt dày, vị ngọt béo",
      "slug": "sau-rieng-ri6",
      "categoryId": "cat-fruit-001",
      "categoryName": "Fruits",
      "supplierId": "sup-002",
      "supplierName": "Fresh Mart",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.9,
      "reviewCount": 324,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-fruit-001",
        "name": "1kg",
        "sku": "DURIAN-1KG-001",
        "price": 180.00,
        "discountPercentage": 15.0,
        "stockQuantity": 80,
        "unit": "kg",
        "isActive": true
      }
    },
    {
      "id": "prod-veg-001",
      "name": "Rau Muống Hữu Cơ",
      "description": "Rau muống hữu cơ tươi ngon, không hóa chất",
      "slug": "rau-muong-huu-co",
      "categoryId": "cat-veg-001",
      "categoryName": "Vegetables",
      "supplierId": "sup-003",
      "supplierName": "Green Valley",
      "isActive": true,
      "isFeatured": false,
      "averageRating": 4.7,
      "reviewCount": 98,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-veg-001",
        "name": "500g",
        "sku": "VEG-500G-001",
        "price": 25.00,
        "discountPercentage": null,
        "stockQuantity": 200,
        "unit": "kg",
        "isActive": true
      }
    },
    {
      "id": "prod-meat-001",
      "name": "Thịt Bò Úc Thăn Ngoại",
      "description": "Thịt bò Úc cao cấp, thăn ngoại mềm ngọt",
      "slug": "thit-bo-uc",
      "categoryId": "cat-meat-001",
      "categoryName": "Meat",
      "supplierId": "sup-004",
      "supplierName": "Ocean Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.9,
      "reviewCount": 245,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-meat-001",
        "name": "500g",
        "sku": "BEEF-500G-001",
        "price": 250.00,
        "discountPercentage": 10.0,
        "stockQuantity": 60,
        "unit": "kg",
        "isActive": true
      }
    },
    {
      "id": "prod-seafood-001",
      "name": "Tôm Sú Tươi Sống",
      "description": "Tôm sú tươi sống size đại, chất lượng xuất khẩu",
      "slug": "tom-su-tuoi",
      "categoryId": "cat-seafood-001",
      "categoryName": "Seafood",
      "supplierId": "sup-005",
      "supplierName": "EITO JAPAN",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.8,
      "reviewCount": 178,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-seafood-001",
        "name": "500g",
        "sku": "SHRIMP-500G-001",
        "price": 320.00,
        "discountPercentage": 12.0,
        "stockQuantity": 45,
        "unit": "kg",
        "isActive": true
      }
    },
    {
      "id": "prod-snack-001",
      "name": "Bánh Snack Khoai Tây",
      "description": "Snack khoai tây giòn rụm, vị tự nhiên",
      "slug": "snack-khoai-tay",
      "categoryId": "cat-snack-001",
      "categoryName": "Snacks",
      "supplierId": "sup-006",
      "supplierName": "Cali Nghien An Vat",
      "isActive": true,
      "isFeatured": false,
      "averageRating": 4.6,
      "reviewCount": 234,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-snack-001",
        "name": "150g",
        "sku": "SNACK-150G-001",
        "price": 35.00,
        "discountPercentage": 5.0,
        "stockQuantity": 300,
        "unit": "gói",
        "isActive": true
      }
    },
    {
      "id": "prod-beverage-001",
      "name": "Trà Sữa Ô Long",
      "description": "Trà sữa ô long thơm ngon, ít đường",
      "slug": "tra-sua-o-long",
      "categoryId": "cat-bev-001",
      "categoryName": "Beverages",
      "supplierId": "sup-007",
      "supplierName": "Asian Market",
      "isActive": true,
      "isFeatured": false,
      "averageRating": 4.5,
      "reviewCount": 156,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-bev-001",
        "name": "500ml",
        "sku": "TEA-500ML-001",
        "price": 45.00,
        "discountPercentage": null,
        "stockQuantity": 150,
        "unit": "chai",
        "isActive": true
      }
    },
    {
      "id": "prod-dairy-001",
      "name": "Sữa Tươi Vinamilk",
      "description": "Sữa tươi nguyên chất 100% không đường",
      "slug": "sua-tuoi-vinamilk",
      "categoryId": "cat-dairy-001",
      "categoryName": "Dairy & Eggs",
      "supplierId": "sup-008",
      "supplierName": "Lucky Store",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.8,
      "reviewCount": 456,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-dairy-001",
        "name": "1L",
        "sku": "MILK-1L-001",
        "price": 55.00,
        "discountPercentage": 8.0,
        "stockQuantity": 200,
        "unit": "hộp",
        "isActive": true
      }
    }
  ]
}
''';
}
