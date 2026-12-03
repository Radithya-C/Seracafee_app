import 'package:flutter/material.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/screens/admin/categories_admin_screen.dart';
import 'package:seracafee_app/screens/admin/products_admin_screen.dart';
import 'package:seracafee_app/screens/admin/settings_screen.dart';

/// Menu pengelolaan khusus admin.
class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String title, String subtitle, Widget page) {
      return InkWell(
        borderRadius: BorderRadius.circular(kRadius),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => page)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola')),
      body: ListView(
        padding: const EdgeInsets.all(kPad),
        children: [
          item(Icons.coffee_outlined, 'Produk',
              'Tambah, ubah, hapus, dan atur ketersediaan menu',
              const ProductsAdminScreen()),
          const SizedBox(height: 10),
          item(Icons.category_outlined, 'Kategori',
              'Kelompokkan menu ke dalam kategori',
              const CategoriesAdminScreen()),
          const SizedBox(height: 10),
          item(Icons.storefront_outlined, 'Pengaturan toko',
              'Nama, alamat, telepon, dan logo toko', const SettingsScreen()),
        ],
      ),
    );
  }
}
