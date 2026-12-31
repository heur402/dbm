import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/home/home_screen.dart';
import '../screens/customers/customers_screen.dart';
import '../screens/customers/add_customer_screen.dart';
import '../screens/customers/customer_account_screen.dart';
import '../screens/tariffs/tariffs_screen.dart';
import '../screens/tariffs/add_product_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/more/more_screen.dart';
import '../screens/customers/add_debt_screen.dart';
import '../screens/customers/record_payment_screen.dart';
import '../screens/more/support_screen.dart';
import '../screens/more/archived_records_screen.dart';
import '../screens/bottles/bottle_tracker_screen.dart';
import '../screens/bottles/bottle_customer_screen.dart';
import '../screens/bottles/bottle_movement_screen.dart';
import '../screens/bottles/bottle_reports_screen.dart';
import '../models/bottle_transaction.dart';
import '../utils/localizations.dart';

class AppRoutes {
  static const home = '/';
  static const customers = '/customers';
  static const addCustomer = '/customers/add';
  static const editCustomer = '/customers/edit/:id';
  static const customerAccount = '/customers/:id';
  static const addDebt = '/debt/add';
  static const recordPayment = '/payment/record';
  static const tariffs = '/tariffs';
  static const addProduct = '/tariffs/product/add';
  static const editProduct = '/tariffs/product/edit';
  static const reports = '/reports';
  static const more = '/more';
  static const archivedRecords = '/more/archived';
  static const support = '/more/support';
  static const supportTopic = '/more/support/topic';
  static const bottles = '/bottles';
  static const bottleCustomer = '/bottles/customer/:id';
  static const bottleMovement = '/bottles/movement';
  static const bottleReports = '/bottles/reports';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (c, s) => const HomeScreen()),
        GoRoute(
          path: AppRoutes.customers,
          builder: (c, s) => const CustomersScreen(),
        ),
        GoRoute(
          path: AppRoutes.tariffs,
          builder: (c, s) => const TariffsScreen(),
        ),
        GoRoute(
          path: AppRoutes.reports,
          builder: (c, s) => const ReportsScreen(),
        ),
        GoRoute(path: AppRoutes.more, builder: (c, s) => const MoreScreen()),
        GoRoute(
          path: AppRoutes.bottles,
          builder: (c, s) => const BottleTrackerScreen(),
        ),
        GoRoute(
          path: AppRoutes.bottleReports,
          builder: (c, s) => BottleReportsScreen(
            customerId: s.uri.queryParameters['customerId'],
          ),
        ),
        GoRoute(
          path: AppRoutes.archivedRecords,
          builder: (c, s) => const ArchivedRecordsScreen(),
        ),
        GoRoute(
          path: AppRoutes.support,
          builder: (c, s) => const SupportScreen(),
        ),
        GoRoute(
          path: AppRoutes.supportTopic,
          builder: (c, s) => SupportTopicScreen(
            title: Uri.decodeComponent(
              s.uri.queryParameters['title'] ?? 'Help',
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.bottleCustomer,
      builder: (c, s) =>
          BottleCustomerScreen(customerId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.bottleMovement,
      builder: (c, s) => BottleMovementScreen(
        customerId: s.uri.queryParameters['customerId'],
        type: s.uri.queryParameters['type'] == 'returned'
            ? BottleMovementType.returned
            : BottleMovementType.given,
      ),
    ),
    GoRoute(
      path: AppRoutes.addCustomer,
      builder: (c, s) => const AddCustomerScreen(),
    ),
    GoRoute(
      path: AppRoutes.editCustomer,
      builder: (c, s) => AddCustomerScreen(customerId: s.pathParameters['id']),
    ),
    GoRoute(
      path: AppRoutes.customerAccount,
      builder: (c, s) =>
          CustomerAccountScreen(customerId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.addDebt,
      builder: (c, s) =>
          AddDebtScreen(customerId: s.uri.queryParameters['customerId']),
    ),
    GoRoute(
      path: AppRoutes.recordPayment,
      builder: (c, s) =>
          RecordPaymentScreen(customerId: s.uri.queryParameters['customerId']!),
    ),
    GoRoute(
      path: AppRoutes.addProduct,
      builder: (c, s) =>
          AddProductScreen(versionId: s.uri.queryParameters['versionId']!),
    ),
    GoRoute(
      path: AppRoutes.editProduct,
      builder: (c, s) => AddProductScreen(
        versionId: s.uri.queryParameters['versionId']!,
        productId: s.uri.queryParameters['productId'],
      ),
    ),
  ],
);

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _routes = [
    AppRoutes.home,
    AppRoutes.customers,
    AppRoutes.tariffs,
    AppRoutes.reports,
    AppRoutes.bottles,
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _routes.indexWhere(
      (route) =>
          location == route ||
          (route != AppRoutes.home && location.startsWith('$route/')),
    );
    if (currentIndex >= 0 && currentIndex != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _currentIndex != currentIndex) {
          setState(() => _currentIndex = currentIndex);
        }
      });
    }
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: BottomNavigationBar(
              currentIndex: currentIndex >= 0 ? currentIndex : _currentIndex,
              onTap: (i) {
                setState(() => _currentIndex = i);
                context.go(_routes[i]);
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: const Color(0xFF123B63),
              unselectedItemColor: const Color(0xFF718096),
              elevation: 0,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: context.tr('Home'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people_outline),
                  activeIcon: Icon(Icons.people),
                  label: context.tr('Customers'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.local_offer_outlined),
                  activeIcon: Icon(Icons.local_offer),
                  label: context.tr('Tariffs'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart_outlined),
                  activeIcon: Icon(Icons.bar_chart),
                  label: context.tr('Reports'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.liquor_outlined),
                  activeIcon: Icon(Icons.liquor),
                  label: context.tr('Bottle Tracker'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
