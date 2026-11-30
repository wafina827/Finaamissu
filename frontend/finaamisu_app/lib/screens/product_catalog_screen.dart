
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'product_detail_screen.dart';
import 'cart_screen.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '../providers/cart_provider.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';

class ProductCatalogScreen extends StatefulWidget {
  final int? selectedCategoryId;
  final VoidCallback onClearCategory;

  const ProductCatalogScreen({
    super.key,
    this.selectedCategoryId,
    required this.onClearCategory,
  });

  @override
  State<ProductCatalogScreen> createState() =>
      _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  late Future<List<Product>> _productsFuture;
  late Future<List<Category>> _categoriesFuture;

  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  static const Color background = Color(0xFFFAF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF55483F);
  static const Color secondary = Color(0xFF8A796B);
  static const Color accent = Color(0xFFB69A7D);
  static const Color softAccent = Color(0xFFF0E9E1);
  static const Color border = Color(0xFFECE7E0);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    _productsFuture = ProductService.getProducts();
    _categoriesFuture = CategoryService.getCategories();
  }

  Future<void> _refreshProducts() async {
    setState(() {
      _loadData();
    });

    await Future.wait([
      _productsFuture,
      _categoriesFuture,
    ]);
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

  void _openProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductDetailScreen(product: product),
      ),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CartScreen(),
      ),
    );
  }

  void _addToCart(Product product) {
    final added = context.read<CartProvider>().addItem(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${product.name} ditambahkan ke keranjang'
              : 'Jumlah produk sudah mencapai batas stok',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: primary,
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openProductDetail(product),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: SizedBox(
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (product.image != null &&
                          product.image!.isNotEmpty)
                        Image.network(
                          product.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder();
                          },
                        )
                      else
                        _buildImagePlaceholder(),

                      if (product.stock <= 0)
                        Container(
                          color: Colors.black.withAlpha(45),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Stok Habis',
                              style: TextStyle(
                                color: primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        _formatPrice(product.price),
                        style: const TextStyle(
                          color: primary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        product.stock > 0
                            ? 'Stok tersedia: ${product.stock}'
                            : 'Tidak tersedia',
                        style: TextStyle(
                          color: product.stock > 0
                              ? secondary
                              : Colors.red.shade400,
                          fontSize: 10,
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: ElevatedButton(
                          onPressed: product.stock <= 0
                              ? null
                              : () => _addToCart(product),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: border,
                            disabledForegroundColor: secondary,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Tambah ke Keranjang',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: softAccent,
      alignment: Alignment.center,
      child: const Icon(
        Icons.cake_outlined,
        size: 42,
        color: accent,
      ),
    );
  }

  Widget _buildCatalogContent(
    List<Product> allProducts,
    List<Category> categories,
  ) {
    final selectedCategory = categories.where(
      (category) => category.id == widget.selectedCategoryId,
    );

    final categoryName = selectedCategory.isNotEmpty
        ? selectedCategory.first.name
        : 'Kategori';

    final filteredProducts = allProducts.where((product) {
      final matchesCategory =
          widget.selectedCategoryId == null ||
          product.categoryId == widget.selectedCategoryId;

      final matchesSearch = product.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'Temukan Dessert Favoritmu',
          style: TextStyle(
            color: primary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Pilih sesuatu yang manis untuk harimu.',
          style: TextStyle(
            color: secondary,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 22),

        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Cari nama dessert...',
            hintStyle: const TextStyle(
              color: secondary,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: secondary,
              size: 21,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    icon: const Icon(
                      Icons.close,
                      color: secondary,
                    ),
                  )
                : null,
            filled: true,
            fillColor: surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: accent),
            ),
          ),
        ),

        const SizedBox(height: 16),

        if (widget.selectedCategoryId != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: softAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.filter_list,
                  color: secondary,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    categoryName,
                    style: const TextStyle(
                      color: primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onClearCategory,
                  icon: const Icon(
                    Icons.close,
                    color: secondary,
                    size: 19,
                  ),
                  tooltip: 'Hapus filter',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Semua Dessert',
              style: TextStyle(
                color: primary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${filteredProducts.length} produk',
              style: const TextStyle(
                color: secondary,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (filteredProducts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 65),
            child: Column(
              children: [
                const Icon(
                  Icons.search_off,
                  size: 52,
                  color: accent,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Produk tidak ditemukan',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Coba kata kunci atau kategori lain.',
                  style: TextStyle(
                    color: secondary,
                    fontSize: 12,
                  ),
                ),
                if (widget.selectedCategoryId != null)
                  TextButton(
                    onPressed: widget.onClearCategory,
                    child: const Text(
                      'Hapus Filter',
                      style: TextStyle(color: primary),
                    ),
                  ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: 0.62,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              return _buildProductCard(filteredProducts[index]);
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Produk',
          style: TextStyle(
            color: primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                onPressed: _openCart,
                tooltip: 'Keranjang',
                icon: Badge(
                  label: Text('${cart.totalItems}'),
                  isLabelVisible: cart.totalItems > 0,
                  backgroundColor: primary,
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: primary,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: accent,
        onRefresh: _refreshProducts,
        child: FutureBuilder<List<Product>>(
          future: _productsFuture,
          builder: (context, productSnapshot) {
            if (productSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: accent),
              );
            }

            if (productSnapshot.hasError) {
              return _buildErrorState(
                'Gagal memuat produk',
                _refreshProducts,
              );
            }

            return FutureBuilder<List<Category>>(
              future: _categoriesFuture,
              builder: (context, categorySnapshot) {
                if (categorySnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: accent),
                  );
                }

                if (categorySnapshot.hasError) {
                  return _buildErrorState(
                    'Gagal memuat kategori',
                    _refreshProducts,
                  );
                }

                return _buildCatalogContent(
                  productSnapshot.data ?? [],
                  categorySnapshot.data ?? [],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(
    String message,
    VoidCallback onRetry,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 130),
        const Icon(
          Icons.cloud_off_outlined,
          size: 52,
          color: accent,
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            message,
            style: const TextStyle(
              color: primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }
}
