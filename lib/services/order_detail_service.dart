
import '../models/order_detail_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class OrderDetailService {
  static Future<String> _getToken() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    return token;
  }

  // Mengambil detail pesanan
  static Future<OrderDetail> getOrderDetail(int orderId) async {
    final token = await _getToken();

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

  // Memperbarui status pesanan
  static Future<void> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    const allowedStatuses = [
      'pending',
      'confirmed',
      'completed',
      'cancelled',
    ];

    if (!allowedStatuses.contains(status)) {
      throw Exception('Status pesanan tidak valid.');
    }

    final token = await _getToken();

    await ApiService.put(
      '/orders/$orderId/status',
      {
        'status': status,
      },
      token: token,
    );
  }

  // Memperbarui status pembayaran
  static Future<void> updatePaymentStatus({
    required int orderId,
    required String paymentStatus,
  }) async {
    const allowedStatuses = [
      'paid',
      'failed',
    ];

    if (!allowedStatuses.contains(paymentStatus)) {
      throw Exception('Status pembayaran tidak valid.');
    }

    final token = await _getToken();

    await ApiService.put(
      '/orders/$orderId/payment-status',
      {
        'payment_status': paymentStatus,
      },
      token: token,
    );
  }
}
