import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../home/widgets/custom_app_bar.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/order_model.dart';

/// Accent color for discounted totals / highlights (readable in light & dark).
const _kDiscountAccent = Color(0xFFFF6B35);

// ─── Checkout Screen ──────────────────────────────────────────────────────────
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _promoCodeController = TextEditingController();
  double _discount = 0.0;
  
  // Flag to prevent redirect during order placement
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartController = context.watch<CartController?>();
    final scheme = Theme.of(context).colorScheme;

    // Show not authenticated state
    if (cartController == null) {
      return Scaffold(
        backgroundColor: scheme.surface,
        appBar: CustomAppBar(
          cartItemCount: 0,
          onCartTap: () {},
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.person_outline,
                size: 100,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                'Please login to checkout',
                style: TextStyle(
                  fontSize: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final cartItems = cartController.cartItems;
    final subtotal = cartController.subtotal;
    final totalPayment = subtotal - _discount;

    // Show empty cart state if cart is empty (unless we're placing an order)
    if (cartItems.isEmpty && !_isPlacingOrder) {
      return Scaffold(
        backgroundColor: scheme.surface,
        appBar: AppBar(
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: scheme.onSurface),
            onPressed: () => context.pushReplacement("/home"),
          ),
          title: Text(
            'Checkout',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 100,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                'Your cart is empty',
                style: TextStyle(
                  fontSize: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: scheme.onSurface),
          onPressed: () => context.pushReplacement("/home"),
        ),
        title: Text(
          'Checkout',
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Cart items list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return _CartItemCard(
                    item: item,
                    onQuantityChanged: (newQty) {
                      if (newQty > 0) {
                        cartController.updateQuantity(item.id, newQty);
                      }
                    },
                    onRemove: () {
                      cartController.removeFromCart(item.id);
                    },
                    onToggleFavorite: () {
                      // Toggle favorite logic here
                    },
                  );
                },
              ),
            ),

            // Bottom section with promo code and summary
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        scheme.shadow.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.35 : 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Promo code section
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _promoCodeController,
                            decoration: InputDecoration(
                              hintText: 'Promo Code',
                              hintStyle: TextStyle(
                                color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                                fontSize: 15,
                              ),
                              filled: true,
                              fillColor: scheme.surfaceContainerHighest,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _applyPromoCode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: scheme.inverseSurface,
                            foregroundColor: scheme.onInverseSurface,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Apply',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Order summary
                    _SummaryRow(
                      label: 'Order Amount',
                      value: '\$${subtotal.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 12),
                    _SummaryRow(
                      label: 'Discount',
                      value: '\$${_discount.toStringAsFixed(2)}',
                      valueColor: _kDiscountAccent,
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    _SummaryRow(
                      label: 'Total Payment',
                      value: '\$${totalPayment.toStringAsFixed(2)}',
                      isTotal: true,
                    ),

                    const SizedBox(height: 24),

                    // Checkout button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _placeOrder(cartController),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: scheme.inverseSurface,
                          foregroundColor: scheme.onInverseSurface,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Proceed to Pay',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _applyPromoCode() {
    final code = _promoCodeController.text.trim().toUpperCase();
    
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a promo code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Simple promo code logic (you can expand this)
    double discount = 0.0;
    if (code == 'SAVE10') {
      final cartController = context.read<CartController?>();
      if (cartController != null) {
        discount = cartController.subtotal * 0.10; // 10% discount
      }
    } else if (code == 'SAVE20') {
      final cartController = context.read<CartController?>();
      if (cartController != null) {
        discount = cartController.subtotal * 0.20; // 20% discount
      }
    }

    if (discount > 0) {
      setState(() {
        _discount = discount;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code applied! You saved \$${discount.toStringAsFixed(2)}'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid promo code'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _placeOrder(CartController cartController) async {
    final orderController = context.read<OrderController?>();
    final currentUser = FirebaseAuth.instance.currentUser;

    // Validate user is authenticated
    if (orderController == null || currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to place an order'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Set flag to prevent cart empty redirect
    setState(() {
      _isPlacingOrder = true;
    });

    // Show loading indicator
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Center(
        child: CircularProgressIndicator(color: scheme.primary),
      ),
    );

    try {
      final cartItems = cartController.cartItems;
      final subtotal = cartController.subtotal;
      final tax = 0.0; // No tax in new design
      final shipping = 0.0; // Free shipping
      final total = subtotal - _discount;

      // Convert cart items to order items
      final orderItems = cartItems.map((cartItem) {
        return OrderItem(
          productId: cartItem.productId,
          productName: cartItem.productName,
          productImage: cartItem.productImage,
          variant: cartItem.variant,
          size: cartItem.size,
          quantity: cartItem.quantity,
          price: cartItem.price,
        );
      }).toList();

      // Create default shipping address
      final shippingAddress = ShippingAddress(
        fullName: currentUser.displayName ?? 'Customer',
        street: 'Default Address',
        city: 'City',
        state: null,
        postalCode: '00000',
        country: 'USA',
      );

      // Generate order number
      final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}';

      // Create order model
      final order = OrderModel(
        orderId: '', // Will be generated by Firestore
        orderNumber: orderNumber,
        userId: currentUser.uid,
        userEmail: currentUser.email ?? '',
        items: orderItems,
        shippingAddress: shippingAddress,
        paymentMethod: 'Credit Card',
        paymentStatus: 'Paid',
        subtotal: subtotal,
        tax: tax,
        shipping: shipping,
        total: total,
        status: OrderStatus.pending,
        trackingNumber: null,
        estimatedDelivery: DateTime.now().add(const Duration(days: 7)),
        placedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create order in Firebase
      final orderId = await orderController.createOrder(order);

      if (orderId == null) {
        // Order creation failed
        if (!mounted) return;
        setState(() {
          _isPlacingOrder = false;
        });
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              orderController.errorMessage ?? 'Failed to place order',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Navigate to success screen FIRST (before clearing cart)
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      
      // Navigate immediately using pushReplacement to prevent back navigation
      context.pushReplacement('/order-success?orderNumber=$orderNumber&orderId=$orderId');
      
      // Clear the cart AFTER navigation
      await cartController.clearCart();
      
    } catch (e) {
      // Handle any unexpected errors
      debugPrint("Order placement error: ${e.toString()}");
      if (!mounted) return;
      setState(() {
        _isPlacingOrder = false;
      });
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error placing order: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// ─── Cart Item Card ───────────────────────────────────────────────────────────
class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final Function(int) onQuantityChanged;
  final VoidCallback onRemove;
  final VoidCallback onToggleFavorite;

  const _CartItemCard({
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              item.productImage,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.image_outlined,
                  color: scheme.onSurfaceVariant,
                  size: 40,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name and favorite
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.productName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                  ],
                ),
                const SizedBox(height: 8),

                // Rating
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      item.rating?.toString() ?? '3.5',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Price and quantity controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                      ),
                    ),
                    Row(
                      children: [
                        // Decrease button
                        GestureDetector(
                          onTap: () {
                            if (item.quantity > 1) {
                              onQuantityChanged(item.quantity - 1);
                            }
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.remove,
                              color: scheme.onSurfaceVariant,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${item.quantity}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Increase button
                        GestureDetector(
                          onTap: () => onQuantityChanged(item.quantity + 1),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: scheme.inverseSurface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add,
                              color: scheme.onInverseSurface,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Delete button
          GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.delete_outline,
                color: _kDiscountAccent,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Row ──────────────────────────────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final defaultColor = scheme.onSurface;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 15,
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            color: defaultColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? defaultColor,
          ),
        ),
      ],
    );
  }
}
