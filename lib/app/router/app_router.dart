import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_app/core/constants/app_constants.dart';
import 'package:pos_app/features/auth/presentation/pages/login_page.dart';
import 'package:pos_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:pos_app/features/auth/presentation/providers/auth_state.dart';
import 'package:pos_app/features/home/presentation/pages/home_page.dart';
import 'package:pos_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:pos_app/features/products/presentation/pages/add_product_page.dart';
import 'package:pos_app/features/products/presentation/pages/edit_product_page.dart';
import 'package:pos_app/features/products/presentation/pages/products_page.dart';
import 'package:pos_app/features/profile/presentation/pages/profile_page.dart';
import 'package:pos_app/features/reports/presentation/pages/reports_page.dart';
import 'package:pos_app/features/reports/presentation/pages/transaction_detail_page.dart';
import 'package:pos_app/features/transactions/presentation/pages/cart_page.dart';
import 'package:pos_app/features/transactions/presentation/pages/checkout_page.dart';
import 'package:pos_app/features/transactions/presentation/pages/product_selection_page.dart';
import 'package:pos_app/features/transactions/presentation/pages/receipt_page.dart';
import 'package:pos_app/features/transactions/presentation/pages/transactions_page.dart';

/// App router provider with auth-based redirects
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: RoutePaths.login,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(ref),
    redirect: (context, state) {
      final currentPath = state.matchedLocation;
      final isLoginPage = currentPath == RoutePaths.login;
      final isOnboardingPage = currentPath == RoutePaths.onboarding;

      // Still loading - no redirect
      if (authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading) {
        return null;
      }

      // Not authenticated - redirect to login
      if (authState.status == AuthStatus.unauthenticated) {
        if (!isLoginPage) {
          return RoutePaths.login;
        }
        return null;
      }

      // Authenticated but no profile - redirect to onboarding
      if (authState.status == AuthStatus.authenticatedNoProfile) {
        if (!isOnboardingPage) {
          return RoutePaths.onboarding;
        }
        return null;
      }

      // Authenticated and completed - redirect away from login/onboarding
      if (authState.status == AuthStatus.authenticatedCompleted) {
        if (isLoginPage || isOnboardingPage) {
          return RoutePaths.home;
        }
        return null;
      }

      return null;
    },
    routes: [
      // Login
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const LoginPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),

      // Onboarding
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),

      // Add Product (outside shell - no bottom nav)
      GoRoute(
        path: '/products/add',
        name: RouteNames.addProduct,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AddProductPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      ),

      // Edit Product (outside shell - no bottom nav)
      GoRoute(
        path: '/products/edit/:id',
        name: RouteNames.editProduct,
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: EditProductPage(productId: productId),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          );
        },
      ),

      // POS - Product Selection (outside shell)
      GoRoute(
        path: RoutePaths.pos,
        name: RouteNames.pos,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ProductSelectionPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      ),

      // Cart (outside shell)
      GoRoute(
        path: RoutePaths.cart,
        name: RouteNames.cart,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const CartPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      ),

      // Checkout (outside shell)
      GoRoute(
        path: RoutePaths.checkout,
        name: RouteNames.checkout,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const CheckoutPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      ),

      // Receipt (outside shell)
      GoRoute(
        path: '/receipt/:id',
        name: RouteNames.receipt,
        pageBuilder: (context, state) {
          final transactionId = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: ReceiptPage(transactionId: transactionId),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),

      // Transaction Detail (outside shell)
      GoRoute(
        path: '/transactions/:id',
        name: RouteNames.transactionDetail,
        pageBuilder: (context, state) {
          final transactionId = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: TransactionDetailPage(transactionId: transactionId),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          );
        },
      ),

      // Main app with bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: RoutePaths.home,
            name: RouteNames.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),
          GoRoute(
            path: RoutePaths.products,
            name: RouteNames.products,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProductsPage(),
            ),
          ),
          GoRoute(
            path: RoutePaths.transactions,
            name: RouteNames.transactions,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TransactionsPage(),
            ),
          ),
          GoRoute(
            path: RoutePaths.reports,
            name: RouteNames.reports,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ReportsPage(),
            ),
          ),
          GoRoute(
            path: RoutePaths.profile,
            name: RouteNames.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
        ],
      ),
    ],
    errorPageBuilder: (context, state) => MaterialPage(
      key: state.pageKey,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Halaman tidak ditemukan',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                state.matchedLocation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(RoutePaths.home),
                child: const Text('Kembali ke Home'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});

/// Main shell widget with bottom navigation
class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const MainBottomNavBar(),
    );
  }
}

/// Bottom navigation bar with custom styling
class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({super.key});

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RoutePaths.home)) return 0;
    if (location.startsWith(RoutePaths.products)) return 1;
    if (location.startsWith(RoutePaths.transactions)) return 2;
    if (location.startsWith(RoutePaths.reports)) return 3;
    if (location.startsWith(RoutePaths.profile)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RoutePaths.home);
        break;
      case 1:
        context.go(RoutePaths.products);
        break;
      case 2:
        context.go(RoutePaths.transactions);
        break;
      case 3:
        context.go(RoutePaths.reports);
        break;
      case 4:
        context.go(RoutePaths.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentIndex = _getCurrentIndex(context);

    final items = [
      _NavItem(Icons.home_outlined, Icons.home, 'Home'),
      _NavItem(Icons.inventory_2_outlined, Icons.inventory_2, 'Produk'),
      _NavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'Transaksi'),
      _NavItem(Icons.bar_chart_outlined, Icons.bar_chart, 'Laporan'),
      _NavItem(Icons.person_outline, Icons.person, 'Profil'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = currentIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _onTap(context, index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    transform: Matrix4.translationValues(
                      0,
                      isActive ? -4 : 0,
                      0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon with animated background
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          padding: EdgeInsets.all(isActive ? 10 : 8),
                          decoration: BoxDecoration(
                            color: isActive
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            size: isActive ? 24 : 22,
                            color: isActive
                                ? Colors.white
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Label
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                            color: isActive
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          child: Text(item.label),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Navigation item data
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem(this.icon, this.activeIcon, this.label);
}

/// GoRouter refresh stream for auth state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(this._ref) {
    _ref.listen(authControllerProvider, (previous, next) {
      notifyListeners();
    });
  }

  final Ref _ref;
}
