// lib/core/initialization/app_data_initializer.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';

/// 🚀 App Data Initializer - Load initial data once
///
/// Prevents re-initialization on responsive rebuilds
class AppDataInitializer extends StatefulWidget {
  final Widget child;

  const AppDataInitializer({super.key, required this.child});

  @override
  State<AppDataInitializer> createState() => _AppDataInitializerState();
}

class _AppDataInitializerState extends State<AppDataInitializer> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAppData();
  }

  Future<void> _initializeAppData() async {
    if (_isInitialized) return;

    print('[AppDataInitializer] 🚀 Initializing app data...');

    // Load all customer product sections
    final customerProductsCubit = context.read<CustomerProductsCubit>();

    try {
      await Future.wait([
        // Load Latest Products (page 0, size 10)
        customerProductsCubit.loadLatestProducts(page: 0, size: 10),

        // Load Best-Selling Products (page 0, size 10)
        customerProductsCubit.loadBestSellingProducts(page: 0, size: 10),

        // Load Flash Sale Products (page 0, size 10)
        customerProductsCubit.loadFlashSaleProducts(page: 0, size: 10),

        // Load Featured Products (page 0, size 10)
        customerProductsCubit.loadFeaturedProducts(page: 0, size: 10),
      ]);

      setState(() {
        _isInitialized = true;
      });

      print('[AppDataInitializer] ✅ All data initialized successfully');
    } catch (e) {
      print('[AppDataInitializer] ❌ Initialization error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
