
import '../models/category_model.dart';
import 'api_service.dart';

class CategoryService {
  static Future<List<Category>> getCategories() async {
    final response = await ApiService.get('/categories');

    dynamic categoryData = response;

    if (response is Map<String, dynamic>) {
      categoryData = response['data'];
    }

    if (categoryData is! List) {
      throw Exception(
        'Format data kategori dari server tidak valid.',
      );
    }

    return categoryData
        .map(
          (item) => Category.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
