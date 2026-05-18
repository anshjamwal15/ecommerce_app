import 'package:flutter/foundation.dart';
import '../data/repositories/wishlist_repository.dart';
import '../data/models/wishlist_item_model.dart';

class WishlistController extends ChangeNotifier {
  final WishlistRepository _wishlistRepository;
  final String userId;

  WishlistController({
    required WishlistRepository wishlistRepository,
    required this.userId,
  }) : _wishlistRepository = wishlistRepository {
    loadWishlistItems();
  }

  List<WishlistItemModel> _wishlistItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<WishlistItemModel> get wishlistItems => _wishlistItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _wishlistItems.length;

  Future<void> loadWishlistItems() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _wishlistItems = await _wishlistRepository.getWishlistItems(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<WishlistItemModel>> getWishlistItemsStream() {
    return _wishlistRepository.getWishlistItemsStream(userId);
  }

  Future<bool> addToWishlist(WishlistItemModel item) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _wishlistRepository.addToWishlist(userId, item);
      await loadWishlistItems();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeFromWishlist(String wishlistItemId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _wishlistRepository.removeFromWishlist(userId, wishlistItemId);
      await loadWishlistItems();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeProductFromWishlist(String productId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _wishlistRepository.removeProductFromWishlist(userId, productId);
      await loadWishlistItems();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleWishlist(WishlistItemModel item) async {
    final isInWishlist = await _wishlistRepository.isInWishlist(userId, item.productId);
    
    if (isInWishlist) {
      return await removeProductFromWishlist(item.productId);
    } else {
      return await addToWishlist(item);
    }
  }

  Future<bool> isInWishlist(String productId) async {
    try {
      return await _wishlistRepository.isInWishlist(userId, productId);
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearWishlist() async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _wishlistRepository.clearWishlist(userId);
      _wishlistItems = [];
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
