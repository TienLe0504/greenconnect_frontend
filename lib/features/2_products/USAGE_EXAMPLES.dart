// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE: Cách sử dụng ProductsCubit trong HomeScreen
// ════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/2_products/cubit/products_cubit.dart';
import 'package:green_connect/features/2_products/cubit/products_state.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE 1: Basic Usage - Load tất cả products
// ════════════════════════════════════════════════════════════════════════════

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Products')),
      body: BlocProvider(
        // ✅ STEP 1: Tạo Cubit instance và load data
        create: (context) => ProductsCubit()..loadProducts(),

        // ✅ STEP 2: Listen to state changes
        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            // ✅ STEP 3: Handle different states

            // Initial loading
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Error state
            if (state is ProductsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: ${state.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // ✅ Retry loading
                        context.read<ProductsCubit>().refreshProducts();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // Loaded state
            if (state is ProductsLoaded || state is ProductsLoadingMore) {
              final products = state is ProductsLoaded
                  ? state.products
                  : (state as ProductsLoadingMore).products;

              final hasMoreData = state is ProductsLoaded
                  ? state.hasMoreData
                  : false;

              final isLoadingMore = state is ProductsLoadingMore;

              if (products.isEmpty) {
                return const Center(child: Text('No products found'));
              }

              return ListView.builder(
                itemCount: products.length + (isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  // Show loading indicator at the end when loading more
                  if (index == products.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final product = products[index];
                  return ProductListTile(
                    product: product,
                    onTap: () => _showProductDetail(context, product),
                  );
                },
              );
            }

            // Initial state
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showProductDetail(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: Text(product.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE 2: Filter by Featured - Chỉ load featured products
// ════════════════════════════════════════════════════════════════════════════

class FeaturedProductsScreen extends StatelessWidget {
  const FeaturedProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Featured Products')),
      body: BlocProvider(
        // ✅ Load với filter isFeatured = true
        create: (context) => ProductsCubit()..loadProducts(isFeatured: true),

        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductsLoaded) {
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ProductCard(product: product);
                },
              );
            }

            return const Center(child: Text('No featured products'));
          },
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE 3: Infinite Scroll - Load more khi scroll đến cuối
// ════════════════════════════════════════════════════════════════════════════

class InfiniteScrollProductsScreen extends StatefulWidget {
  const InfiniteScrollProductsScreen({Key? key}) : super(key: key);

  @override
  State<InfiniteScrollProductsScreen> createState() =>
      _InfiniteScrollProductsScreenState();
}

class _InfiniteScrollProductsScreenState
    extends State<InfiniteScrollProductsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // ✅ Listen to scroll events
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final threshold = 200.0; // Load more when 200px from bottom

    // ✅ Trigger load more when near end
    if (maxScroll - currentScroll <= threshold) {
      final state = context.read<ProductsCubit>().state;

      if (state is ProductsLoaded &&
          state.hasMoreData &&
          state is! ProductsLoadingMore) {
        context.read<ProductsCubit>().loadMoreProducts();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Products')),
      body: BlocProvider(
        create: (context) => ProductsCubit()..loadProducts(),

        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductsError) {
              return Center(child: Text('Error: ${state.message}'));
            }

            if (state is ProductsLoaded || state is ProductsLoadingMore) {
              final products = state is ProductsLoaded
                  ? state.products
                  : (state as ProductsLoadingMore).products;

              final isLoadingMore = state is ProductsLoadingMore;
              final hasMoreData = state is ProductsLoaded
                  ? state.hasMoreData
                  : false;

              return ListView.builder(
                controller: _scrollController, // ✅ Attach scroll controller
                itemCount: products.length + (hasMoreData ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == products.length) {
                    // Loading indicator at end
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: isLoadingMore
                            ? const CircularProgressIndicator()
                            : const Text('No more products'),
                      ),
                    );
                  }

                  return ProductListTile(product: products[index]);
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE 4: Search Products - Filter by search query
// ════════════════════════════════════════════════════════════════════════════

class SearchProductsScreen extends StatefulWidget {
  const SearchProductsScreen({Key? key}) : super(key: key);

  @override
  State<SearchProductsScreen> createState() => _SearchProductsScreenState();
}

class _SearchProductsScreenState extends State<SearchProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(BuildContext context, String query) {
    if (query.isEmpty) {
      // Load all products if search is empty
      context.read<ProductsCubit>().loadProducts();
    } else {
      // ✅ Load with search filter
      context.read<ProductsCubit>().loadProducts(searchQuery: query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search products...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.white),
          onSubmitted: (query) => _search(context, query),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _search(context, _searchController.text),
          ),
        ],
      ),
      body: BlocProvider(
        create: (context) => ProductsCubit()..loadProducts(),

        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductsLoaded) {
              if (state.products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No products found for "${_searchController.text}"',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  return ProductListTile(product: state.products[index]);
                },
              );
            }

            if (state is ProductsError) {
              return Center(child: Text('Error: ${state.message}'));
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE 5: Category Filter - Products by category
// ════════════════════════════════════════════════════════════════════════════

class CategoryProductsScreen extends StatelessWidget {
  final String categoryName;

  const CategoryProductsScreen({Key? key, required this.categoryName})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(categoryName)),
      body: BlocProvider(
        // ✅ Load products filtered by category
        create: (context) =>
            ProductsCubit()..loadProducts(category: categoryName),

        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductsLoaded) {
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  return ProductCard(product: state.products[index]);
                },
              );
            }

            return const Center(child: Text('No products in this category'));
          },
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EXAMPLE 6: Wishlist Toggle - Add/Remove from wishlist
// ════════════════════════════════════════════════════════════════════════════

class WishlistProductsScreen extends StatelessWidget {
  const WishlistProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products with Wishlist')),
      body: BlocProvider(
        create: (context) => ProductsCubit()..loadProducts(),

        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductsLoaded) {
              return ListView.builder(
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  final isWishlisted = state.wishlistedProductIds.contains(
                    product.id,
                  );

                  return ListTile(
                    leading: Image.network(
                      product.mainImageUrl ?? '',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                    title: Text(product.name),
                    subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                    trailing: IconButton(
                      icon: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border,
                        color: isWishlisted ? Colors.red : Colors.grey,
                      ),
                      onPressed: () {
                        // ✅ Toggle wishlist
                        context.read<ProductsCubit>().toggleWishlist(
                          product.id,
                        );
                      },
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// HELPER WIDGETS
// ════════════════════════════════════════════════════════════════════════════

class ProductListTile extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductListTile({Key? key, required this.product, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(
        product.mainImageUrl ?? '',
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 60,
            height: 60,
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported),
          );
        },
      ),
      title: Text(product.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('\$${product.price.toStringAsFixed(2)}'),
          Row(
            children: [
              const Icon(Icons.star, size: 14, color: Colors.amber),
              Text(
                ' ${product.averageRating.toStringAsFixed(1)} (${product.reviewCount})',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Image.network(
              product.mainImageUrl ?? '',
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, size: 48),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(' ${product.averageRating.toStringAsFixed(1)}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
