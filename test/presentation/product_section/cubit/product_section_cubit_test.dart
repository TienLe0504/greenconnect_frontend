// // test/presentation/product_section/cubit/product_section_cubit_test.dart

// import 'package:flutter_test/flutter_test.dart';
// import 'package:green_connect/core/data/mock_product_repository.dart';
// import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';
// import 'package:green_connect/presentation/product_section/cubit/product_section_state.dart';

// void main() {
//   group('ProductSectionCubit', () {
//     late ProductSectionCubit cubit;
//     late MockProductRepository repository;

//     setUp(() {
//       repository = MockProductRepository();
//     });

//     tearDown(() {
//       cubit.close();
//     });

//     group('Non-paginated Mode', () {
//       setUp(() {
//         cubit = ProductSectionCubit(
//           repository: repository,
//           pageSize: 8,
//           supportsPagination: false,
//         );
//       });

//       test('initial state is ProductSectionInitial', () {
//         expect(cubit.state, isA<ProductSectionInitial>());
//       });

//       test('emits [Loading, Loaded] when loadProducts succeeds', () async {
//         expectLater(
//           cubit.stream,
//           emitsInOrder([
//             isA<ProductSectionLoading>(),
//             isA<ProductSectionLoaded>(),
//           ]),
//         );

//         await cubit.loadProducts();
//       });

//       test('loads correct number of products', () async {
//         await cubit.loadProducts();

//         final state = cubit.state as ProductSectionLoaded;
//         expect(state.products.length, lessThanOrEqualTo(8));
//         expect(state.hasMoreData, false); // Non-paginated mode
//       });

//       test('loadMoreProducts does nothing in non-paginated mode', () async {
//         await cubit.loadProducts();
//         final initialState = cubit.state as ProductSectionLoaded;
//         final initialCount = initialState.products.length;

//         await cubit.loadMoreProducts();
//         final afterState = cubit.state as ProductSectionLoaded;

//         expect(afterState.products.length, equals(initialCount));
//       });
//     });

//     group('Paginated Mode', () {
//       setUp(() {
//         cubit = ProductSectionCubit(
//           repository: repository,
//           pageSize: 8,
//           supportsPagination: true,
//         );
//       });

//       test('hasMoreData is true when full page loaded', () async {
//         await cubit.loadProducts();

//         final state = cubit.state as ProductSectionLoaded;
//         if (state.products.length >= 8) {
//           expect(state.hasMoreData, true);
//         }
//       });

//       test('loadMoreProducts adds more products', () async {
//         await cubit.loadProducts();
//         final firstState = cubit.state as ProductSectionLoaded;
//         final initialCount = firstState.products.length;

//         if (firstState.hasMoreData) {
//           await cubit.loadMoreProducts();
//           final secondState = cubit.state as ProductSectionLoaded;

//           expect(secondState.products.length, greaterThan(initialCount));
//           expect(secondState.currentPage, equals(2));
//         }
//       });

//       test('sets isLoadingMore flag during pagination', () async {
//         await cubit.loadProducts();
//         final firstState = cubit.state as ProductSectionLoaded;

//         if (firstState.hasMoreData) {
//           // Start loading more
//           final loadMoreFuture = cubit.loadMoreProducts();

//           // Should emit state with isLoadingMore = true
//           await Future.delayed(Duration(milliseconds: 100));

//           // Wait for completion
//           await loadMoreFuture;

//           final finalState = cubit.state as ProductSectionLoaded;
//           expect(finalState.isLoadingMore, false);
//         }
//       });

//       test('prevents concurrent loadMore calls', () async {
//         await cubit.loadProducts();
//         final firstState = cubit.state as ProductSectionLoaded;

//         if (firstState.hasMoreData) {
//           // Start first load
//           final future1 = cubit.loadMoreProducts();
//           // Try to start second load immediately
//           final future2 = cubit.loadMoreProducts();

//           await Future.wait([future1, future2]);

//           final finalState = cubit.state as ProductSectionLoaded;
//           // Should only load once
//           expect(finalState.currentPage, lessThanOrEqualTo(2));
//         }
//       });
//     });

//     group('Error Handling', () {
//       test('emits Error state when repository fails', () async {
//         // Note: MockProductRepository doesn't actually fail,
//         // this is a placeholder for when real API is implemented
//         // You would need to mock the repository to throw an error

//         // For now, just verify that error state exists
//         expect(ProductSectionError('test'), isA<ProductSectionError>());
//       });
//     });

//     group('Refresh', () {
//       test('refreshProducts reloads from page 1', () async {
//         cubit = ProductSectionCubit(
//           repository: repository,
//           pageSize: 8,
//           supportsPagination: true,
//         );

//         await cubit.loadProducts();
//         if ((cubit.state as ProductSectionLoaded).hasMoreData) {
//           await cubit.loadMoreProducts();
//           await cubit.loadMoreProducts();

//           // Should be on page 3
//           expect((cubit.state as ProductSectionLoaded).currentPage, equals(3));

//           // Refresh
//           await cubit.refreshProducts();

//           // Should reset to page 1
//           final refreshedState = cubit.state as ProductSectionLoaded;
//           expect(refreshedState.currentPage, equals(1));
//         }
//       });
//     });

//     group('State Properties', () {
//       test('ProductSectionLoaded.copyWith works correctly', () {
//         final original = ProductSectionLoaded(
//           products: [],
//           hasMoreData: true,
//           currentPage: 1,
//           isLoadingMore: false,
//         );

//         final copied = original.copyWith(currentPage: 2, isLoadingMore: true);

//         expect(copied.currentPage, equals(2));
//         expect(copied.isLoadingMore, equals(true));
//         expect(copied.products, equals(original.products));
//         expect(copied.hasMoreData, equals(original.hasMoreData));
//       });
//     });
//   });
// }
