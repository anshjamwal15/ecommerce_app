import 'package:ecommerce_app/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as provider;

import '../../controllers/cart_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/wishlist_item_model.dart';
import '../../data/providers/catalog_providers.dart';
import '../../widgets/catalog_loading_placeholder.dart';
import '../home/widgets/custom_app_bar.dart';
import '../home/widgets/custom_bottom_nav_bar.dart';

import 'recently_viewed_strip.dart';

/// Product list screen with pagination
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _searchFocusNode = FocusNode();
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  bool _showSearchResults = false;
  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onSearchFocusChange);
  }

  void _onSearchFocusChange() {
    if (!_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
      setState(() {
        _showSearchResults = false;
      });
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _showSearchResults = true;
    });

    try {
      final repository = ref.read(fakeStoreProductRepositoryProvider);
      final results = await repository.searchProducts(query);

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
      }
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchResults = [];
      _showSearchResults = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.removeListener(_onSearchFocusChange);
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final productsAsync = ref.watch(paginatedCatalogProvider);
    final notifier = ref.read(paginatedCatalogProvider.notifier);
    final cartController = provider.Provider.of<CartController?>(context);
    final authController = provider.Provider.of<AuthController>(context);
    final cartItemCount = cartController?.itemCount ?? 0;

    return Scaffold(
      appBar: CustomAppBar(
        cartItemCount: cartItemCount,
        onCartTap: () => context.push('/cart'),
        userName: authController.userProfile?.displayName ?? 
                            authController.currentUser?.displayName ?? 
                            'Guest User',
      ),
      floatingActionButton: const CustomBottomNavBar(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SafeArea(
        child: Stack(
          children: [
            productsAsync.when(
              loading: () => const SizedBox(
                height: 420,
                child: CatalogGridShimmer(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => notifier.loadInitialProducts(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return const Center(child: Text('No products available'));
                }

                return RefreshIndicator(
                  color: scheme.primary,
                  onRefresh: () async {
                    ref.invalidate(recentlyViewedProductsProvider);
                    await ref
                        .read(paginatedCatalogProvider.notifier)
                        .refresh();
                  },
                  child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // ── Search bar ──────────────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: scheme.outline.withValues(alpha: 0.35),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            style: TextStyle(color: scheme.onSurface),
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            cursorColor: scheme.primary,
                            onChanged: (value) {
                              _performSearch(value);
                            },
                            decoration: InputDecoration(
                              hintText:
                                  'Search products, brands, categories...',
                              hintStyle: TextStyle(
                                color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: scheme.onSurfaceVariant,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(
                                        Icons.clear,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                      onPressed: _clearSearch,
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: RecentlyViewedStrip()),

                    // ── Categories ──────────────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Consumer(
                        builder: (context, ref, child) {
                          final categoriesAsync = ref.watch(catalogCategoriesProvider);
                          
                          return categoriesAsync.when(
                            data: (categories) {
                              if (categories.isEmpty) {
                                return const SizedBox(height: 8);
                              }
                              
                              // Add "All" as the first category
                              final allCategories = [
                                CategoryModel(
                                  id: 'all',
                                  name: 'All',
                                  description: 'All products',
                                  icon: 'category',
                                  createdAt: DateTime.now(),
                                  updatedAt: DateTime.now(),
                                ),
                                ...categories,
                              ];
                              
                              return SizedBox(
                                height: 50,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  itemCount: allCategories.length,
                                  itemBuilder: (context, index) {
                                    final category = allCategories[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: _CategoryPill(
                                        category: category,
                                        isSelected: _selectedCategoryIndex == index,
                                        onTap: () {
                                          setState(() {
                                            _selectedCategoryIndex = index;
                                          });
                                          final notifier = ref.read(
                                              paginatedCatalogProvider.notifier);
                                          notifier.loadInitialProducts(
                                            categorySlug: category.id == 'all'
                                                ? null
                                                : category.id,
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                            loading: () => SizedBox(
                              height: 50,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                            error: (error, stack) => SizedBox(
                              height: 50,
                              child: Center(
                                child: Text(
                                  'Failed to load categories',
                                  style: TextStyle(color: scheme.onSurfaceVariant),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // ── Products count header ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Text(
                          '${products.length} Products',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ),

                    // ── Products grid ──────────────────────────────────────────
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.7,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = products[index];
                          return _ProductCard(product: product);
                        }, childCount: products.length),
                      ),
                    ),

                    // ── Show more (pagination) ──────────────────────────────────
                    if (notifier.hasMore)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: Center(
                            child: FilledButton.tonal(
                              onPressed: () =>
                                  notifier.loadMoreProducts(),
                              child: const Text('Show more'),
                            ),
                          ),
                        ),
                      ),

                    // ── End of list message ──────────────────────────────────────
                    if (!notifier.hasMore && products.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                              'No more products',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Bottom padding to prevent content from hiding behind bottom nav bar
                    const SliverToBoxAdapter(child: SizedBox(height: 120)),
                  ],
                ),
                );
              },
            ),

            // Search Results Dropdown
            if (_showSearchResults)
              Positioned(
                top: 80,
                left: 16,
                right: 16,
                child: Material(
                  color: scheme.surfaceContainerHighest,
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _isSearching
                        ? Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: scheme.primary,
                              ),
                            ),
                          )
                        : _searchResults.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No products found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Try searching with different keywords',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _searchResults.length > 10
                                ? 10
                                : _searchResults.length,
                            separatorBuilder: (context, index) =>
                                Divider(height: 1, color: scheme.outline.withValues(alpha: 0.25)),
                            itemBuilder: (context, index) {
                              final product = _searchResults[index];
                              return _SearchResultItem(
                                product: product,
                                searchQuery: _searchController.text,
                                onTap: () {
                                  _clearSearch();
                                  _searchFocusNode.unfocus();
                                  context.push('/products/${product.id}');
                                },
                              );
                            },
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category pill widget
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryPill extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? scheme.primary : scheme.outline.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            category.name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Product card widget
// ─────────────────────────────────────────────────────────────────────────────

class _ProductCard extends ConsumerStatefulWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  ConsumerState<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<_ProductCard> {
  bool _isInWishlist = false;

  @override
  void initState() {
    super.initState();
    _checkWishlistStatus();
  }

  Future<void> _checkWishlistStatus() async {
    final wishlistController = provider.Provider.of<WishlistController?>(context, listen: false);
    if (wishlistController != null) {
      final isInWishlist = await wishlistController.isInWishlist(widget.product.id);
      if (mounted) {
        setState(() {
          _isInWishlist = isInWishlist;
        });
      }
    }
  }

  Future<void> _toggleWishlist() async {
    final wishlistController = provider.Provider.of<WishlistController?>(context, listen: false);
    if (wishlistController == null) return;

    // Optimistically update UI
    final wasInWishlist = _isInWishlist;
    setState(() {
      _isInWishlist = !_isInWishlist;
    });

    try {
      if (wasInWishlist) {
        await wishlistController.removeProductFromWishlist(widget.product.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Removed from wishlist'),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.black87,
            ),
          );
        }
      } else {
        final wishlistItem = WishlistItemModel(
          id: '',
          productId: widget.product.id,
          productName: widget.product.name,
          productImage: widget.product.images.isNotEmpty 
              ? widget.product.images.first 
              : '',
          price: widget.product.price,
          addedAt: DateTime.now(),
        );
        await wishlistController.addToWishlist(wishlistItem);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added to wishlist'),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.black87,
            ),
          );
        }
      }
    } catch (e) {
      // Revert on error
      if (mounted) {
        setState(() {
          _isInWishlist = wasInWishlist;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update wishlist'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onSurface = scheme.onSurface;
    final imageWell = scheme.surface;
    final muted = scheme.onSurface.withValues(alpha: 0.42);

    return GestureDetector(
      onTap: () => context.push('/products/${widget.product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: imageWell,
                      image: widget.product.images.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(widget.product.images.first),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: widget.product.images.isEmpty
                        ? Center(
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              size: 48,
                              color: scheme.onSurfaceVariant,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    top: 20,
                    right: 20,
                    child: GestureDetector(
                      onTap: _toggleWishlist,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isInWishlist ? Icons.favorite : Icons.favorite_border,
                          color: _isInWishlist
                              ? Colors.red
                              : scheme.onSurfaceVariant,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  if (!widget.product.inStock)
                    Positioned.fill(
                      child: Container(
                        margin: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'OUT OF STOCK',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.product.rating > 0)
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 18,
                              color: Color(0xFFFFC107),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.product.rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: onSurface,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            '\$${widget.product.price.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (widget.product.originalPrice != null &&
                              widget.product.originalPrice! > widget.product.price)
                            Text(
                              '\$${widget.product.originalPrice!.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: muted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () =>
                            context.push('/products/${widget.product.id}'),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.north_east_outlined,
                            color: scheme.onPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Search result item widget
// ─────────────────────────────────────────────────────────────────────────────

class _SearchResultItem extends StatelessWidget {
  final ProductModel product;
  final String searchQuery;
  final VoidCallback onTap;

  const _SearchResultItem({
    required this.product,
    required this.searchQuery,
    required this.onTap,
  });

  TextSpan _highlightMatch(String text, String query, ColorScheme scheme) {
    final baseStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );

    if (query.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);

    if (index == -1) {
      return TextSpan(text: text, style: baseStyle);
    }

    return TextSpan(
      style: baseStyle,
      children: [
        TextSpan(text: text.substring(0, index)),
        TextSpan(
          text: text.substring(index, index + query.length),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scheme.primary,
            backgroundColor: scheme.primaryContainer,
          ),
        ),
        TextSpan(text: text.substring(index + query.length)),
      ],
    );
  }

  TextSpan _highlightMatchCategory(
    String text,
    String query,
    ColorScheme scheme,
  ) {
    final muted = TextStyle(
      fontSize: 11,
      color: scheme.onSurfaceVariant,
    );

    if (query.isEmpty) {
      return TextSpan(text: text, style: muted);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);

    if (index == -1) {
      return TextSpan(text: text, style: muted);
    }

    return TextSpan(
      style: muted,
      children: [
        TextSpan(text: text.substring(0, index)),
        TextSpan(
          text: text.substring(index, index + query.length),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scheme.primary,
            backgroundColor: scheme.primaryContainer,
          ),
        ),
        TextSpan(text: text.substring(index + query.length)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: scheme.surfaceContainerHighest,
                image: product.images.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(product.images.first),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: product.images.isEmpty
                  ? Icon(
                      Icons.image_outlined,
                      color: scheme.onSurfaceVariant,
                      size: 24,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text:
                        _highlightMatch(product.name, searchQuery, scheme),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: RichText(
                          text: _highlightMatchCategory(
                            product.category,
                            searchQuery,
                            scheme,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (product.rating > 0) ...[
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.amber.shade700,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                ),
                if (product.originalPrice != null &&
                    product.originalPrice! > product.price)
                  Text(
                    '\$${product.originalPrice!.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.48),
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
