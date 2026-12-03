import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/services/api_service.dart';

class PaymentsProvider extends ChangeNotifier {
  PaymentsProvider(this._api);
  final ApiService _api;

  List<Payment> payments = [];
  bool loading = false;
  String? error;

  // Backend tidak punya endpoint pembayaran untuk customer, jadi metode yang
  // dipilih disimpan lokal agar bisa ditampilkan di riwayat pesanan.
  int? _userId;
  final Map<int, String> _localMethods = {};

  Future<void> setUser(int userId) async {
    _userId = userId;
    _localMethods.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      final prefix = 'pay_${userId}_';
      for (final k in prefs.getKeys()) {
        if (k.startsWith(prefix)) {
          final id = int.tryParse(k.substring(prefix.length));
          final v = prefs.getString(k);
          if (id != null && v != null) _localMethods[id] = v;
        }
      }
    } catch (_) {}
    notifyListeners();
  }

  void reset() {
    _userId = null;
    _localMethods.clear();
    payments = [];
    loading = false;
    error = null;
    notifyListeners();
  }

  String? localMethod(int orderId) => _localMethods[orderId];

  Payment? forOrder(int orderId) {
    for (final p in payments) {
      if (p.orderId == orderId) return p;
    }
    return null;
  }

  Future<void> loadAll() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      payments = await _api.payments();
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  /// Customer: membuat catatan pembayaran. Melempar ApiException bila gagal.
  Future<void> create(int orderId, String method) async {
    await _api.createPayment(orderId, method);
    _localMethods[orderId] = method;
    notifyListeners();
    final uid = _userId;
    if (uid == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pay_${uid}_$orderId', method);
    } catch (_) {}
  }

  /// Admin/kasir: konfirmasi pembayaran. Melempar ApiException bila gagal.
  Future<void> confirm(int id) async {
    await _api.confirmPayment(id);
    await loadAll();
  }
}
