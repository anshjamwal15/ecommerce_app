import 'package:flutter/foundation.dart';
import '../data/repositories/category_repository.dart';
import '../data/models/category_model.dart';

class CategoryController extends ChangeNotifier {
  final CategoryRepository _categoryRepository;

  CategoryController({required CategoryRepository categoryRepository})
      : _categoryRepository = categoryRepository {
    loadAllCategories();
  }

  List<CategoryModel> _categories = [];
  List<CategoryModel> _featuredCategories = [];
  CategoryModel? _selectedCategory;
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  List<CategoryModel> get featuredCategories => _featuredCategories;
  CategoryModel? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllCategories() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _categories = await _categoryRepository.getAllCategories();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<CategoryModel>> getAllCategoriesStream() {
    return _categoryRepository.getAllCategoriesStream();
  }

  Future<void> loadFeaturedCategories() async {
    try {
      _featuredCategories = await _categoryRepository.getFeaturedCategories();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadCategoryById(String categoryId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _selectedCategory = await _categoryRepository.getCategoryById(categoryId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void selectCategory(CategoryModel category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearSelectedCategory() {
    _selectedCategory = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
