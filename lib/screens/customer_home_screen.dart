
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '../providers/cart_provider.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';

import 'product_detail_screen.dart';
import 'cart_screen.dart';

class _HomeData {
  final List<Product> products;
  final List<Category> categories;

  const _HomeData({
    required this.products,
    required this.categories,
  });
}

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() =>
      _CustomerHomeScreenState();
}

class _CustomerHomeScreenState
    extends State<CustomerHomeScreen> {
  late Future<_HomeData> _homeFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _homeFuture = _fetchData();
  }

  Future<_HomeData> _fetchData() async {
    final results = await Future.wait([
      ProductService.getProducts(),
      CategoryService.getCategories(),
    ]);

    return _HomeData(
      products: results[0] as List<Product>,
      categories: results[1] as List<Category>,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _loadData();
    });

    await _homeFuture;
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

  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductDetailScreen(product: product),
      ),
    );
  }

  void _addToCart(Product product) {
    final added =
        context.read<CartProvider>().addItem(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${product.name} ditambahkan ke keranjang'
              : 'Jumlah produk sudah mencapai batas stok',
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF4CDD3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to Finaamisu!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF593C35),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Temukan dessert favoritmu dan nikmati '
            'setiap momen manis bersama kami.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF593C35),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      color: Colors.white,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _openProduct(product),
              child: SizedBox(
                width: double.infinity,
                child: product.image != null &&
                        product.image!.isNotEmpty
                    ? Image.network(
                        product.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 45,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Icon(
                          Icons.cake_outlined,
                          size: 50,
                          color: Color(0xFFD98291),
                        ),
                      ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF593C35),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _formatPrice(product.price),
                  style: const TextStyle(
                    color: Color(0xFFD98291),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: product.stock <= 0
                        ? null
                        : () => _addToCart(product),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD98291),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Add to Cart',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    List<Product> products,
  ) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: 22,
            bottom: 12,
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF593C35),
            ),
          ),
        ),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.66,
          ),
          itemBuilder: (context, index) {
            return _buildProductCard(products[index]);
          },
        ),
      ],
    );
  }

  Widget _buildHomeContent(_HomeData data) {
    final unmatchedProducts = data.products.where((product) {
      return !data.categories.any(
        (category) => category.id == product.categoryId,
      );
    }).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _buildBanner(),

        if (data.products.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text('Belum ada produk tersedia.'),
            ),
          )
        else ...[
          for (final category in data.categories)
            _buildCategorySection(
              category.name,
              data.products
                  .where(
                    (product) =>
                        product.categoryId == category.id,
                  )
                  .toList(),
            ),

          _buildCategorySection(
            'Produk Lainnya',
            unmatchedProducts,
          ),
        ],

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8F0),
        title: const Text(
          'Beranda',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF593C35),
          ),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CartScreen(),
                    ),
                  );
                },
                icon: Badge(
                  label: Text('${cart.totalItems}'),
                  isLabelVisible: cart.totalItems > 0,
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Color(0xFF593C35),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _refresh,
        color: const Color(0xFFD98291),
        child: FutureBuilder<_HomeData>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFD98291),
                ),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 350,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.cloud_off_outlined,
                              size: 50,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Gagal memuat beranda.',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _refresh,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text('Data tidak tersedia.'),
              );
            }

            return _buildHomeContent(snapshot.data!);
          },
        ),
      ),
    );
  }
}
