
class OrderDetailItem {
  final int orderItemId;
  final int productId;
  final String productName;
  final String? productImage;
  final int quantity;
  final double price;
  final double subtotal;

  const OrderDetailItem({
    required this.orderItemId,
    required this.productId,
    required this.productName,
    this.productImage,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  factory OrderDetailItem.fromJson(Map<String, dynamic> json) {
    return OrderDetailItem(
      orderItemId: int.parse(json['order_item_id'].toString()),
      productId: int.parse(json['product_id'].toString()),
      productName: json['product_name']?.toString() ?? '',
      productImage: json['product_image']?.toString(),
      quantity: int.parse(json['quantity'].toString()),
      price: double.parse(json['price'].toString()),
      subtotal: double.parse(json['subtotal'].toString()),
    );
  }
}

class OrderPayment {
  final String? method;
  final String? status;
  final double? amount;

  const OrderPayment({
    this.method,
    this.status,
    this.amount,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> json) {
    return OrderPayment(
      method: json['method']?.toString(),
      status: json['status']?.toString(),
      amount: json['amount'] == null
          ? null
          : double.parse(json['amount'].toString()),
    );
  }
}

class OrderDetail {
  final int orderId;
  final int userId;
  final DateTime orderDate;
  final double totalPrice;
  final String status;
  final OrderPayment payment;
  final List<OrderDetailItem> items;

  const OrderDetail({
    required this.orderId,
    required this.userId,
    required this.orderDate,
    required this.totalPrice,
    required this.status,
    required this.payment,
    required this.items,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final paymentData = json['payment'];
    final itemsData = json['items'];

    return OrderDetail(
      orderId: int.parse(json['order_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      orderDate: DateTime.parse(json['order_date'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status']?.toString() ?? 'pending',
      payment: OrderPayment.fromJson(
        paymentData is Map
            ? Map<String, dynamic>.from(paymentData)
            : <String, dynamic>{},
      ),
      items: itemsData is List
          ? itemsData
              .map(
                (item) => OrderDetailItem.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
    );
  }
}
  