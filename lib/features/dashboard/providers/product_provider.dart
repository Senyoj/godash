import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/product_model.dart';
import '../data/record_repository.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

enum ViewMode { list, grid }

final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.list);

class ProductListNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() => _fetch();

  Future<List<Product>> _fetch() =>
      ref.read(recordRepositoryProvider).fetchRecords();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> deleteProduct(String id) async {
    final previous = state.valueOrNull ?? [];
    state = AsyncData(previous.where((p) => p.id != id).toList());
    try {
      await ref.read(recordRepositoryProvider).deleteRecord(id);
    } catch (e, st) {
      state = AsyncData(previous);
      state = AsyncError(e, st);
    }
  }
}

final productListProvider =
    AsyncNotifierProvider<ProductListNotifier, List<Product>>(
  ProductListNotifier.new,
);

final filteredProductsProvider =
    Provider<AsyncValue<List<Product>>>((ref) {
  final products = ref.watch(productListProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  return products.whenData((list) {
    if (query.isEmpty) return list;
    return list
        .where((p) =>
            p.name.toLowerCase().contains(query) ||
            p.barcode.toLowerCase().contains(query) ||
            p.category.toLowerCase().contains(query))
        .toList(growable: false);
  });
});
