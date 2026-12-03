import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({this.initial});
  final String? initial;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = TextEditingController(text: widget.initial ?? '');
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Tambah kategori' : 'Ubah kategori'),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _ctl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration('Nama kategori'),
          validator: (v) => validateRequired(v, 'Nama kategori'),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        TextButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _ctl.text.trim());
    }
  }
}

class CategoriesAdminScreen extends StatelessWidget {
  const CategoriesAdminScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final name = await showDialog<String>(
        context: context, builder: (_) => const _CategoryNameDialog());
    if (name == null || !context.mounted) return;
    try {
      await context.read<CatalogProvider>().addCategory(name);
      if (context.mounted) showMessage(context, 'Kategori ditambahkan');
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    }
  }

  Future<void> _edit(BuildContext context, Category c) async {
    final name = await showDialog<String>(
        context: context, builder: (_) => _CategoryNameDialog(initial: c.name));
    if (name == null || name == c.name || !context.mounted) return;
    try {
      await context.read<CatalogProvider>().renameCategory(c.id, name);
      if (context.mounted) showMessage(context, 'Kategori diperbarui');
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    }
  }

  Future<void> _delete(BuildContext context, Category c) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus kategori',
      message: 'Hapus kategori "${c.name}"?',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await context.read<CatalogProvider>().removeCategory(c.id);
      if (context.mounted) showMessage(context, 'Kategori dihapus');
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final list = catalog.categories;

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
          icon: Icons.category_outlined,
          title: 'Belum ada kategori',
          message: 'Tambahkan kategori sebelum membuat produk.',
        ),
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(kPad, kPad, kPad, 96),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final c = list[i];
          return Container(
            padding: const EdgeInsets.only(left: 16, right: 4),
            decoration: cardDecoration(),
            height: 58,
            child: Row(
              children: [
                Expanded(
                  child: Text(c.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _edit(context, c),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 20, color: AppColors.error),
                  onPressed: () => _delete(context, c),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<CatalogProvider>().load(),
        child: body,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori'),
      ),
    );
  }
}
