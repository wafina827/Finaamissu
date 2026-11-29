
import 'package:flutter/material.dart';

import '../services/api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  bool isLoading = false;
  String? errorMessage;
  List<dynamic> products = [];

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('/products');

      if (response is! Map || response['data'] is! List) {
        throw Exception('Format respons produk tidak sesuai');
      }

      setState(() {
        products = response['data'] as List<dynamic>;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finaamisu API Test'),
        backgroundColor: Colors.pink.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Backend Connection Test',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            if (isLoading)
              const CircularProgressIndicator(),

            if (errorMessage != null)
              Text(
                'Error: $errorMessage',
                style: const TextStyle(color: Colors.red),
              ),

            if (!isLoading && errorMessage == null)
              Text(
                'Berhasil mengambil ${products.length} produk!',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),

            const SizedBox(height: 16),

            Expanded(
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];

                  return Card(
                    child: ListTile(
                      title: Text(
                        product['name']?.toString() ?? 'Tanpa nama',
                      ),
                      subtitle: Text(
                        'Harga: ${product['price'] ?? '-'}',
                      ),
                    ),
                  );
                },
              ),
            ),

            ElevatedButton(
              onPressed: isLoading ? null : loadProducts,
              child: const Text('Muat Ulang Produk'),
            ),
          ],
        ),
      ),
    );
  }
}
