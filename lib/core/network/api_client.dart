import 'package:dio/dio.dart';
import 'package:seracafee_app/core/config/env.dart';
import 'package:seracafee_app/core/storage/token_store.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;
  bool get isConflict => statusCode == 409;

  @override
  String toString() => message;

  factory ApiException.fromDio(DioException e) {
    final err = e.error;
    if (err is ApiException) return err;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Koneksi ke server timeout. Coba lagi.');
      case DioExceptionType.connectionError:
        return ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final data = e.response?.data;
        if (data is Map && data['message'] is String) {
          final msg = (data['message'] as String).trim();
          if (msg.isNotEmpty) return ApiException(msg, statusCode: code);
        }
        // Respons bukan JSON (mis. error multer / HTML dari Express).
        if (code == 401) {
          return ApiException('Sesi berakhir, silakan masuk kembali.',
              statusCode: code);
        }
        if (code == 403) {
          return ApiException('Kamu tidak memiliki akses.', statusCode: code);
        }
        if (code == 413) {
          return ApiException('File terlalu besar.', statusCode: code);
        }
        return ApiException('Terjadi kesalahan pada server ($code).',
            statusCode: code);
      case DioExceptionType.cancel:
        return ApiException('Permintaan dibatalkan.');
      default:
        return ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
        );
    }
  }
}

/// Klien HTTP tunggal. Token JWT ditempel otomatis oleh interceptor.
class ApiClient {
  ApiClient(this._tokens)
      : dio = Dio(
          BaseOptions(
            baseUrl: Env.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Accept': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) {
          final path = e.requestOptions.path;
          final isAuthCall =
              path.contains('/auth/login') || path.contains('/auth/register');
          if (e.response?.statusCode == 401 && !isAuthCall) {
            onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
  }

  final Dio dio;
  final TokenStore _tokens;

  /// Dipanggil saat server menjawab 401 pada request terautentikasi.
  void Function()? onUnauthorized;

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() call,
  ) async {
    try {
      final res = await call();
      final d = res.data;
      if (d is Map) return Map<String, dynamic>.from(d);
      return <String, dynamic>{};
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Map<String, dynamic>> get(String path) =>
      _send(() => dio.get(path));

  Future<Map<String, dynamic>> post(String path, {Object? data}) =>
      _send(() => dio.post(path, data: data));

  Future<Map<String, dynamic>> put(String path, {Object? data}) =>
      _send(() => dio.put(path, data: data));

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => dio.delete(path));
}
