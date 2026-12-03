import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

/// Detail pesanan untuk admin/kasir: item, status, dan pembayaran.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderDetail? _detail;
  bool _loading = true;
  String? _error;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await context.read<OrdersProvider>().fetchDetail(widget.orderId);
      if (!mounted) return;
      setState(() {
        _detail = d;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _setStatus(String status) async {
    final detail = _detail;
    if (detail == null || status == detail.order.status || _updating) return;

    if (status == 'cancelled' || status == 'completed') {
      final ok = await confirmDialog(
        context,
        title: 'Ubah status',
        message:
            'Ubah status pesanan ${detail.order.orderNumber} menjadi "${orderStatusLabel(status)}"?',
        confirmLabel: 'Ubah',
        destructive: status == 'cancelled',
      );
      if (!ok || !mounted) return;
    }

    setState(() => _updating = true);
    try {
      await context.read<OrdersProvider>().updateStatus(widget.orderId, status);
      if (!mounted) return;
      setState(() {
        _detail = OrderDetail(
            order: detail.order.copyWith(status: status), items: detail.items);
      });
      showMessage(context, 'Status diubah menjadi ${orderStatusLabel(status)}');
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _updating = false);
  }

  Future<void> _confirmPayment(Payment p) async {
    final ok = await confirmDialog(
      context,
      title: 'Konfirmasi pembayaran',
      message:
          'Pastikan pembayaran ${formatRupiah(p.amountPaid)} via ${paymentMethodLabel(p.method)} sudah benar-benar diterima.',
      confirmLabel: 'Sudah diterima',
    );
    if (!ok || !mounted) return;
    try {
      await context.read<PaymentsProvider>().confirm(p.id);
      if (!mounted) return;
      showMessage(context, 'Pembayaran dikonfirmasi');
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final payment = context.watch<PaymentsProvider>().forOrder(widget.orderId);

    Widget body;
    if (_loading && detail == null) {
      body = const LoadingView();
    } else if (detail == null) {
      body = ErrorView(
          message: _error ?? 'Pesanan tidak ditemukan.', onRetry: _load);
    } else {
      final o = detail.order;
      body = ListView(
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
                      child: Text(o.orderNumber,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepGreen)),
                    ),
                    OrderStatusChip(o.status),
                  ],
                ),
                const Divider(height: 28),
                InfoRow('Pemesan', o.customerName ?? '-'),
                InfoRow('ID pengguna', '#${o.userId}'),
                InfoRow('Dibuat', formatDateTime(o.createdAt)),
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
                const Text('Item pesanan',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                for (final item in detail.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        ProductImage(
                            url: item.imageUrl, width: 52, height: 52),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.productName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  '${item.quantity} × ${formatRupiah(item.price)}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Text(formatRupiah(item.subtotal),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Text(formatRupiah(o.totalPrice),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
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
                const Text('Status pesanan',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in orderStatuses)
                      ChoiceChip(
                        label: Text(orderStatusLabel(s)),
                        selected: o.status == s,
                        showCheckmark: false,
                        onSelected: _updating ? null : (_) => _setStatus(s),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        side: BorderSide(
                            color: o.status == s
                                ? AppColors.primary
                                : AppColors.border),
                        labelStyle: TextStyle(
                          color: o.status == s ? Colors.white : AppColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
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
                if (payment == null)
                  const Text('Customer belum mencatat metode pembayaran.',
                      style: TextStyle(color: AppColors.textSecondary))
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                            '${paymentMethodLabel(payment.method)} • ${formatRupiah(payment.amountPaid)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      PaymentStatusChip(payment.status),
                    ],
                  ),
                  if (payment.isPaid && payment.paidAt != null) ...[
                    const SizedBox(height: 6),
                    Text('Dibayar ${formatDateTime(payment.paidAt)}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                  if (!payment.isPaid) ...[
                    const SizedBox(height: 12),
                    AppButton(
                      label: 'Konfirmasi pembayaran diterima',
                      icon: Icons.verified_outlined,
                      onPressed: () => _confirmPayment(payment),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail pesanan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: body,
    );
  }
}
