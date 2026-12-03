import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/screens/customer/checkout_screen.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();
    final list = orders.myOrders;

    Widget body;
    if (orders.loadingMy && list.isEmpty) {
      body = const LoadingView();
    } else if (orders.errorMy != null && list.isEmpty) {
      body = AppScrollableState(
        child: ErrorView(
            message: orders.errorMy!,
            onRetry: () => context.read<OrdersProvider>().loadMy()),
      );
    } else if (list.isEmpty) {
      body = const AppScrollableState(
        child: EmptyView(
          icon: Icons.receipt_long_outlined,
          title: 'Belum ada pesanan',
          message: 'Pesanan yang kamu buat akan muncul di sini.',
        ),
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(kPad),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => OrderTile(
          order: list[i],
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CustomerOrderDetailScreen(order: list[i]),
          )),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan saya')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<OrdersProvider>().loadMy(),
        child: body,
      ),
    );
  }
}

/// Backend hanya mengizinkan admin/kasir melihat item pesanan, jadi detail
/// untuk customer berisi data header pesanan dan metode pembayaran yang dicatat.
class CustomerOrderDetailScreen extends StatefulWidget {
  const CustomerOrderDetailScreen({super.key, required this.order});
  final Order order;

  @override
  State<CustomerOrderDetailScreen> createState() =>
      _CustomerOrderDetailScreenState();
}

class _CustomerOrderDetailScreenState extends State<CustomerOrderDetailScreen> {
  String _method = 'cash';
  bool _saving = false;

  Future<void> _createPayment() async {
    setState(() => _saving = true);
    try {
      await context
          .read<PaymentsProvider>()
          .create(widget.order.id, _method);
      if (!mounted) return;
      showMessage(context, 'Metode pembayaran dicatat');
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    // Status terbaru diambil dari daftar yang dimuat provider.
    final orders = context.watch<OrdersProvider>().myOrders;
    var order = widget.order;
    for (final o in orders) {
      if (o.id == order.id) order = o;
    }
    final localMethod = context.watch<PaymentsProvider>().localMethod(order.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail pesanan')),
      body: ListView(
        padding: const EdgeInsets.all(kPad),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(order.orderNumber,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepGreen)),
                    ),
                    OrderStatusChip(order.status),
                  ],
                ),
                const Divider(height: 28),
                InfoRow('Dibuat', formatDateTime(order.createdAt)),
                if (order.customerName != null)
                  InfoRow('Atas nama', order.customerName!),
                InfoRow('Total', formatRupiah(order.totalPrice)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 10),
                if (localMethod != null) ...[
                  InfoRow('Metode', paymentMethodLabel(localMethod)),
                  const SizedBox(height: 6),
                  const Text(
                    'Pembayaran dikonfirmasi manual oleh kasir. Tunjukkan nomor pesanan saat membayar.',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                  ),
                ] else if (order.status == 'cancelled') ...[
                  const Text('Pesanan ini dibatalkan.',
                      style: TextStyle(color: AppColors.textSecondary)),
                ] else ...[
                  const Text('Pilih metode pembayaran untuk pesanan ini.',
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  PaymentMethodPicker(
                    value: _method,
                    onChanged: (v) => setState(() => _method = v),
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Catat pembayaran',
                    loading: _saving,
                    onPressed: _createPayment,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
