/// Mock data for product reviews (Sản phẩm đánh giá cao)
class MockProductReviewData {
  static const String reviewProductsJson = '''
{
  "data": [
    {
      "id": "review-prod-001",
      "name": "Bánh Canh Cá Lóc Huế Saigon",
      "description": "Authentic Hue fish noodle soup with premium fish, perfect comfort food",
      "slug": "banh-canh-ca-loc-hue",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.8,
      "reviewCount": 342,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-01T10:00:00Z",
      "updatedAt": "2025-01-15T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-001",
        "name": "8.8 oz",
        "sku": "BCL-88OZ-001",
        "price": 5.99,
        "discountPercentage": null,
        "stockQuantity": 250,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "namy1911",
          "reviewDate": "2025-10-20T00:00:00Z",
          "rating": 5.0,
          "comment": "The flavor is good 👍. Not much of fish thought( the yellow fish in the Pan is the only one). But overall I like it",
          "images": [
            "https://images.unsplash.com/photo-1617093727343-374698b1b08d?w=800&q=80"
          ]
        },
        {
          "reviewerName": "foodlover88",
          "reviewDate": "2025-10-18T00:00:00Z",
          "rating": 4.5,
          "comment": "Ngon tuyệt vời! Hương vị đậm đà, giống như ở Huế",
          "images": [
            "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80"
          ]
        },
        {
          "reviewerName": "hungryboy",
          "reviewDate": "2025-10-15T00:00:00Z",
          "rating": 5.0,
          "comment": "Best instant noodles I've ever had. Will order again!",
          "images": [
            "https://images.unsplash.com/photo-1612929633738-8fe44f7ec841?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-002",
      "name": "Phở Bò Hà Nội Premium",
      "description": "Traditional Hanoi beef pho with aromatic broth and tender beef",
      "slug": "pho-bo-ha-noi",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.9,
      "reviewCount": 528,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-05T10:00:00Z",
      "updatedAt": "2025-01-20T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-002",
        "name": "10 oz",
        "sku": "PHO-10OZ-001",
        "price": 6.99,
        "discountPercentage": 10.0,
        "stockQuantity": 180,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "phofanatic",
          "reviewDate": "2025-10-19T00:00:00Z",
          "rating": 5.0,
          "comment": "Authentic taste! Reminds me of my trip to Hanoi",
          "images": [
            "https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800&q=80"
          ]
        },
        {
          "reviewerName": "vietnamfoodie",
          "reviewDate": "2025-10-17T00:00:00Z",
          "rating": 4.8,
          "comment": "Thơm ngon, nước dùng đậm đà",
          "images": [
            "https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-003",
      "name": "Bún Bò Huế Đặc Biệt",
      "description": "Spicy Hue beef noodle soup with lemongrass flavor",
      "slug": "bun-bo-hue",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.7,
      "reviewCount": 415,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-10T10:00:00Z",
      "updatedAt": "2025-01-25T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-003",
        "name": "9.5 oz",
        "sku": "BBH-95OZ-001",
        "price": 6.49,
        "discountPercentage": null,
        "stockQuantity": 200,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "spicylover",
          "reviewDate": "2025-10-16T00:00:00Z",
          "rating": 4.5,
          "comment": "Perfect level of spice! Love it",
          "images": [
            "https://images.unsplash.com/photo-1585032226651-759b368d7246?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-004",
      "name": "Mì Quảng Đà Nẵng",
      "description": "Da Nang turmeric noodles with shrimp and pork",
      "slug": "mi-quang-da-nang",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.6,
      "reviewCount": 298,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-12T10:00:00Z",
      "updatedAt": "2025-01-28T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-004",
        "name": "8 oz",
        "sku": "MQ-8OZ-001",
        "price": 5.49,
        "discountPercentage": 15.0,
        "stockQuantity": 150,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "centralvietnam",
          "reviewDate": "2025-10-14T00:00:00Z",
          "rating": 4.8,
          "comment": "Tastes just like the real thing!",
          "images": [
            "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-005",
      "name": "Hủ Tiếu Nam Vang",
      "description": "Cambodian-style pork and shrimp noodle soup",
      "slug": "hu-tieu-nam-vang",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.8,
      "reviewCount": 387,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-15T10:00:00Z",
      "updatedAt": "2025-02-01T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-005",
        "name": "9 oz",
        "sku": "HT-9OZ-001",
        "price": 6.29,
        "discountPercentage": null,
        "stockQuantity": 220,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "southernfoodie",
          "reviewDate": "2025-10-13T00:00:00Z",
          "rating": 5.0,
          "comment": "Excellent! Highly recommend",
          "images": [
            "https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-006",
      "name": "Cao Lầu Hội An",
      "description": "Hoi An specialty thick noodles with pork and herbs",
      "slug": "cao-lau-hoi-an",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.7,
      "reviewCount": 265,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-18T10:00:00Z",
      "updatedAt": "2025-02-03T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-006",
        "name": "8.5 oz",
        "sku": "CL-85OZ-001",
        "price": 7.49,
        "discountPercentage": null,
        "stockQuantity": 140,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "traveler2023",
          "reviewDate": "2025-10-12T00:00:00Z",
          "rating": 4.6,
          "comment": "Unique flavor, worth trying!",
          "images": [
            "https://images.unsplash.com/photo-1606787619091-77c3153825ae?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-007",
      "name": "Bún Riêu Cua Đồng",
      "description": "Crab paste vermicelli soup with tomatoes",
      "slug": "bun-rieu-cua",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.5,
      "reviewCount": 312,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-20T10:00:00Z",
      "updatedAt": "2025-02-05T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-007",
        "name": "9.2 oz",
        "sku": "BR-92OZ-001",
        "price": 6.79,
        "discountPercentage": 5.0,
        "stockQuantity": 190,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "crabfan",
          "reviewDate": "2025-10-11T00:00:00Z",
          "rating": 4.3,
          "comment": "Good crab flavor, very authentic",
          "images": [
            "https://images.unsplash.com/photo-1559737558-2f5a7ec9d11f?w=800&q=80"
          ]
        }
      ]
    },
    {
      "id": "review-prod-008",
      "name": "Mì Gà Tần Hà Nội",
      "description": "Hanoi chicken egg noodle soup with herbs",
      "slug": "mi-ga-tan-ha-noi",
      "categoryId": "cat-instant-001",
      "categoryName": "Instant Noodles",
      "supplierId": "sup-007",
      "supplierName": "Saigon Foods",
      "isActive": true,
      "isFeatured": true,
      "averageRating": 4.9,
      "reviewCount": 456,
      "mainImageUrl": "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png",
      "createdAt": "2025-01-22T10:00:00Z",
      "updatedAt": "2025-02-07T08:30:00Z",
      "defaultVariant": {
        "id": "var-rev-008",
        "name": "8.3 oz",
        "sku": "MG-83OZ-001",
        "price": 5.79,
        "discountPercentage": null,
        "stockQuantity": 260,
        "unit": "pack",
        "isActive": true
      },
      "images": [
        "https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png"
      ],
      "reviews": [
        {
          "reviewerName": "chickenlover",
          "reviewDate": "2025-10-10T00:00:00Z",
          "rating": 5.0,
          "comment": "Best chicken noodle soup ever!",
          "images": [
            "https://images.unsplash.com/photo-1548340748-6d2b7d7da280?w=800&q=80"
          ]
        }
      ]
    }
  ]
}
''';
}
