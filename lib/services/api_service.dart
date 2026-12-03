import 'package:dio/dio.dart';
import 'package:seracafee_app/core/network/api_client.dart';
import 'package:seracafee_app/core/utils/format.dart';
import 'package:seracafee_app/models/models.dart';

class AuthResult {
  final AppUser user;
  final String token;
  const AuthResult(this.user, this.token);
}

class ImageUpload {
  final String path;
  final String mime;
  const ImageUpload({required this.path, required this.mime});
}

/// Semua pemanggilan endpoint backend. Tidak ada logika UI di sini.
class ApiService {
  ApiService(this._c);
  final ApiClient _c;

  // ---- helpers ----
  List<Map<String, dynamic>> _list(Map<String, dynamic> r) {
    final d = r['data'];
    if (d is! List) return const [];
    return d.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Map<String, dynamic> _map(Map<String, dynamic> r) {
    final d = r['data'];
    return d is Map ? Map<String, dynamic>.from(d) : <String, dynamic>{};
  }

  Future<MultipartFile> _file(ImageUpload img) {
    final name = img.path.split(RegExp(r'[\\/]')).last;
    return MultipartFile.fromFile(
      img.path,
      filename: name,
      contentType: DioMediaType.parse(img.mime),
    );
  }

  // ---- auth ----
  Future<AuthResult> login(String email, String password) async {
    final r = await _c.post('/api/auth/login',
        data: {'email': email, 'password': password});
    final d = _map(r);
    final token = d['token'];
    final user = d['user'];
    if (token is! String || user is! Map) {
      throw ApiException('Respons login tidak valid dari server.');
    }
    return AuthResult(AppUser.fromJson(Map<String, dynamic>.from(user)), token);
  }

  Future<void> register(String name, String email, String password) async {
    await _c.post('/api/auth/register',
        data: {'name': name, 'email': email, 'password': password});
  }

  Future<AppUser> profile() async {
    final r = await _c.get('/api/auth/profile');
    return AppUser.fromJson(_map(r));
  }

  // ---- categories ----
  Future<List<Category>> categories() async {
    final r = await _c.get('/api/categories');
    return _list(r).map(Category.fromJson).toList();
  }

  Future<void> createCategory(String name) =>
      _c.post('/api/categories', data: {'name': name});

  Future<void> updateCategory(int id, String name) =>
      _c.put('/api/categories/$id', data: {'name': name});

  Future<void> deleteCategory(int id) => _c.delete('/api/categories/$id');

  // ---- products ----
  Future<List<Product>> products() async {
    final r = await _c.get('/api/products');
    return _list(r).map(Product.fromJson).toList();
  }

  Future<void> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required ImageUpload image,
  }) async {
    final form = FormData.fromMap({
      'category_id': categoryId.toString(),
      'name': name,
      'description': description,
      'price': price.toString(),
      'image': await _file(image), // nama field harus "image"
    });
    await _c.post('/api/products', data: form);
  }

  Future<void> updateProduct(
    int id, {
    int? categoryId,
    String? name,
    String? description,
    int? price,
    bool? isAvailable,
    ImageUpload? image,
  }) async {
    final map = <String, dynamic>{};
    if (categoryId != null) map['category_id'] = categoryId.toString();
    if (name != null) map['name'] = name;
    if (description != null) map['description'] = description;
    if (price != null) map['price'] = price.toString();
    if (isAvailable != null) map['is_available'] = isAvailable ? 'true' : 'false';
    if (image != null) map['image'] = await _file(image);
    await _c.put('/api/products/$id', data: FormData.fromMap(map));
  }

  Future<void> deleteProduct(int id) => _c.delete('/api/products/$id');

  // ---- orders ----
  Future<CreatedOrder> createOrder(
    String customerName,
    List<({int productId, int quantity})> items,
  ) async {
    final r = await _c.post('/api/orders', data: {
      'customer_name': customerName,
      'items': items
          .map((i) => {'product_id': i.productId, 'quantity': i.quantity})
          .toList(),
    });
    return CreatedOrder.fromJson(_map(r));
  }

  Future<List<Order>> myOrders() async {
    final r = await _c.get('/api/orders/my');
    return _list(r).map(Order.fromJson).toList();
  }

  Future<List<Order>> allOrders() async {
    final r = await _c.get('/api/orders');
    return _list(r).map(Order.fromJson).toList();
  }

  Future<OrderDetail> orderDetail(int id) async {
    final r = await _c.get('/api/orders/$id');
    final d = _map(r);
    final order = Order.fromJson(
        Map<String, dynamic>.from((d['order'] as Map?) ?? const {}));
    final rawItems = d['items'];
    final items = rawItems is List
        ? rawItems
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <OrderItem>[];
    return OrderDetail(order: order, items: items);
  }

  Future<void> updateOrderStatus(int id, String status) =>
      _c.put('/api/orders/$id/status', data: {'order_status': status});

  // ---- payments ----
  Future<void> createPayment(int orderId, String method) => _c.post(
        '/api/payments',
        data: {'order_id': orderId, 'payment_method': method},
      );

  Future<List<Payment>> payments() async {
    final r = await _c.get('/api/payments');
    return _list(r).map(Payment.fromJson).toList();
  }

  Future<void> confirmPayment(int id) => _c.put('/api/payments/$id/confirm');

  // ---- dashboard ----
  Future<DashboardData> dashboard() async {
    final r = await _c.get('/api/dashboard');
    final d = _map(r);
    final stats = Map<String, dynamic>.from((d['statistics'] as Map?) ?? const {});
    final recent = d['recent_orders'];
    return DashboardData(
      totalProducts: toInt(stats['total_products']),
      totalCategories: toInt(stats['total_categories']),
      totalOrders: toInt(stats['total_orders']),
      totalRevenue: toDouble(stats['total_revenue']),
      recentOrders: recent is List
          ? recent
              .map((e) => Order.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : <Order>[],
    );
  }

  // ---- settings ----
  Future<StoreSettings?> settings() async {
    final r = await _c.get('/api/settings');
    final d = r['data'];
    if (d is! Map) return null;
    return StoreSettings.fromJson(Map<String, dynamic>.from(d));
  }

  Future<void> updateSettings({
    required String storeName,
    required String address,
    required String phone,
    required String logoUrl,
  }) =>
      _c.put('/api/settings', data: {
        'store_name': storeName,
        'address': address,
        'phone': phone,
        'logo_url': logoUrl,
      });
}
