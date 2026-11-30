import '../models/category_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class CategoryService {
  // Mengambil semua kategori
  static Future<List<Category>> getCategories() async {
    final response = await ApiService.get('/categories');

    dynamic categoryData = response;

    if (response is Map<String, dynamic>) {
      categoryData = response['data'];
    }

    if (categoryData is! List) {
      throw Exception('Format data kategori dari server tidak valid.');
    }

    return categoryData
        .map((item) => Category.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  // Menambahkan kategori
  static Future<void> createCategory({
    required String name,
    String? description,
  }) async {
    final token = await _getAdminToken();

    await ApiService.post('/categories', {
      'name': name,
      'description': description,
    }, token: token);
  }

  // Mengubah kategori
  static Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    final token = await _getAdminToken();

    await ApiService.put('/categories/$id', {
      'name': name,
      'description': description,
    }, token: token);
  }

  // Menghapus kategori
  static Future<void> deleteCategory(int id) async {
    final token = await _getAdminToken();

    await ApiService.delete('/categories/$id', token: token);
  }

  // Mengambil token admin
  static Future<String> _getAdminToken() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi admin tidak ditemukan. Silakan login kembali.');
    }

    return token;
  }
}
