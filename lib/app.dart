import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/providers/auth_provider.dart';
import 'package:seracafee_app/providers/cart_provider.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/providers/misc_providers.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/routes/root_gate.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class SeraCafeeApp extends StatelessWidget {
  const SeraCafeeApp({
    super.key,
    required this.auth,
    required this.catalog,
    required this.cart,
    required this.orders,
    required this.payments,
    required this.dashboard,
    required this.settings,
  });

  final AuthProvider auth;
  final CatalogProvider catalog;
  final CartProvider cart;
  final OrdersProvider orders;
  final PaymentsProvider payments;
  final DashboardProvider dashboard;
  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<CatalogProvider>.value(value: catalog),
        ChangeNotifierProvider<CartProvider>.value(value: cart),
        ChangeNotifierProvider<OrdersProvider>.value(value: orders),
        ChangeNotifierProvider<PaymentsProvider>.value(value: payments),
        ChangeNotifierProvider<DashboardProvider>.value(value: dashboard),
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'SeraCafee',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const RootGate(),
      ),
    );
  }
}
