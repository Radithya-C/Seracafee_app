import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/providers/catalog_provider.dart';
import 'package:seracafee_app/services/api_service.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});
  final Product? product; // null = tambah baru

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const int _maxBytes = 5 * 1024 * 1024;

  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _description;
  int? _categoryId;
  bool _available = true;
  ImageUpload? _picked;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(
        text: p == null ? '' : p.price.round().toString());
    _description = TextEditingController(text: p?.description ?? '');
    _categoryId = p?.categoryId;
    _available = p?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (x == null) return;
      final mime = imageMimeType(x.path) ?? imageMimeType(x.name);
      if (!mounted) return;
      if (mime == null) {
        showMessage(context, 'Format gambar harus JPG, PNG, atau WebP',
            error: true);
        return;
      }
      final size = await x.length();
      if (!mounted) return;
      if (size > _maxBytes) {
        showMessage(context, 'Ukuran gambar maksimal 5 MB', error: true);
        return;
      }
      setState(() => _picked = ImageUpload(path: x.path, mime: mime));
    } catch (_) {
      if (mounted) showMessage(context, 'Gagal memilih gambar', error: true);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (!_isEdit && _picked == null) {
      setState(() => _error = 'Gambar produk wajib dipilih');
      return;
    }

    final catalog = context.read<CatalogProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final price = int.parse(_price.text.trim());
      if (_isEdit) {
        await catalog.editProduct(
          widget.product!.id,
          categoryId: _categoryId,
          name: _name.text.trim(),
          description: _description.text.trim(),
          price: price,
          isAvailable: _available,
          image: _picked,
        );
      } else {
        await catalog.addProduct(
          categoryId: _categoryId!,
          name: _name.text.trim(),
          description: _description.text.trim(),
          price: price,
          image: _picked!,
        );
      }
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Produk diperbarui' : 'Produk ditambahkan'),
        backgroundColor: AppColors.deepGreen,
      ));
      navigator.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CatalogProvider>().categories;
    final hasCategory = categories.any((c) => c.id == _categoryId);

    Widget preview;
    if (_picked != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(kRadius),
        child: Image.file(File(_picked!.path),
            height: 190, width: double.infinity, fit: BoxFit.cover),
      );
    } else {
      preview = ProductImage(
          url: widget.product?.imageUrl, height: 190, width: double.infinity);
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah produk' : 'Tambah produk')),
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
            preview,
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickImage,
              icon: const Icon(Icons.photo_library_outlined, size: 20),
              label: Text(_picked == null && !_isEdit
                  ? 'Pilih gambar (JPG/PNG/WebP, maks 5 MB)'
                  : 'Ganti gambar'),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration('Nama produk'),
              validator: (v) => validateRequired(v, 'Nama produk'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: hasCategory ? _categoryId : null,
              isExpanded: true,
              decoration: fieldDecoration('Kategori'),
              items: [
                for (final c in categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
              validator: (v) => v == null
                  ? (categories.isEmpty
                      ? 'Buat kategori terlebih dahulu'
                      : 'Pilih kategori')
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: fieldDecoration('Harga', prefixText: 'Rp '),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Harga harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration('Deskripsi (opsional)'),
            ),
            if (_isEdit) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('Tersedia untuk dipesan'),
                subtitle: const Text('Matikan bila menu sedang habis'),
                value: _available,
                onChanged: (v) => setState(() => _available = v),
              ),
            ],
            const SizedBox(height: 20),
            AppButton(
              label: _isEdit ? 'Simpan perubahan' : 'Tambah produk',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
