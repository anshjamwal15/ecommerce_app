import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/local_storage_service.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../repositories/fakestore_product_repository.dart';

/// Shared Fake Store catalog for home, browse, detail, search.
final fakeStoreProductRepositoryProvider =
    Provider<FakeStoreProductRepository>((ref) {
  return FakeStoreProductRepository();
});

/// Category pills backed by Fake Store `/products/categories`.
final catalogCategoriesProvider =
    FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.watch(fakeStoreProductRepositoryProvider);
  return repo.getCategoriesAsModels();
});

/// Featured / recommended subset. [categorySlugOrEmpty]: empty string loads all catalog.
final featuredCatalogProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, categorySlugOrEmpty) async {
  final repo = ref.watch(fakeStoreProductRepositoryProvider);
  final slug = categorySlugOrEmpty.trim();
  return repo.getFeaturedProducts(
    limit: 6,
    categorySlug: slug.isEmpty ? null : slug,
  );
});

/// Recently viewed (SharedPreferences IDs); invalidate after viewing a detail page.
final recentlyViewedProductsProvider =
    FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  final ids = await LocalStorageService.getRecentlyViewedProductIds();
  if (ids.isEmpty) return [];
  final repo = ref.watch(fakeStoreProductRepositoryProvider);
  return repo.getProductsByIds(ids);
});

/// Loads catalog slices from an in-memory list (Fake Store payloads are tiny).
final paginatedCatalogProvider = StateNotifierProvider<
    PaginatedCatalogNotifier,
    AsyncValue<List<ProductModel>>>((ref) {
  final repo = ref.watch(fakeStoreProductRepositoryProvider);
  return PaginatedCatalogNotifier(repo);
});

class PaginatedCatalogNotifier
    extends StateNotifier<AsyncValue<List<ProductModel>>> {
  PaginatedCatalogNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    loadInitialProducts();
  }

  static const _pageSize = 10;

  final FakeStoreProductRepository _repository;
  List<ProductModel> _fullCatalog = [];
  int _revealedCount = 0;
  String? _categorySlugFilter;
  bool _hasMore = false;
  bool _isLoadingMore = false;

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  Future<void> loadInitialProducts({String? categorySlug}) async {
    state = const AsyncValue.loading();
    _categorySlugFilter = categorySlug;
    _fullCatalog = [];
    _revealedCount = 0;
    _hasMore = false;

    try {
      final slug = categorySlug == null ||
              categorySlug.isEmpty ||
              categorySlug.toLowerCase() == 'all'
          ? null
          : categorySlug;
      _fullCatalog = await _repository.getProducts(categorySlug: slug);
      _revealedCount = _fullCatalog.length < _pageSize
          ? _fullCatalog.length
          : _pageSize;
      _hasMore = _revealedCount < _fullCatalog.length;
      state = AsyncValue.data(_fullCatalog.take(_revealedCount).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    try {
      final next = _revealedCount + _pageSize;
      _revealedCount =
          next > _fullCatalog.length ? _fullCatalog.length : next;
      _hasMore = _revealedCount < _fullCatalog.length;
      state = AsyncValue.data(_fullCatalog.take(_revealedCount).toList());
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    await loadInitialProducts(categorySlug: _categorySlugFilter);
  }
}
