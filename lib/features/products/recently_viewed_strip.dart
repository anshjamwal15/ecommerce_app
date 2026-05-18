import 'package:ecommerce_app/data/providers/catalog_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/product_model.dart';

/// Horizontal carousel of persisted recently viewed Fake Store IDs.
class RecentlyViewedStrip extends ConsumerWidget {
  const RecentlyViewedStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(recentlyViewedProductsProvider);

    return productsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (List<ProductModel> products) {
        if (products.isEmpty) return const SizedBox.shrink();

        final theme = Theme.of(context);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recently viewed',
                      style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ) ??
                          TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 188,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final imageUrl = product.images.isNotEmpty
                        ? product.images.first
                        : null;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          context.push('/products/${product.id}'),
                      child: SizedBox(
                        width: 140,
                        height: 188,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: imageUrl != null
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (_, __, ___) =>
                                            ColoredBox(
                                              color: theme.colorScheme.surfaceContainerHighest,
                                              child: Icon(
                                                Icons.image_not_supported,
                                                color: theme.colorScheme.onSurfaceVariant,
                                              ),
                                            ),
                                      )
                                    : ColoredBox(
                                        color: theme.colorScheme.surfaceContainerHighest,
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ) ??
                                  TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: theme.colorScheme.onSurface,
                                      ) ??
                                      TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                ),
                                if (product.rating > 0) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.star,
                                    size: 14,
                                    color: Color(0xFFFFC107),
                                  ),
                                  Text(
                                    product.rating.toStringAsFixed(1),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemCount: products.length,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
