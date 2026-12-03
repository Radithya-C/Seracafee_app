import 'package:seracafee_app/core/utils/format.dart';

class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: toInt(j['id']),
        name: '${j['name'] ?? ''}',
        email: '${j['email'] ?? ''}',
        role: '${j['role'] ?? 'customer'}',
      );

  bool get isAdmin => role == 'admin';
  bool get isCashier => role == 'cashier';
  bool get isStaff => isAdmin || isCashier;

  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'cashier':
        return 'Kasir';
      default:
        return 'Pelanggan';
    }
  }
}

class Category {
  final int id;
  final String name;

  const Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: toInt(j['id']), name: '${j['name'] ?? ''}');
}

class Product {
  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;

  const Product({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: toInt(j['id']),
        categoryId: toInt(j['category_id']),
        categoryName: '${j['category_name'] ?? ''}',
        name: '${j['name'] ?? ''}',
        description: toStr(j['description']),
        price: toDouble(j['price']),
        imageUrl: toStr(j['image_url']),
        isAvailable: toBool(j['is_available']),
      );
}

class Order {
  final int id;
  final int userId;
  final String orderNumber;
  final String? customerName;
  final double totalPrice;
  final String status;
  final DateTime? createdAt;

  const Order({
    required this.id,
    required this.userId,
    required this.orderNumber,
    required this.customerName,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: toInt(j['id']),
        userId: toInt(j['user_id']),
        orderNumber: '${j['order_number'] ?? ''}',
        customerName: toStr(j['customer_name']),
        totalPrice: toDouble(j['total_price']),
        status: '${j['order_status'] ?? 'pending'}',
        createdAt: toDate(j['created_at']),
      );

  Order copyWith({String? status}) => Order(
        id: id,
        userId: userId,
        orderNumber: orderNumber,
        customerName: customerName,
        totalPrice: totalPrice,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}

class OrderItem {
  final int productId;
  final String productName;
  final String? imageUrl;
  final int quantity;
  final double price;
  final double subtotal;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: toInt(j['product_id']),
        productName: '${j['product_name'] ?? ''}',
        imageUrl: toStr(j['image_url']),
        quantity: toInt(j['quantity']),
        price: toDouble(j['price']),
        subtotal: toDouble(j['subtotal']),
      );
}

class OrderDetail {
  final Order order;
  final List<OrderItem> items;

  const OrderDetail({required this.order, required this.items});
}

class CreatedOrder {
  final int id;
  final String orderNumber;
  final double totalPrice;
  final String status;

  const CreatedOrder({
    required this.id,
    required this.orderNumber,
    required this.totalPrice,
    required this.status,
  });

  factory CreatedOrder.fromJson(Map<String, dynamic> j) => CreatedOrder(
        id: toInt(j['id']),
        orderNumber: '${j['order_number'] ?? ''}',
        totalPrice: toDouble(j['total_price']),
        status: '${j['order_status'] ?? 'pending'}',
      );
}

class Payment {
  final int id;
  final int orderId;
  final String method;
  final double amountPaid;
  final String status;
  final DateTime? paidAt;
  final String? orderNumber;
  final String? customerName;

  const Payment({
    required this.id,
    required this.orderId,
    required this.method,
    required this.amountPaid,
    required this.status,
    required this.paidAt,
    required this.orderNumber,
    required this.customerName,
  });

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: toInt(j['id']),
        orderId: toInt(j['order_id']),
        method: '${j['payment_method'] ?? 'cash'}',
        amountPaid: toDouble(j['amount_paid']),
        status: '${j['payment_status'] ?? 'unpaid'}',
        paidAt: toDate(j['paid_at']),
        orderNumber: toStr(j['order_number']),
        customerName: toStr(j['customer_name']),
      );

  bool get isPaid => status == 'paid';
}

class StoreSettings {
  final String storeName;
  final String? address;
  final String? phone;
  final String? logoUrl;

  const StoreSettings({
    required this.storeName,
    this.address,
    this.phone,
    this.logoUrl,
  });

  factory StoreSettings.fromJson(Map<String, dynamic> j) => StoreSettings(
        storeName: '${j['store_name'] ?? 'SeraCafee'}',
        address: toStr(j['address']),
        phone: toStr(j['phone']),
        logoUrl: toStr(j['logo_url']),
      );
}

class DashboardData {
  final int totalProducts;
  final int totalCategories;
  final int totalOrders;
  final double totalRevenue;
  final List<Order> recentOrders;

  const DashboardData({
    required this.totalProducts,
    required this.totalCategories,
    required this.totalOrders,
    required this.totalRevenue,
    required this.recentOrders,
  });
}
