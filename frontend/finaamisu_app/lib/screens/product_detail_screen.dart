
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '../providers/cart_provider.dart';
import '../services/category_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<List<Category>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = CategoryService.getCategories();
  }

  String _formatPrice(double price) {
    final formatted = price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );

    return 'Rp $formatted';
  }

  void _addToCart() {
    final product = widget.product;

    if (product.stock <= 0) return;

    final added = context.read<CartProvider>().addItem(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${product.name} ditambahkan ke keranjang'
              : 'Jumlah produk sudah mencapai batas stok',
        ),
        backgroundColor: added ? Colors.green : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8F0),
        title: const Text(
          'Detail Produk',
          style: TextStyle(
            color: Color(0xFF593C35),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar produk
            SizedBox(
              width: double.infinity,
              height: 280,
              child: product.image != null &&
                      product.image!.isNotEmpty
                  ? Image.network(
                      product.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 80,
                            color: Colors.grey,
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: Icon(
                        Icons.cake_outlined,
                        size: 90,
                        color: Color(0xFFD98291),
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama produk
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF593C35),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Harga
                  Text(
                    _formatPrice(product.price),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD98291),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  // Informasi produk
                  const Text(
                    'Informasi Produk',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF593C35),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      const Icon(
                        Icons.category_outlined,
                        color: Color(0xFFD98291),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FutureBuilder<List<Category>>(
                          future: _categoriesFuture,
                          builder: (context, snapshot) {
                            String categoryName =
                                'Kategori #${product.categoryId}';

                            if (snapshot.hasData) {
                              for (final category in snapshot.data!) {
                                if (category.id == product.categoryId) {
                                  categoryName = category.name;
                                  break;
                                }
                              }
                            }

                            return Text(
                              categoryName,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF593C35),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Icon(
                        product.stock > 0
                            ? Icons.inventory_2_outlined
                            : Icons.remove_shopping_cart_outlined,
                        color: product.stock > 0
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        product.stock > 0
                            ? 'Stok tersedia: ${product.stock}'
                            : 'Stok habis',
                        style: TextStyle(
                          fontSize: 15,
                          color: product.stock > 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF593C35),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    product.description.isNotEmpty
                        ? product.description
                        : 'Belum ada deskripsi untuk produk ini.',
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.brown,
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),

      // Tombol tambah ke keranjang
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: product.stock <= 0 ? null : _addToCart,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text(
                'TAMBAHKAN KE KERANJANG',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD98291),
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
