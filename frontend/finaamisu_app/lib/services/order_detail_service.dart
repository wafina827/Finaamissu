
import '../models/order_detail_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class OrderDetailService {
  static Future<OrderDetail> getOrderDetail(int orderId) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final response = await ApiService.get(
      '/orders/$orderId',
      token: token,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('Format respons detail pesanan tidak valid.');
    }

    final data = response['data'];

    if (data is! Map) {
      throw Exception('Data detail pesanan tidak ditemukan.');
    }

    return OrderDetail.fromJson(
      Map<String, dynamic>.from(data),
    );
  }
}
