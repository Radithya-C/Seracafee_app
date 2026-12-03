import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/providers/cart_provider.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/screens/customer/checkout_screen.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final catalog = context.watch<CatalogProvider>();

    // Item yang sudah dihapus / ditandai tidak tersedia di katalog.
    bool unavailable(CartItem i) {
      if (!catalog.products.isNotEmpty) return false;
      final p = catalog.byId(i.productId);
      return p == null || !p.isAvailable;
    }

    final hasUnavailable = cart.items.any(unavailable);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: 'Kosongkan keranjang',
                  message: 'Semua item di keranjang akan dihapus.',
                  confirmLabel: 'Kosongkan',
                  destructive: true,
                );
                if (ok && context.mounted) {
                  context.read<CartProvider>().clear();
                }
              },
              child: const Text('Kosongkan'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const EmptyView(
              icon: Icons.shopping_bag_outlined,
              title: 'Keranjang masih kosong',
              message: 'Pilih menu favoritmu dari tab Menu.',
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(kPad),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      final bad = unavailable(item);
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: cardDecoration(),
                        child: Row(
                          children: [
                            ProductImage(
                                url: item.imageUrl, width: 68, height: 68),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  if (bad)
                                    const Text('Tidak tersedia, hapus dari keranjang',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.error))
                                  else
                                    Text(formatRupiah(item.price),
                                        style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  QuantityStepper(
                                    value: item.quantity,
                                    onChanged: (v) => context
                                        .read<CartProvider>()
                                        .setQuantity(item.productId, v),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: AppColors.textSecondary),
                              onPressed: () => context
                                  .read<CartProvider>()
                                  .remove(item.productId),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(kPad, 14, kPad, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Subtotal (${cart.totalQuantity} item)',
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                            Text(formatRupiah(cart.total),
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Total akhir dihitung ulang oleh server saat pesanan dibuat.',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          label: 'Checkout',
                          onPressed: hasUnavailable
                              ? () => showMessage(context,
                                  'Hapus menu yang tidak tersedia terlebih dahulu.',
                                  error: true)
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const CheckoutScreen()),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
