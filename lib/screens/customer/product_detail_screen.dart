import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/cart_provider.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});
  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: ProductImage(
              url: p.imageUrl,
              height: 280,
              width: double.infinity,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (p.categoryName.isNotEmpty)
                      StatusChip(
                        label: p.categoryName,
                        background: AppColors.softGreen,
                        foreground: AppColors.deepGreen,
                      ),
                    const SizedBox(width: 8),
                    StatusChip(
                      label: p.isAvailable ? 'Tersedia' : 'Habis',
                      background: p.isAvailable
                          ? AppColors.creamSoft
                          : AppColors.errorSoft,
                      foreground:
                          p.isAvailable ? AppColors.warning : AppColors.error,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(p.name,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.2)),
                const SizedBox(height: 8),
                Text(formatRupiah(p.price),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
                const SizedBox(height: 18),
                const Text('Deskripsi',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 6),
                Text(
                  p.description ?? 'Belum ada deskripsi untuk menu ini.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(kPad, 12, kPad, 12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: p.isAvailable
              ? Row(
                  children: [
                    QuantityStepper(
                      value: _qty,
                      onChanged: (v) => setState(() => _qty = v),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'Tambah  •  ${formatRupiah(p.price * _qty)}',
                        icon: Icons.add_shopping_cart_rounded,
                        onPressed: () {
                          context.read<CartProvider>().add(p, _qty);
                          showMessage(context,
                              '${p.name} ditambahkan ke keranjang');
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                )
              : const SizedBox(
                  height: 50,
                  child: Center(
                    child: Text('Menu ini sedang tidak tersedia',
                        style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
        ),
      ),
    );
  }
}
