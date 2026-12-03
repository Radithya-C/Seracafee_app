import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/models/models.dart';
import 'package:seracafee_app/services/api_service.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._api);
  final ApiService _api;

  // Customer
  List<Order> myOrders = [];
  bool loadingMy = false;
  String? errorMy;

  // Admin / cashier
  List<Order> allOrders = [];
  bool loadingAll = false;
  String? errorAll;

  void reset() {
    myOrders = [];
    allOrders = [];
    loadingMy = false;
    loadingAll = false;
    errorMy = null;
    errorAll = null;
    notifyListeners();
  }

  Future<void> loadMy() async {
    loadingMy = true;
    errorMy = null;
    notifyListeners();
    try {
      myOrders = await _api.myOrders();
    } on ApiException catch (e) {
      errorMy = e.message;
    }
    loadingMy = false;
    notifyListeners();
  }

  Future<void> loadAll() async {
    loadingAll = true;
    errorAll = null;
    notifyListeners();
    try {
      allOrders = await _api.allOrders();
    } on ApiException catch (e) {
      errorAll = e.message;
    }
    loadingAll = false;
    notifyListeners();
  }

  /// Melempar ApiException bila gagal.
  Future<CreatedOrder> create(
    String customerName,
    List<({int productId, int quantity})> items,
  ) async {
    final created = await _api.createOrder(customerName, items);
    // Segarkan riwayat di latar belakang; kegagalan tidak membatalkan pesanan.
    loadMy();
    return created;
  }

  Future<OrderDetail> fetchDetail(int id) => _api.orderDetail(id);

  /// Melempar ApiException bila gagal.
  Future<void> updateStatus(int id, String status) async {
    await _api.updateOrderStatus(id, status);
    allOrders = [
      for (final o in allOrders) o.id == id ? o.copyWith(status: status) : o,
    ];
    notifyListeners();
  }
}
