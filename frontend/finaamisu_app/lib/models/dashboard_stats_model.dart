
class DashboardStats {
  final int totalProducts;
  final int totalOrders;
  final int totalCustomers;
  final double totalRevenue;

  DashboardStats({
    required this.totalProducts,
    required this.totalOrders,
    required this.totalCustomers,
    required this.totalRevenue,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalProducts: int.parse(
        json['total_products'].toString(),
      ),
      totalOrders: int.parse(
        json['total_orders'].toString(),
      ),
      totalCustomers: int.parse(
        json['total_customers'].toString(),
      ),
      totalRevenue: double.parse(
        json['total_revenue'].toString(),
      ),
    );
  }
}
