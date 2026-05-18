import 'package:flutter/foundation.dart';
import '../data/repositories/fakestore_product_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/models/product_model.dart';

class ProductController extends ChangeNotifier {
  final ProductRepository _productRepository;
  final FakeStoreProductRepository _catalogRepository;

  ProductController({
    required ProductRepository productRepository,
    required FakeStoreProductRepository catalogRepository,
  })  : _productRepository = productRepository,
        _catalogRepository = catalogRepository;

  List<ProductModel> _products = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _newArrivals = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _errorMessage;

  List<ProductModel> get products => _products;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get newArrivals => _newArrivals;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllProducts() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _products = await _productRepository.getAllProducts();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadFeaturedProducts({int limit = 10}) async {
    try {
      _featuredProducts = await _productRepository.getFeaturedProducts(limit: limit);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadNewArrivals({int limit = 10}) async {
    try {
      _newArrivals = await _productRepository.getNewArrivals(limit: limit);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadProductById(String productId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _selectedProduct =
          await _catalogRepository.getProductById(productId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadProductsByCategory(String categoryId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _products = await _productRepository.getProductsByCategory(categoryId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> searchProducts(String query) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _products = await _productRepository.searchProducts(query);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> filterByPriceRange({
    required double minPrice,
    required double maxPrice,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _products = await _productRepository.getProductsByPriceRange(
        minPrice: minPrice,
        maxPrice: maxPrice,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadProductsWithFilters({
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
    int? limit,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _products = await _productRepository.getProductsWithFilters(
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
        inStock: inStock,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> checkProductStock(String productId, int quantity) async {
    try {
      return await _productRepository.checkProductStock(productId, quantity);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearSelectedProduct() {
    _selectedProduct = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
