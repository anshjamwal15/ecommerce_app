import '../datasources/fakestore_product_remote_datasource.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class FakeStoreProductRepository {
  FakeStoreProductRepository({FakeStoreProductRemoteDatasource? remote})
      : _remote = remote ?? FakeStoreProductRemoteDatasource();

  final FakeStoreProductRemoteDatasource _remote;

  /// Loads all products when [categorySlug] is null or `"All"`; otherwise Fake Store category endpoint.
  Future<List<ProductModel>> getProducts({String? categorySlug}) async {
    final raw = categorySlug == null ||
            categorySlug.isEmpty ||
            categorySlug.toLowerCase() == 'all'
        ? await _remote.fetchProducts()
        : await _remote.fetchProductsInCategory(categorySlug);
    return raw.map(ProductModel.fromFakeStoreJson).toList();
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final raw = await _remote.fetchProductById(id.trim());
      return ProductModel.fromFakeStoreJson(raw);
    } catch (e) {
      return null;
    }
  }

  /// Preserves [orderedIds]; skips IDs that are missing remotely.
  Future<List<ProductModel>> getProductsByIds(List<String> orderedIds) async {
    final result = <ProductModel>[];
    for (final raw in orderedIds) {
      final id = raw.trim();
      if (id.isEmpty) continue;
      final p = await getProductById(id);
      if (p != null) {
        result.add(p);
      }
    }
    return result;
  }

  /// Builds category chips mapped to Fake Store slugs (`CategoryModel.id` is API slug).
  Future<List<CategoryModel>> getCategoriesAsModels() async {
    final labels = FakeStoreCatalogLabels.bySlug;
    final slugs = await _remote.fetchCategories();
    final now = DateTime.now();
    return slugs.map((slug) {
      final name = labels[slug] ??
          '${slug[0].toUpperCase()}${slug.length > 1 ? slug.substring(1) : ''}';
      return CategoryModel(
        id: slug,
        name: name,
        description: '',
        itemCount: 0,
        icon: null,
        imageUrl: null,
        isFeatured: false,
        isNew: false,
        displayOrder: 0,
        createdAt: now,
        updatedAt: now,
      );
    }).toList();
  }

  /// Client-side filter (title/description/category).
  Future<List<ProductModel>> searchProducts(String rawQuery) async {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return [];

    final all = await _remote.fetchProducts();
    final products = all.map(ProductModel.fromFakeStoreJson).toList();
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query) ||
              p.category.toLowerCase().contains(query),
        )
        .toList();
  }

  /// First [limit] catalog items across "All".
  Future<List<ProductModel>> getFeaturedProducts({
    required int limit,
    String? categorySlug,
  }) async {
    final items = categorySlug == null ||
            categorySlug.isEmpty ||
            categorySlug.toLowerCase() == 'all'
        ? await getProducts()
        : await getProducts(categorySlug: categorySlug);
    return items.take(limit).toList();
  }
}

/// Readable labels matching [Fake Store](https://fakestoreapi.com/docs) category strings.
abstract final class FakeStoreCatalogLabels {
  static const Map<String, String> bySlug = {
    'electronics': 'Electronics',
    'jewelery': 'Jewelery',
    "men's clothing": "Men's clothing",
    "women's clothing": "Women's clothing",
  };
}
