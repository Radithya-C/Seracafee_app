import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/storage/token_store.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/services/api_service.dart';

enum AuthStatus { initializing, unauthenticated, authenticated, failed }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api, this._client, this._tokens) {
    _client.onUnauthorized = _handleUnauthorized;
  }

  final ApiService _api;
  final ApiClient _client;
  final TokenStore _tokens;

  AuthStatus status = AuthStatus.initializing;
  AppUser? user;
  String? startupError;
  String? notice;

  /// Dipanggil setiap kali sesi dimulai (login atau pemulihan sesi).
  Future<void> Function(AppUser user)? onLogin;

  /// Dipanggil saat sesi berakhir, untuk membersihkan state provider lain.
  void Function()? onLogout;

  /// Memulihkan sesi dari token yang tersimpan.
  Future<void> init() async {
    startupError = null;
    final token = await _tokens.read();
    if (token == null || token.isEmpty) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    status = AuthStatus.initializing;
    notifyListeners();
    try {
      final u = await _api.profile();
      await _enter(u);
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.statusCode == 404) {
        await _tokens.clear();
        status = AuthStatus.unauthenticated;
      } else {
        startupError = e.message;
        status = AuthStatus.failed;
      }
      notifyListeners();
    }
  }

  Future<void> _enter(AppUser u) async {
    user = u;
    notice = null;
    status = AuthStatus.authenticated;
    await onLogin?.call(u);
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null bila berhasil.
  Future<String?> login(String email, String password) async {
    try {
      final r = await _api.login(email.trim().toLowerCase(), password);
      await _tokens.save(r.token);
      await _enter(r.user);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Registrasi tidak mengembalikan token, jadi langsung login setelahnya.
  Future<String?> register(String name, String email, String password) async {
    try {
      await _api.register(name.trim(), email.trim().toLowerCase(), password);
    } on ApiException catch (e) {
      return e.message;
    }
    return login(email, password);
  }

  Future<void> logout() async {
    await _tokens.clear();
    user = null;
    status = AuthStatus.unauthenticated;
    onLogout?.call();
    notifyListeners();
  }

  void _handleUnauthorized() {
    if (status == AuthStatus.authenticated) {
      logout().then((_) {
        notice = 'Sesi berakhir, silakan masuk kembali.';
        notifyListeners();
      });
    }
  }
}
