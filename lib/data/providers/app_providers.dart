import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/cart_repository.dart';
import '../repositories/wishlist_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/address_repository.dart';
import '../repositories/review_repository.dart';
import '../repositories/coupon_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/banner_repository.dart';
import '../repositories/fakestore_product_repository.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/review_controller.dart';
import '../../controllers/coupon_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/banner_controller.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositories
        Provider<AuthRepository>(
          create: (_) => AuthRepository(),
        ),
        Provider<UserRepository>(
          create: (_) => UserRepository(),
        ),
        Provider<ProductRepository>(
          create: (_) => ProductRepository(),
        ),
        Provider<CategoryRepository>(
          create: (_) => CategoryRepository(),
        ),
        Provider<CartRepository>(
          create: (_) => CartRepository(),
        ),
        Provider<WishlistRepository>(
          create: (_) => WishlistRepository(),
        ),
        Provider<OrderRepository>(
          create: (_) => OrderRepository(),
        ),
        Provider<AddressRepository>(
          create: (_) => AddressRepository(),
        ),
        Provider<ReviewRepository>(
          create: (_) => ReviewRepository(),
        ),
        Provider<CouponRepository>(
          create: (_) => CouponRepository(),
        ),
        Provider<NotificationRepository>(
          create: (_) => NotificationRepository(),
        ),
        Provider<BannerRepository>(
          create: (_) => BannerRepository(),
        ),
        Provider<FakeStoreProductRepository>(
          create: (_) => FakeStoreProductRepository(),
        ),

        // Auth Controller (always available)
        ChangeNotifierProvider<AuthController>(
          create: (context) => AuthController(
            authRepository: context.read<AuthRepository>(),
            userRepository: context.read<UserRepository>(),
          ),
        ),

        // Product & Category Controllers (always available)
        ChangeNotifierProvider<ProductController>(
          create: (context) => ProductController(
            productRepository: context.read<ProductRepository>(),
            catalogRepository: context.read<FakeStoreProductRepository>(),
          ),
        ),
        ChangeNotifierProvider<CategoryController>(
          create: (context) => CategoryController(
            categoryRepository: context.read<CategoryRepository>(),
          ),
        ),
        ChangeNotifierProvider<ReviewController>(
          create: (context) => ReviewController(
            reviewRepository: context.read<ReviewRepository>(),
          ),
        ),
        ChangeNotifierProvider<CouponController>(
          create: (context) => CouponController(
            couponRepository: context.read<CouponRepository>(),
          ),
        ),
        ChangeNotifierProvider<BannerController>(
          create: (context) => BannerController(
            bannerRepository: context.read<BannerRepository>(),
          ),
        ),

        // User-specific controllers (require authentication)
        StreamProvider<User?>(
          create: (context) => context.read<AuthRepository>().authStateChanges,
          initialData: null,
        ),
        ChangeNotifierProxyProvider<User?, CartController?>(
          create: (_) => null,
          update: (context, user, previous) {
            if (user == null) {
              // Don't manually dispose - let the provider handle it
              return null;
            }
            if (previous != null && previous.userId == user.uid) {
              return previous;
            }
            // Don't manually dispose - let the provider handle it
            return CartController(
              cartRepository: context.read<CartRepository>(),
              userId: user.uid,
            );
          },
        ),
        ChangeNotifierProxyProvider<User?, WishlistController?>(
          create: (_) => null,
          update: (context, user, previous) {
            if (user == null) {
              // Don't manually dispose - let the provider handle it
              return null;
            }
            if (previous != null && previous.userId == user.uid) {
              return previous;
            }
            // Don't manually dispose - let the provider handle it
            return WishlistController(
              wishlistRepository: context.read<WishlistRepository>(),
              userId: user.uid,
            );
          },
        ),
        ChangeNotifierProxyProvider<User?, OrderController?>(
          create: (_) => null,
          update: (context, user, previous) {
            if (user == null) {
              // Don't manually dispose - let the provider handle it
              return null;
            }
            if (previous != null && previous.userId == user.uid) {
              return previous;
            }
            // Don't manually dispose - let the provider handle it
            return OrderController(
              orderRepository: context.read<OrderRepository>(),
              userId: user.uid,
            );
          },
        ),
        ChangeNotifierProxyProvider<User?, AddressController?>(
          create: (_) => null,
          update: (context, user, previous) {
            if (user == null) {
              // Don't manually dispose - let the provider handle it
              return null;
            }
            if (previous != null && previous.userId == user.uid) {
              return previous;
            }
            // Don't manually dispose - let the provider handle it
            return AddressController(
              addressRepository: context.read<AddressRepository>(),
              userId: user.uid,
            );
          },
        ),
        ChangeNotifierProxyProvider<User?, NotificationController?>(
          create: (_) => null,
          update: (context, user, previous) {
            if (user == null) {
              // Don't manually dispose - let the provider handle it
              return null;
            }
            if (previous != null && previous.userId == user.uid) {
              return previous;
            }
            // Don't manually dispose - let the provider handle it
            return NotificationController(
              notificationRepository: context.read<NotificationRepository>(),
              userId: user.uid,
            );
          },
        ),
      ],
      child: child,
    );
  }
}
