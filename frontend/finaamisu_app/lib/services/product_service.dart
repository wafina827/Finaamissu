
import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  static Future<List<Product>> getProducts() async {
    final response = await ApiService.get('/products');

    dynamic productData = response;

    if (response is Map<String, dynamic>) {
      productData = response['products'] ?? response['data'];
    }

    if (productData is! List) {
      throw Exception('Format data produk dari server tidak valid');
    }

    return productData
        .map((item) => Product.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }
}
