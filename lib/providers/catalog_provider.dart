import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/services/api_service.dart';

/// Kategori dan produk (dipakai customer untuk katalog dan admin untuk CRUD).
class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this._api);
  final ApiService _api;

  List<Category> categories = [];
  List<Product> products = [];
  bool loading = false;
  String? error;

  /// Dipanggil setelah produk berhasil dimuat (untuk sinkronisasi keranjang).
  void Function(List<Product> products)? onProductsLoaded;

  Product? byId(int id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final cats = await _api.categories();
      final prods = await _api.products();
      categories = cats;
      products = prods;
      onProductsLoaded?.call(prods);
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  // ---- kategori (admin). Melempar ApiException bila gagal. ----
  Future<void> addCategory(String name) async {
    await _api.createCategory(name);
    await load();
  }

  Future<void> renameCategory(int id, String name) async {
    await _api.updateCategory(id, name);
    await load();
  }

  Future<void> removeCategory(int id) async {
    await _api.deleteCategory(id);
    await load();
  }

  // ---- produk (admin) ----
  Future<void> addProduct({
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required ImageUpload image,
  }) async {
    await _api.createProduct(
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      image: image,
    );
    await load();
  }

  Future<void> editProduct(
    int id, {
    int? categoryId,
    String? name,
    String? description,
    int? price,
    bool? isAvailable,
    ImageUpload? image,
  }) async {
    await _api.updateProduct(
      id,
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      isAvailable: isAvailable,
      image: image,
    );
    await load();
  }

  Future<void> removeProduct(int id) async {
    await _api.deleteProduct(id);
    await load();
  }
}
