import 'package:flutter/foundation.dart';
import '../data/repositories/cart_repository.dart';
import '../data/models/cart_item_model.dart';

class CartController extends ChangeNotifier {
  final CartRepository _cartRepository;
  final String userId;

  CartController({
    required CartRepository cartRepository,
    required this.userId,
  }) : _cartRepository = cartRepository {
    loadCartItems();
  }

  List<CartItemModel> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItemModel> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  Future<void> loadCartItems() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _cartItems = await _cartRepository.getCartItems(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<CartItemModel>> getCartItemsStream() {
    return _cartRepository.getCartItemsStream(userId);
  }

  Future<bool> addToCart(CartItemModel cartItem) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _cartRepository.addToCart(userId, cartItem);
      await loadCartItems();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuantity(String cartItemId, int quantity) async {
    if (quantity < 1) return false;

    try {
      _errorMessage = null;
      notifyListeners();

      await _cartRepository.updateCartItemQuantity(
        userId: userId,
        cartItemId: cartItemId,
        quantity: quantity,
      );
      await loadCartItems();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> incrementQuantity(String cartItemId) async {
    final item = _cartItems.firstWhere((item) => item.id == cartItemId);
    return await updateQuantity(cartItemId, item.quantity + 1);
  }

  Future<bool> decrementQuantity(String cartItemId) async {
    final item = _cartItems.firstWhere((item) => item.id == cartItemId);
    if (item.quantity <= 1) {
      return await removeFromCart(cartItemId);
    }
    return await updateQuantity(cartItemId, item.quantity - 1);
  }

  Future<bool> removeFromCart(String cartItemId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _cartRepository.removeFromCart(userId, cartItemId);
      await loadCartItems();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearCart() async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _cartRepository.clearCart(userId);
      _cartItems = [];
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> isProductInCart(String productId) async {
    try {
      return await _cartRepository.isProductInCart(userId, productId);
    } catch (e) {
      return false;
    }
  }

  Future<bool> isProductVariantInCart({
    required String productId,
    String? variant,
    String? color,
    String? size,
  }) async {
    try {
      return await _cartRepository.isProductVariantInCart(
        userId: userId,
        productId: productId,
        variant: variant,
        color: color,
        size: size,
      );
    } catch (e) {
      return false;
    }
  }

  Future<CartItemModel?> getCartItemByProductVariant({
    required String productId,
    String? variant,
    String? color,
    String? size,
  }) async {
    try {
      return await _cartRepository.getCartItemByProductVariant(
        userId: userId,
        productId: productId,
        variant: variant,
        color: color,
        size: size,
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> batchAddToCart(List<CartItemModel> items) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _cartRepository.batchAddToCart(userId, items);
      await loadCartItems();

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
