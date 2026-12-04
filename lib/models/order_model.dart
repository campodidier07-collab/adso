class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'order_id': orderId,
    'product_id': productId,
    'product_name': productName,
    'quantity': quantity,
    'unit_price': unitPrice,
  };
}

class OrderModel {
  final int? id;
  final int userId;
  final String clientName;
  final double total;
  final String date;
  final int isNotified; // 0 = no leída por admin, 1 = leída

  OrderModel({
    this.id,
    required this.userId,
    required this.clientName,
    required this.total,
    required this.date,
    this.isNotified = 0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'client_name': clientName,
    'total': total,
    'date': date,
    'is_notified': isNotified,
  };

  factory OrderModel.fromMap(Map<String, dynamic> map) => OrderModel(
    id: map['id'],
    userId: map['user_id'],
    clientName: map['client_name'],
    total: map['total'] is int ? (map['total'] as int).toDouble() : map['total'],
    date: map['date'],
    isNotified: map['is_notified'],
  );
}