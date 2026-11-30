class Order {
  final int id;
  final DateTime orderDate;
  final double totalPrice;
  final String status;
  final String? customerName;
  final String? customerEmail;
  final String? paymentMethod;
  final String? paymentStatus;

  Order({
    required this.id,
    required this.orderDate,
    required this.totalPrice,
    required this.status,
    this.customerName,
    this.customerEmail,
    this.paymentMethod,
    this.paymentStatus,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.parse((json['order_id'] ?? json['id']).toString()),
      orderDate: DateTime.parse(json['order_date'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status']?.toString() ?? 'pending',
      customerName: json['customer_name']?.toString(),
      customerEmail: json['customer_email']?.toString(),
      paymentMethod: json['payment_method']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
    );
  }
}
