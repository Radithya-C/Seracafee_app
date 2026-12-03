import 'dart:convert';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seracafee_app/models/models.dart';

class CartItem {
  final int productId;
  String name;
  double price;
  String? imageUrl;
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'name': name,
        'price': price,
        'image_url': imageUrl,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        productId: (j['product_id'] as num).toInt(),
        name: '${j['name']}',
        price: (j['price'] as num).toDouble(),
        imageUrl: j['image_url'] as String?,
        quantity: (j['quantity'] as num).toInt(),
      );
}

/// Keranjang lokal (backend tidak punya endpoint keranjang).
/// Disimpan per-user di SharedPreferences. Total final dihitung oleh backend.
class CartProvider extends ChangeNotifier {
  static const int maxQty = 99;

  final List<CartItem> _items = [];
  int? _userId;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get totalQuantity => _items.fold(0, (s, i) => s + i.quantity);
  double get total => _items.fold(0.0, (s, i) => s + i.price * i.quantity);

  Future<void> loadFor(int userId) async {
    _userId = userId;
    _items.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('cart_$userId');
      if (raw != null) {
        final list = jsonDecode(raw) as List;
        for (final e in list) {
          _items.add(CartItem.fromJson(Map<String, dynamic>.from(e as Map)));
        }
      }
    } catch (_) {
      _items.clear();
    }
    notifyListeners();
  }

  /// Menghapus state di memori saja (data tersimpan tetap ada untuk user itu).
  void reset() {
    _userId = null;
    _items.clear();
    notifyListeners();
  }

  void add(Product p, int qty) {
    for (final i in _items) {
      if (i.productId == p.id) {
        i.quantity = (i.quantity + qty).clamp(1, maxQty);
        _changed();
        return;
      }
    }
    _items.add(CartItem(
      productId: p.id,
      name: p.name,
      price: p.price,
      imageUrl: p.imageUrl,
      quantity: qty.clamp(1, maxQty),
    ));
    _changed();
  }

  void setQuantity(int productId, int qty) {
    for (final i in _items) {
      if (i.productId == productId) {
        i.quantity = qty.clamp(1, maxQty);
        break;
      }
    }
    _changed();
  }

  void remove(int productId) {
    _items.removeWhere((i) => i.productId == productId);
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }

  /// Menyamakan nama/harga/gambar dengan katalog terbaru.
  void syncWith(List<Product> products) {
    var changed = false;
    for (final i in _items) {
      for (final p in products) {
        if (p.id == i.productId) {
          if (i.price != p.price || i.name != p.name || i.imageUrl != p.imageUrl) {
            i.price = p.price;
            i.name = p.name;
            i.imageUrl = p.imageUrl;
            changed = true;
          }
          break;
        }
      }
    }
    if (changed) _changed();
  }

  void _changed() {
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    final id = _userId;
    if (id == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'cart_$id',
        jsonEncode(_items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }
}
