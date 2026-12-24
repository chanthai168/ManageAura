import 'package:go_router/go_router.dart';
import 'package:manage_aura/features/home/home_screen.dart';
import 'package:manage_aura/features/inventory/view/inventory_screen.dart';
import 'package:manage_aura/features/sale/sale_screen.dart';
import 'package:manage_aura/features/supplier/supplier_screen.dart';
import 'package:manage_aura/features/transaction/view/transaction_screen.dart';
import 'package:manage_aura/router/buttom_navigation_bar.dart';

final router = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [

        /// Tap 0
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => HomeScreen(),
            ),
          ],
        ),
        
        /// Tap 1
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/sale',
              builder: (context, state) => SaleScreen(),
            ),
          ],
        ),

        /// Tap 2
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/inventory',
              builder: (context, state) => InventoryScreen(),
            ),
          ],
        ),

        /// Tap 3
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/supplier',
              builder: (context, state) => SupplierScreen(),
            ),
          ],
        ),

        /// Tap 4
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/transaction',
              builder: (context, state) => TransactionScreen()
            ),
          ],
        ),
      ],
    ),
  ],
);