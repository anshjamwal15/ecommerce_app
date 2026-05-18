import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int? currentIndex;
  final ValueChanged<int>? onTap;

  const CustomBottomNavBar({
    super.key,
    this.currentIndex,
    this.onTap,
  });

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_rounded, route: '/home'),
    _NavItem(icon: Icons.storefront_outlined, route: '/products'),
    _NavItem(icon: Icons.shopping_cart_outlined, route: '/cart'),
    _NavItem(icon: Icons.favorite_border_rounded, route: '/wishlist'),
    _NavItem(icon: Icons.person_outline_rounded, route: '/profile'),
  ];

  /// Determines the current index based on the current route
  int _getCurrentIndex(BuildContext context) {
    if (currentIndex != null) {
      return currentIndex!;
    }

    final location = GoRouterState.of(context).uri.path;

    for (int i = 0; i < _items.length; i++) {
      if (location.startsWith(_items[i].route ?? '')) {
        return i;
      }
    }

    return 0;
  }

  void _handleTap(BuildContext context, int index) {
    if (onTap != null) {
      onTap!(index);
      return;
    }

    final route = _items[index].route;
    if (route != null) {
      context.go(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = _getCurrentIndex(context);
    final scheme = Theme.of(context).colorScheme;
    final shadowA = scheme.brightness == Brightness.dark ? 0.35 : 0.15;
    final shadowB = scheme.brightness == Brightness.dark ? 0.2 : 0.08;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: shadowA),
            blurRadius: 30,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: shadowB),
            blurRadius: 15,
            spreadRadius: -5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isSelected = index == activeIndex;

          return GestureDetector(
            onTap: () => _handleTap(context, index),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 48,
              height: 48,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color:
                    isSelected ? scheme.inverseSurface : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                size: 24,
                color: isSelected
                    ? scheme.onInverseSurface
                    : scheme.onSurface.withValues(alpha: 0.62),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String? route;

  const _NavItem({required this.icon, this.route});
}
