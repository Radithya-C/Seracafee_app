import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/providers/auth_provider.dart';
import 'package:seracafee_app/providers/misc_providers.dart';
import 'package:seracafee_app/screens/staff/order_detail_screen.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<DashboardProvider>();
    final data = dash.data;
    final user = context.watch<AuthProvider>().user;
    final storeName = context.watch<SettingsProvider>().storeName;

    Widget body;
    if (dash.loading && data == null) {
      body = const LoadingView();
    } else if (data == null) {
      body = AppScrollableState(
        child: ErrorView(
          message: dash.error ?? 'Data dashboard tidak tersedia.',
          onRetry: () => context.read<DashboardProvider>().load(),
        ),
      );
    } else {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(kPad),
        children: [
          const Center(child: AppLogo(width: 150)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.deepGreen,
              borderRadius: BorderRadius.circular(kRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total pendapatan',
                    style: TextStyle(color: AppColors.cream)),
                const SizedBox(height: 6),
                Text(formatRupiah(data.totalRevenue),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Dari pembayaran yang sudah dikonfirmasi lunas',
                    style: TextStyle(color: AppColors.cream, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _Stat('Pesanan', data.totalOrders)),
              const SizedBox(width: 10),
              Expanded(child: _Stat('Produk', data.totalProducts)),
              const SizedBox(width: 10),
              Expanded(child: _Stat('Kategori', data.totalCategories)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Pesanan terbaru',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (data.recentOrders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Belum ada pesanan',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            )
          else
            for (final o in data.recentOrders)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OrderTile(
                  order: o,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(orderId: o.id))),
                ),
              ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(storeName,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${user?.roleLabel ?? ''} • ${user?.name ?? ''}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<DashboardProvider>().load(),
        child: body,
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
