import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/services/api_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._api);
  final ApiService _api;

  StoreSettings? settings;
  bool loading = false;
  String? error;

  String get storeName => settings?.storeName ?? 'SeraCafee';

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      settings = await _api.settings();
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  /// Melempar ApiException bila gagal.
  Future<void> update({
    required String storeName,
    required String address,
    required String phone,
    required String logoUrl,
  }) async {
    await _api.updateSettings(
      storeName: storeName,
      address: address,
      phone: phone,
      logoUrl: logoUrl,
    );
    await load();
  }
}

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._api);
  final ApiService _api;

  DashboardData? data;
  bool loading = false;
  String? error;

  void reset() {
    data = null;
    loading = false;
    error = null;
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await _api.dashboard();
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }
}
