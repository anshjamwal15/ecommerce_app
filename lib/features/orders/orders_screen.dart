import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ecommerce_app/auth/auth.dart';
import 'package:provider/provider.dart' as provider;
import '../../data/models/order_model.dart';
import '../../data/repositories/order_repository.dart';
import '../../controllers/cart_controller.dart';
import '../home/widgets/custom_bottom_nav_bar.dart';

enum _FilterTab { all, onTheWay, delivered }

// ─── Providers ────────────────────────────────────────────────────────────────
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

final userOrdersStreamProvider = StreamProvider.autoDispose<List<OrderModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream.value([]);
  }
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getUserOrdersStream(user.id);
});

// ─── Screen ───────────────────────────────────────────────────────────────────
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  _FilterTab _activeFilter = _FilterTab.all;

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    switch (_activeFilter) {
      case _FilterTab.all:
        return orders;
      case _FilterTab.onTheWay:
        return orders
            .where((o) => o.status == OrderStatus.onTheWay || 
                         o.status == OrderStatus.processing ||
                         o.status == OrderStatus.pending)
            .toList();
      case _FilterTab.delivered:
        return orders
            .where((o) => o.status == OrderStatus.delivered)
            .toList();
    }
  }

  int _countActiveOrders(List<OrderModel> orders) {
    return orders.where((o) => 
      o.status == OrderStatus.onTheWay || 
      o.status == OrderStatus.processing ||
      o.status == OrderStatus.pending
    ).length;
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(userOrdersStreamProvider);
    final cartController = provider.Provider.of<CartController?>(context);
    final cartItemCount = cartController?.itemCount ?? 0;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: scheme.onSurface, size: 20),
            onPressed: () => context.pop(),
          ),
        ),
        title: Text(
          'My Orders',
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: Icon(Icons.shopping_bag_outlined, color: scheme.onSurface, size: 20),
                  onPressed: () => context.push('/cart'),
                ),
                if (cartItemCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          cartItemCount > 9 ? '9+' : '$cartItemCount',
                          style: TextStyle(
                            color: scheme.onPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: const CustomBottomNavBar(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          _buildHeader(),
      
          // ── Filter Tabs ─────────────────────────────────────────────────
          _buildFilterTabs(),
      
          const SizedBox(height: 8),
      
          // ── Order List ──────────────────────────────────────────────────
          Expanded(
            child: ordersAsync.when(
              data: (orders) {
                final filteredOrders = _filterOrders(orders);
                final totalOrders = orders.length;
                final pendingOrders = _countActiveOrders(orders);
      
                if (filteredOrders.isEmpty) {
                  return _buildEmptyState();
                }
      
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredOrders.length + 1, // +1 for year-in-review
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index < filteredOrders.length) {
                      return _OrderCard(order: filteredOrders[index]);
                    }
                    return _YearInReviewBanner(
                      totalOrders: totalOrders,
                      pending: pendingOrders,
                    );
                  },
                );
              },
              loading: () => Center(
                child: CircularProgressIndicator(color: scheme.primary),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load orders',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
          ),
          const SizedBox(height: 16),
          Text(
            'No orders yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start shopping to see your orders here',
            style: TextStyle(
              fontSize: 14,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Start Shopping',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order History',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage and track your recent purchases',
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          _FilterChip(
            label: 'All Orders',
            isSelected: _activeFilter == _FilterTab.all,
            onTap: () => setState(() => _activeFilter = _FilterTab.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'On the way',
            isSelected: _activeFilter == _FilterTab.onTheWay,
            onTap: () => setState(() => _activeFilter = _FilterTab.onTheWay),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Delivered',
            isSelected: _activeFilter == _FilterTab.delivered,
            onTap: () => setState(() => _activeFilter = _FilterTab.delivered),
          ),
        ],
      ),
    );
  }
}

// ─── Filter Chip ──────────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color:
                isSelected ? scheme.primary : scheme.outline.withValues(alpha: 0.45),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

// ─── Order Card ───────────────────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final OrderModel order;

  const _OrderCard({required this.order});

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isActive = order.status == OrderStatus.onTheWay ||
        order.status == OrderStatus.processing ||
        order.status == OrderStatus.pending;
    final isDelivered = order.status == OrderStatus.delivered;
    final isCancelled = order.status == OrderStatus.cancelled;

    // Get product images from order items
    final imageUrls = order.items.map((item) => item.productImage).toList();
    final displayImages = imageUrls.take(2).toList();
    final extraCount = order.items.length - displayImages.length;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.35 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Status Row ─────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isActive)
                  Text(
                    'ACTIVE ORDER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                      letterSpacing: 0.8,
                    ),
                  )
                else
                  Text(
                    _formatDate(order.placedAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                _StatusBadge(status: order.status),
              ],
            ),

            const SizedBox(height: 6),

            // ── Order Number ───────────────────────────────────────────────
            Text(
              'Order #${order.orderNumber}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),

            if (isActive) ...[
              const SizedBox(height: 2),
              Text(
                'Placed on ${_formatDate(order.placedAt)} • ${order.items.length} items',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],

            const SizedBox(height: 12),

            // ── Product Images ─────────────────────────────────────────────
            _ProductImages(
              imageUrls: displayImages,
              extraCount: extraCount > 0 ? extraCount : 0,
            ),

            const SizedBox(height: 16),

            // ── Action Buttons ─────────────────────────────────────────────
            if (isActive) ...[
              _PrimaryButton(
                icon: Icons.local_shipping_outlined,
                label: 'Track Order',
                onTap: () {},
              ),
              const SizedBox(height: 8),
              _SecondaryButton(
                label: 'View Details',
                onTap: () {},
              ),
            ] else if (isDelivered) ...[
              _SecondaryButton(
                label: 'Buy Again',
                onTap: () {},
              ),
            ] else if (isCancelled) ...[
              _SecondaryButton(
                label: 'View Details',
                onTap: () {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    switch (status) {
      case OrderStatus.pending:
        return Row(
          children: const [
            Icon(Icons.schedule, size: 14, color: Color(0xFFF59E0B)),
            SizedBox(width: 4),
            Text(
              'Pending',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF59E0B),
              ),
            ),
          ],
        );
      case OrderStatus.processing:
        return Row(
          children: [
            Icon(Icons.sync, size: 14, color: accent),
            const SizedBox(width: 4),
            Text(
              'Processing',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ],
        );
      case OrderStatus.onTheWay:
        return Row(
          children: [
            Icon(Icons.circle, size: 8, color: accent),
            const SizedBox(width: 4),
            Text(
              'On the way',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ],
        );
      case OrderStatus.delivered:
        return Row(
          children: const [
            Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF16A34A)),
            SizedBox(width: 4),
            Text(
              'Delivered',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF16A34A),
              ),
            ),
          ],
        );
      case OrderStatus.cancelled:
        return Row(
          children: [
            Icon(Icons.cancel_outlined, size: 14, color: Theme.of(context).colorScheme.outline),
            const SizedBox(width: 4),
            Text(
              'Cancelled',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        );
    }
  }
}

// ─── Product Images Row ───────────────────────────────────────────────────────
class _ProductImages extends StatelessWidget {
  final List<String> imageUrls;
  final int extraCount;

  const _ProductImages({
    required this.imageUrls,
    required this.extraCount,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        ...imageUrls.map(
          (url) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                url,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.image_outlined,
                    color: scheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (extraCount > 0)
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '+$extraCount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Primary Button ───────────────────────────────────────────────────────────
class _PrimaryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 46,
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: scheme.onInverseSurface, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: scheme.onInverseSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Secondary Button ─────────────────────────────────────────────────────────
class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SecondaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 46,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.45)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Year in Review Banner ────────────────────────────────────────────────────
class _YearInReviewBanner extends StatelessWidget {
  final int totalOrders;
  final int pending;

  const _YearInReviewBanner({
    required this.totalOrders,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sparkle icon
          const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
          const SizedBox(height: 10),

          const Text(
            'Year in Review',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "You've saved over \$240 this year with\nVogueStore Rewards.",
            style: TextStyle(
              color: Color(0xFFBFDBFE),
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          // Stats row
          Row(
            children: [
              _StatItem(value: '$totalOrders', label: 'TOTAL ORDERS'),
              const SizedBox(width: 40),
              _StatItem(value: '$pending', label: 'PENDING'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFBFDBFE),
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
