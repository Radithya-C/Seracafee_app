import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/screens/staff/order_detail_screen.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class StaffOrdersScreen extends StatefulWidget {
  const StaffOrdersScreen({super.key});

  @override
  State<StaffOrdersScreen> createState() => _StaffOrdersScreenState();
}

class _StaffOrdersScreenState extends State<StaffOrdersScreen> {
  String? _filter; // null = semua

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();
    final all = orders.allOrders;
    final list =
        _filter == null ? all : all.where((o) => o.status == _filter).toList();

    Widget body;
    if (orders.loadingAll && all.isEmpty) {
      body = const LoadingView();
    } else if (orders.errorAll != null && all.isEmpty) {
      body = AppScrollableState(
        child: ErrorView(
            message: orders.errorAll!,
            onRetry: () => context.read<OrdersProvider>().loadAll()),
      );
    } else if (list.isEmpty) {
      body = AppScrollableState(
        child: EmptyView(
          icon: Icons.receipt_long_outlined,
          title: _filter == null
              ? 'Belum ada pesanan'
              : 'Tidak ada pesanan "${orderStatusLabel(_filter!)}"',
        ),
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(kPad, 4, kPad, kPad),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => OrderTile(
          order: list[i],
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: list[i].id))),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan')),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: kPad, vertical: 8),
              children: [
                _chip('Semua', null),
                for (final s in orderStatuses) _chip(orderStatusLabel(s), s),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<OrdersProvider>().loadAll(),
              child: body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String? value) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filter = value),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.white,
        side:
            BorderSide(color: selected ? AppColors.primary : AppColors.border),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
