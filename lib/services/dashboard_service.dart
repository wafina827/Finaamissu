
import '../models/dashboard_stats_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class DashboardService {
  static Future<DashboardStats> getStats() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi admin tidak ditemukan. Silakan login kembali.');
    }

    final response = await ApiService.get(
      '/dashboard/stats',
      token: token,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('Format respons dashboard tidak valid.');
    }

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Data statistik dashboard tidak ditemukan.');
    }

    return DashboardStats.fromJson(data);
  }
}
