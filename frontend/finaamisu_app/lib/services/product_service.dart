
import 'package:image_picker/image_picker.dart';

import '../models/product_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ProductService {
  // Mengambil semua produk
  static Future<List<Product>> getProducts() async {
    final response = await ApiService.get('/products');

    return _parseProducts(response);
  }

  // Mengambil 3 produk Best Seller
  static Future<List<Product>> getBestSellers() async {
    final response = await ApiService.get('/products/best-sellers');

    return _parseProducts(response);
  }

  // Mengambil 3 produk terbaru
  static Future<List<Product>> getNewArrivals() async {
    final response = await ApiService.get('/products/new-arrivals');

    return _parseProducts(response);
  }

  // Mengubah respons API menjadi daftar produk
  static List<Product> _parseProducts(dynamic response) {
    dynamic productData = response;

    if (response is Map<String, dynamic>) {
      productData = response['data'];
    }

    if (productData is! List) {
      throw Exception('Format data produk dari server tidak valid.');
    }

    return productData
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  // Menambahkan produk
  static Future<void> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    XFile? image,
  }) async {
    final token = await _getAdminToken();

    await ApiService.postMultipart(
      '/products',
      {
        'category_id': categoryId.toString(),
        'name': name,
        'description': description,
        'price': price.toString(),
        'stock': stock.toString(),
      },
      token: token,
      image: image,
    );
  }

  // Memperbarui produk
  static Future<void> updateProduct({
    required int id,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    XFile? image,
  }) async {
    final token = await _getAdminToken();

    await ApiService.putMultipart(
      '/products/$id',
      {
        'category_id': categoryId.toString(),
        'name': name,
        'description': description,
        'price': price.toString(),
        'stock': stock.toString(),
      },
      token: token,
      image: image,
    );
  }

  // Menghapus produk
  static Future<void> deleteProduct(int id) async {
    final token = await _getAdminToken();

    await ApiService.delete('/products/$id', token: token);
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
