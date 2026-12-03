import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/providers/misc_providers.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/screens/account_screen.dart';
import 'package:seracafee_app/screens/admin/manage_screen.dart';
import 'package:seracafee_app/screens/staff/dashboard_screen.dart';
import 'package:seracafee_app/screens/staff/staff_orders_screen.dart';
import 'package:seracafee_app/screens/staff/payments_screen.dart';

class _Tab {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
  const _Tab(this.label, this.icon, this.selectedIcon, this.screen);
}

/// Shell untuk admin dan kasir. Tab "Kelola" hanya muncul untuk admin.
class StaffShell extends StatefulWidget {
  const StaffShell({super.key, required this.user});
  final AppUser user;

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SettingsProvider>().load();
      context.read<DashboardProvider>().load();
      context.read<OrdersProvider>().loadAll();
      context.read<PaymentsProvider>().loadAll();
      if (widget.user.isAdmin) context.read<CatalogProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <_Tab>[
      const _Tab('Dashboard', Icons.dashboard_outlined, Icons.dashboard_rounded,
          DashboardScreen()),
      const _Tab('Pesanan', Icons.receipt_long_outlined,
          Icons.receipt_long_rounded, StaffOrdersScreen()),
      const _Tab('Pembayaran', Icons.payments_outlined, Icons.payments_rounded,
          PaymentsScreen()),
      if (widget.user.isAdmin)
        const _Tab('Kelola', Icons.tune_outlined, Icons.tune_rounded,
            ManageScreen()),
      const _Tab('Akun', Icons.person_outline_rounded, Icons.person_rounded,
          AccountScreen()),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [for (final t in tabs) t.screen],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selectedIcon),
              label: t.label,
            ),
        ],
      ),
    );
  }
}
