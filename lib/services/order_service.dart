
import '../models/order_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class OrderService {
  static Future<List<Order>> getMyOrders() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final response = await ApiService.get(
      '/orders/my-orders',
      token: token,
    );

    dynamic orderData = response;

    if (response is Map<String, dynamic>) {
      orderData = response['orders'] ?? response['data'];
    }

    if (orderData is! List) {
      throw Exception('Format data pesanan tidak valid.');
    }

    return orderData
        .map((item) => Order.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }
}
