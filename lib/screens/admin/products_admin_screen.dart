import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/screens/admin/product_form_screen.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class ProductsAdminScreen extends StatefulWidget {
  const ProductsAdminScreen({super.key});

  @override
  State<ProductsAdminScreen> createState() => _ProductsAdminScreenState();
}

class _ProductsAdminScreenState extends State<ProductsAdminScreen> {
  int? _busyId;

  void _openForm([Product? product]) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product)));
  }

  Future<void> _toggle(Product p, bool value) async {
    setState(() => _busyId = p.id);
    try {
      await context.read<CatalogProvider>().editProduct(p.id, isAvailable: value);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _busyId = null);
  }

  Future<void> _delete(Product p) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus produk',
      message:
          'Hapus "${p.name}"? Produk yang sudah pernah dipesan tidak bisa dihapus; nonaktifkan ketersediaannya saja.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<CatalogProvider>().removeProduct(p.id);
      if (mounted) showMessage(context, 'Produk dihapus');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final list = catalog.products;

    Widget body;
    if (catalog.loading && list.isEmpty) {
      body = const LoadingView();
    } else if (catalog.error != null && list.isEmpty) {
      body = AppScrollableState(
        child: ErrorView(
            message: catalog.error!,
            onRetry: () => context.read<CatalogProvider>().load()),
      );
    } else if (list.isEmpty) {
      body = const AppScrollableState(
        child: EmptyView(
          icon: Icons.coffee_outlined,
          title: 'Belum ada produk',
          message: 'Tambahkan produk pertama dengan tombol di bawah.',
        ),
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(kPad, kPad, kPad, 96),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final p = list[i];
          return InkWell(
            borderRadius: BorderRadius.circular(kRadius),
            onTap: () => _openForm(p),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: cardDecoration(),
              child: Row(
                children: [
                  ProductImage(url: p.imageUrl, width: 64, height: 64),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(p.categoryName,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(formatRupiah(p.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Switch(
                        value: p.isAvailable,
                        activeColor: AppColors.primary,
                        onChanged: _busyId == p.id ? null : (v) => _toggle(p, v),
                      ),
                      Text(p.isAvailable ? 'Tersedia' : 'Habis',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _openForm(p);
                      if (v == 'delete') _delete(p);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Produk')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<CatalogProvider>().load(),
        child: body,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Produk'),
      ),
    );
  }
}
