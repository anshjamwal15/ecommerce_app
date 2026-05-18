import 'package:flutter/foundation.dart';
import '../data/repositories/order_repository.dart';
import '../data/models/order_model.dart';

class OrderController extends ChangeNotifier {
  final OrderRepository _orderRepository;
  final String userId;

  OrderController({
    required OrderRepository orderRepository,
    required this.userId,
  }) : _orderRepository = orderRepository {
    loadUserOrders();
  }

  List<OrderModel> _orders = [];
  List<OrderModel> _activeOrders = [];
  List<OrderModel> _deliveredOrders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  List<OrderModel> get activeOrders => _activeOrders;
  List<OrderModel> get deliveredOrders => _deliveredOrders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadUserOrders() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _orders = await _orderRepository.getUserOrders(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<OrderModel>> getUserOrdersStream() {
    return _orderRepository.getUserOrdersStream(userId);
  }

  Future<void> loadActiveOrders() async {
    try {
      _activeOrders = await _orderRepository.getActiveOrders(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadDeliveredOrders() async {
    try {
      _deliveredOrders = await _orderRepository.getDeliveredOrders(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadOrderById(String orderId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _selectedOrder = await _orderRepository.getOrderById(orderId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<OrderModel?> getOrderByIdStream(String orderId) {
    return _orderRepository.getOrderByIdStream(orderId);
  }

  Future<void> loadOrdersByStatus(OrderStatus status) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _orders = await _orderRepository.getOrdersByStatus(userId, status);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<String?> createOrder(OrderModel order) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final orderId = await _orderRepository.createOrder(order);

      _isLoading = false;
      notifyListeners();
      return orderId;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _orderRepository.updateOrderStatus(orderId, status);
      await loadUserOrders();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _orderRepository.cancelOrder(orderId);
      await loadUserOrders();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
