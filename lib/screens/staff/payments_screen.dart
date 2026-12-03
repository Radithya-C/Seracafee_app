import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String? _filter; // null = semua, 'unpaid', 'paid'
  int? _busyId;

  Future<void> _confirm(Payment p) async {
    final ok = await confirmDialog(
      context,
      title: 'Konfirmasi pembayaran',
      message:
          'Pastikan pembayaran ${formatRupiah(p.amountPaid)} via ${paymentMethodLabel(p.method)} untuk ${p.orderNumber ?? 'pesanan ini'} sudah benar-benar diterima.',
      confirmLabel: 'Sudah diterima',
    );
    if (!ok || !mounted) return;
    setState(() => _busyId = p.id);
    try {
      await context.read<PaymentsProvider>().confirm(p.id);
      if (!mounted) return;
      showMessage(context, 'Pembayaran dikonfirmasi');
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _busyId = null);
  }

  @override
  Widget build(BuildContext context) {
    final pay = context.watch<PaymentsProvider>();
    final all = pay.payments;
    final list = _filter == null
        ? all
        : all.where((p) => p.status == _filter).toList();

    Widget body;
    if (pay.loading && all.isEmpty) {
      body = const LoadingView();
    } else if (pay.error != null && all.isEmpty) {
      body = AppScrollableState(
        child: ErrorView(
            message: pay.error!,
            onRetry: () => context.read<PaymentsProvider>().loadAll()),
      );
    } else if (list.isEmpty) {
      body = AppScrollableState(
        child: EmptyView(
          icon: Icons.payments_outlined,
          title: _filter == null
              ? 'Belum ada pembayaran'
              : 'Tidak ada pembayaran "${paymentStatusLabel(_filter!)}"',
          message: _filter == null
              ? 'Pembayaran muncul setelah customer memilih metode bayar.'
              : null,
        ),
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(kPad, 4, kPad, kPad),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final p = list[i];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(p.orderNumber ?? 'Pesanan #${p.orderId}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    PaymentStatusChip(p.status),
                  ],
                ),
                if (p.customerName != null)
                  Text(p.customerName!,
                      style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                        p.method == 'qris'
                            ? Icons.qr_code_2_rounded
                            : Icons.payments_outlined,
                        size: 18,
                        color: AppColors.secondary),
                    const SizedBox(width: 6),
                    Text(paymentMethodLabel(p.method)),
                    const Spacer(),
                    Text(formatRupiah(p.amountPaid),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                  ],
                ),
                if (p.isPaid && p.paidAt != null) ...[
                  const SizedBox(height: 6),
                  Text('Dibayar ${formatDateTime(p.paidAt)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
                if (!p.isPaid) ...[
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Konfirmasi diterima',
                    icon: Icons.verified_outlined,
                    loading: _busyId == p.id,
                    onPressed: () => _confirm(p),
                  ),
                ],
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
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
                _chip('Belum dibayar', 'unpaid'),
                _chip('Lunas', 'paid'),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<PaymentsProvider>().loadAll(),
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
