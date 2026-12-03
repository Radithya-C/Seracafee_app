import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/auth_provider.dart';
import 'package:seracafee_app/providers/cart_provider.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/providers/misc_providers.dart';
import 'package:seracafee_app/screens/customer/product_detail_screen.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  String _query = '';
  int? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final user = context.watch<AuthProvider>().user;
    final firstName = (user?.name ?? '').trim().split(' ').first;

    final q = _query.trim().toLowerCase();
    final filtered = catalog.products.where((p) {
      if (_categoryId != null && p.categoryId != _categoryId) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          (p.description ?? '').toLowerCase().contains(q);
    }).toList();

    Widget content;
    if (catalog.loading && catalog.products.isEmpty) {
      content = const SliverFillRemaining(
          hasScrollBody: false, child: LoadingView());
    } else if (catalog.error != null && catalog.products.isEmpty) {
      content = SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorView(
            message: catalog.error!,
            onRetry: () => context.read<CatalogProvider>().load()),
      );
    } else if (filtered.isEmpty) {
      content = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyView(
          icon: Icons.coffee_outlined,
          title: q.isEmpty && _categoryId == null
              ? 'Menu belum tersedia'
              : 'Menu tidak ditemukan',
          message: q.isEmpty && _categoryId == null
              ? 'Tarik ke bawah untuk memuat ulang.'
              : 'Coba kata kunci atau kategori lain.',
        ),
      );
    } else {
      content = SliverPadding(
        padding: const EdgeInsets.fromLTRB(kPad, 4, kPad, 24),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            mainAxisExtent: 246,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => _ProductTile(product: filtered[i]),
            childCount: filtered.length,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => context.read<CatalogProvider>().load(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(kPad, 16, kPad, 12),
                  child: Row(
                    children: [
                      const AppLogo(width: 110),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.watch<SettingsProvider>().storeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.deepGreen)),
                            Text(
                              firstName.isEmpty
                                  ? 'Mau pesan apa hari ini?'
                                  : 'Halo, $firstName. Mau pesan apa?',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kPad),
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    textInputAction: TextInputAction.search,
                    decoration: fieldDecoration(
                      'Cari menu',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 58,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: kPad, vertical: 12),
                    children: [
                      _CategoryChip(
                        label: 'Semua',
                        selected: _categoryId == null,
                        onTap: () => setState(() => _categoryId = null),
                      ),
                      for (final c in catalog.categories)
                        _CategoryChip(
                          label: c.name,
                          selected: _categoryId == c.id,
                          onTap: () => setState(() => _categoryId = c.id),
                        ),
                    ],
                  ),
                ),
              ),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.white,
        side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return InkWell(
      borderRadius: BorderRadius.circular(kRadius),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
      ),
      child: Container(
        decoration: cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Opacity(
                  opacity: p.isAvailable ? 1 : 0.45,
                  child: ProductImage(
                    url: p.imageUrl,
                    height: 122,
                    width: double.infinity,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(kRadius)),
                  ),
                ),
                if (!p.isAvailable)
                  const Positioned(
                    left: 8,
                    top: 8,
                    child: StatusChip(
                      label: 'Habis',
                      background: AppColors.errorSoft,
                      foreground: AppColors.error,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 2),
                    Text(p.categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(formatRupiah(p.price),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary)),
                        ),
                        if (p.isAvailable)
                          SizedBox(
                            width: 34,
                            height: 34,
                            child: IconButton.filled(
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                  backgroundColor: AppColors.primary),
                              icon: const Icon(Icons.add_rounded, size: 20),
                              onPressed: () {
                                context.read<CartProvider>().add(p, 1);
                                showMessage(
                                    context, '${p.name} ditambahkan ke keranjang');
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
