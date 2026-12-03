import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/providers/misc_providers.dart';
import 'package:seracafee_app/widgets/common.dart';
import 'package:seracafee_app/widgets/ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  late final TextEditingController _logo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsProvider>().settings;
    _name = TextEditingController(text: s?.storeName ?? '');
    _address = TextEditingController(text: s?.address ?? '');
    _phone = TextEditingController(text: s?.phone ?? '');
    _logo = TextEditingController(text: s?.logoUrl ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _logo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final settings = context.read<SettingsProvider>();
    setState(() => _saving = true);
    try {
      await settings.update(
        storeName: _name.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        logoUrl: _logo.text.trim(),
      );
      if (!mounted) return;
      showMessage(context, 'Pengaturan toko disimpan');
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan toko')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(kPad),
          children: [
            Center(
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _logo,
                builder: (context, value, _) =>
                    StoreLogo(url: value.text.trim(), size: 84),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              maxLength: 150,
              decoration: fieldDecoration('Nama toko'),
              validator: (v) => validateRequired(v, 'Nama toko'),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _address,
              minLines: 2,
              maxLines: 4,
              decoration: fieldDecoration('Alamat'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 20,
              decoration: fieldDecoration('Nomor telepon'),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _logo,
              keyboardType: TextInputType.url,
              decoration: fieldDecoration('URL logo',
                  hint: 'https://res.cloudinary.com/...'),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return null;
                final uri = Uri.tryParse(t);
                if (uri == null ||
                    !(uri.isScheme('http') || uri.isScheme('https'))) {
                  return 'URL harus diawali http:// atau https://';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            AppButton(label: 'Simpan', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
