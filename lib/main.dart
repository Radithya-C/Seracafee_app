import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seracafee_app/app.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/storage/token_store.dart';
import 'package:seracafee_app/providers/auth_provider.dart';
import 'package:seracafee_app/providers/cart_provider.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/providers/misc_providers.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final tokens = TokenStore();
  final client = ApiClient(tokens);
  final api = ApiService(client);

  final auth = AuthProvider(api, client, tokens);
  final catalog = CatalogProvider(api);
  final cart = CartProvider();
  final orders = OrdersProvider(api);
  final payments = PaymentsProvider(api);
  final dashboard = DashboardProvider(api);
  final settings = SettingsProvider(api);

  // Sinkronisasi antar provider.
  catalog.onProductsLoaded = cart.syncWith;
  auth.onLogin = (user) async {
    await cart.loadFor(user.id);
    await payments.setUser(user.id);
  };
  auth.onLogout = () {
    cart.reset();
    orders.reset();
    payments.reset();
    dashboard.reset();
    // Tutup semua halaman yang di-push agar tidak tertinggal setelah logout.
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  };

  auth.init();

  runApp(SeraCafeeApp(
    auth: auth,
    catalog: catalog,
    cart: cart,
    orders: orders,
    payments: payments,
    dashboard: dashboard,
    settings: settings,
  ));
}
