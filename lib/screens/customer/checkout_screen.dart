import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/auth_provider.dart';
import 'package:seracafee_app/providers/cart_provider.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/providers/orders_provider.dart';
import 'package:seracafee_app/providers/payments_provider.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

/// Pilihan metode pembayaran yang dipakai di checkout dan detail pesanan.
class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker(
      {super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(String method, IconData icon, String title, String subtitle) {
      final selected = value == method;
      return InkWell(
        borderRadius: BorderRadius.circular(kRadius),
        onTap: () => onChanged(method),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.softGreen : AppColors.white,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        option('cash', Icons.payments_outlined, 'Tunai',
            'Bayar langsung ke kasir'),
        const SizedBox(height: 10),
        option('qris', Icons.qr_code_2_rounded, 'QRIS',
            'Dicatat sebagai QRIS, dikonfirmasi manual oleh kasir'),
      ],
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  String _method = 'cash';
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
        text: context.read<AuthProvider>().user?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();
    final payments = context.read<PaymentsProvider>();
    final catalog = context.read<CatalogProvider>();
    final navigator = Navigator.of(context);

    setState(() {
      _loading = true;
      _error = null;
    });

    final CreatedOrder created;
    try {
      created = await orders.create(
        _name.text.trim(),
        [
          for (final i in cart.items)
            (productId: i.productId, quantity: i.quantity),
        ],
      );
    } on ApiException catch (e) {
      // Menu mungkin baru saja habis; segarkan katalog agar keranjang akurat.
      catalog.load();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
      return;
    }

    // Pesanan sudah dibuat di server; keranjang tidak boleh dipakai ulang.
    cart.clear();

    String? payError;
    try {
      await payments.create(created.id, _method);
    } on ApiException catch (e) {
      payError = e.message;
    }

    if (!mounted) return;
    navigator.pushReplacement(MaterialPageRoute(
      builder: (_) => OrderConfirmationScreen(
        order: created,
        method: _method,
        paymentError: payError,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(kPad),
          children: [
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorSoft,
                  borderRadius: BorderRadius.circular(kRadius),
                ),
                child: Text(_error!,
                    style: const TextStyle(color: AppColors.error)),
              ),
            const Text('Nama pemesan',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _name,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration('Nama untuk pesanan'),
              validator: (v) => validateRequired(v, 'Nama pemesan'),
            ),
            const SizedBox(height: 12),
            const Text('Ringkasan pesanan',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: cardDecoration(),
              child: Column(
                children: [
                  for (final item in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${item.quantity}×',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondary)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(item.name)),
                          const SizedBox(width: 8),
                          Text(formatRupiah(item.price * item.quantity)),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Perkiraan total',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      Text(formatRupiah(cart.total),
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Metode pembayaran',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            PaymentMethodPicker(
              value: _method,
              onChanged: (v) => setState(() => _method = v),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pembayaran tidak diproses otomatis. Kasir akan mengonfirmasi setelah pembayaran diterima.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Buat pesanan',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    required this.method,
    this.paymentError,
  });

  final CreatedOrder order;
  final String method;
  final String? paymentError;

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  String? _paymentError;
  bool _paymentDone = false;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _paymentError = widget.paymentError;
    _paymentDone = widget.paymentError == null;
  }

  Future<void> _retry() async {
    setState(() => _retrying = true);
    try {
      await context
          .read<PaymentsProvider>()
          .create(widget.order.id, widget.method);
      if (!mounted) return;
      setState(() {
        _paymentDone = true;
        _paymentError = null;
        _retrying = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _retrying = false;
        _paymentError = e.message;
        // 409: pembayaran sudah tercatat sebelumnya.
        if (e.isConflict) _paymentDone = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                          color: AppColors.softGreen, shape: BoxShape.circle),
                      child: const Icon(Icons.check_rounded,
                          size: 42, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Pesanan berhasil dibuat',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: cardDecoration(),
                    child: Column(
                      children: [
                        const Text('Nomor pesanan',
                            style: TextStyle(color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        SelectableText(o.orderNumber,
                            style: const TextStyle(
                                fontSize: 26,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w800,
                                color: AppColors.deepGreen)),
                        const Divider(height: 28),
                        InfoRow('Total', formatRupiah(o.totalPrice)),
                        InfoRow('Status', orderStatusLabel(o.status)),
                        if (_paymentDone)
                          InfoRow('Pembayaran', paymentMethodLabel(widget.method)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_paymentDone)
                    Text(
                      widget.method == 'qris'
                          ? 'Metode QRIS sudah dicatat. Tunjukkan nomor pesanan ke kasir; pembayaran dikonfirmasi secara manual.'
                          : 'Tunjukkan nomor pesanan ke kasir dan bayar tunai. Kasir akan mengonfirmasi pembayaranmu.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.textSecondary, height: 1.5),
                    )
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.creamSoft,
                        borderRadius: BorderRadius.circular(kRadius),
                      ),
                      child: Text(
                        'Pesanan tersimpan, tetapi metode pembayaran belum tercatat'
                        '${_paymentError == null ? '' : ': $_paymentError'}',
                        style: const TextStyle(color: AppColors.warning),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: 'Catat pembayaran ${paymentMethodLabel(widget.method)}',
                      loading: _retrying,
                      onPressed: _retry,
                    ),
                  ],
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text('Selesai'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
