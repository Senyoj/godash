import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/capture/domain/process_response.dart';
import '../../features/capture/presentation/capture_screen.dart';
import '../../features/capture/presentation/edit_record_screen.dart';
import '../../features/dashboard/domain/product_model.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/dashboard/presentation/product_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) {
      // Wait for the initial auth check to complete.
      if (authState.isLoading) return null;

      final isAuthenticated = authState.valueOrNull != null;
      final isOnLoginPage = state.matchedLocation == '/login';

      if (!isAuthenticated && !isOnLoginPage) return '/login';
      if (isAuthenticated && isOnLoginPage) return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/product-detail',
        builder: (context, state) {
          final product = state.extra;
          if (product is! Product) {
            return const Scaffold(
              body: Center(child: Text('Product not found.')),
            );
          }
          return ProductDetailScreen(product: product);
        },
      ),
      GoRoute(
        path: '/capture',
        builder: (context, state) => const CaptureScreen(),
      ),
      GoRoute(
        path: '/edit-record',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Product) {
            return EditRecordScreen(product: extra);
          } else if (extra is ProcessResponse) {
            return EditRecordScreen(response: extra);
          } else {
            return const Scaffold(
              body: Center(child: Text('Invalid edit record arguments.')),
            );
          }
        },
      ),
    ],
  );
});
