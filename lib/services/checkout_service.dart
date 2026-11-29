
import 'auth_service.dart';
import 'api_service.dart';

class CheckoutService {
  static Future<Map<String, dynamic>> checkout({
    required List<Map<String, int>> items,
    required String paymentMethod,
  }) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    if (items.isEmpty) {
      throw Exception('Keranjang masih kosong.');
    }

    final response = await ApiService.post(
      '/orders/checkout',
      {
        'items': items,
        'payment_method': paymentMethod,
      },
      token: token,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('Format respons checkout tidak valid.');
    }

    return response;
  }
}
