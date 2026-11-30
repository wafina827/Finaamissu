
class Order {
  final int id;
  final DateTime orderDate;
  final double totalPrice;
  final String status;

  Order({
    required this.id,
    required this.orderDate,
    required this.totalPrice,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.parse(
        (json['order_id'] ?? json['id']).toString(),
      ),
      orderDate: DateTime.parse(
        json['order_date'].toString(),
      ),
      totalPrice: double.parse(
        json['total_price'].toString(),
      ),
      status: json['status']?.toString() ?? 'pending',
    );
  }
}
