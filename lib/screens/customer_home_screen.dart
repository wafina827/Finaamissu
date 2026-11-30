
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '../providers/cart_provider.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';
import '../services/auth_service.dart';

import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'customer_account_screen.dart';

class _HomeData {
  final List<Product> bestSellers;
  final List<Product> newArrivals;
  final List<Category> categories;
  final String userName;

  const _HomeData({
    required this.bestSellers,
    required this.newArrivals,
    required this.categories,
    required this.userName,
  });
}

class CustomerHomeScreen extends StatefulWidget {
  final ValueChanged<int> onCategorySelected;

  const CustomerHomeScreen({
    super.key,
    required this.onCategorySelected,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  late Future<_HomeData> _homeFuture;

  static const Color background = Color(0xFFFAF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF55483F);
  static const Color secondary = Color(0xFF8A796B);
  static const Color accent = Color(0xFFB69A7D);
  static const Color softAccent = Color(0xFFF0E9E1);
  static const Color borderColor = Color(0xFFECE7E0);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _homeFuture = _fetchData();
  }

  Future<_HomeData> _fetchData() async {
    final results = await Future.wait<dynamic>([
      ProductService.getBestSellers(),
      ProductService.getNewArrivals(),
      CategoryService.getCategories(),
      AuthService.getUser(),
    ]);

    final userData = results[3];

    String userName = 'Customer';

    if (userData is Map) {
      userName = userData['name']?.toString() ?? 'Customer';
    }

    return _HomeData(
      bestSellers: results[0] as List<Product>,
      newArrivals: results[1] as List<Product>,
      categories: results[2] as List<Category>,
      userName: userName,
    );
  }

  Future<void> _refresh() async {
    final newFuture = _fetchData();

    setState(() {
      _homeFuture = newFuture;
    });

    await newFuture;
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
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _openAccount() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CustomerAccountScreen(),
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

  Widget _buildGreeting(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Selamat datang,',
          style: TextStyle(
            fontSize: 14,
            color: secondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          userName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: primary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Temukan sesuatu yang manis hari ini.',
          style: TextStyle(
            fontSize: 13,
            color: secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: softAccent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -25,
            child: Container(
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -35,
            child: Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.10),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'FINAAMISU DESSERT SHOP',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: secondary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'A Little Sweetness\nMakes a Better Day.',
                style: TextStyle(
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: primary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Nikmati dessert favoritmu dan\nbuat harimu lebih istimewa.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 19, color: accent),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: primary,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _openProduct(product),
            child: SizedBox(
              height: 145,
              width: double.infinity,
              child: product.image != null && product.image!.isNotEmpty
                  ? Image.network(
                      product.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildImagePlaceholder();
                      },
                    )
                  : _buildImagePlaceholder(),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => _openProduct(product),
                    child: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _formatPrice(product.price),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  if (product.totalSold != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Terjual ${product.totalSold}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: secondary,
                      ),
                    ),
                  ],
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 35,
                    child: ElevatedButton(
                      onPressed: product.stock <= 0
                          ? null
                          : () => _addToCart(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: borderColor,
                        disabledForegroundColor: secondary,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: Text(
                        product.stock <= 0 ? 'Stok Habis' : 'Tambah',
                        style: const TextStyle(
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
        ],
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

  Widget _buildProductSection(
    String title,
    String subtitle,
    List<Product> products,
    IconData icon,
  ) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: title,
          subtitle: subtitle,
          icon: icon,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 290,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 12);
            },
            itemBuilder: (context, index) {
              return SizedBox(
                width: 174,
                child: _buildProductCard(products[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection(List<Category> categories) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Kategori',
          subtitle: 'Pilih dessert sesuai seleramu.',
          icon: Icons.grid_view_rounded,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: categories.map((category) {
            return Material(
              color: surface,
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  widget.onCategorySelected(category.id);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cake_outlined,
                        size: 16,
                        color: accent,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        category.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 35),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 40,
              color: accent,
            ),
            SizedBox(height: 10),
            Text(
              'Belum ada produk atau kategori tersedia.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(_HomeData data) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        _buildGreeting(data.userName),
        const SizedBox(height: 22),
        _buildBanner(),
        if (data.bestSellers.isNotEmpty) ...[
          const SizedBox(height: 28),
          _buildProductSection(
            'Best Seller',
            'Dessert yang paling banyak dipesan.',
            data.bestSellers,
            Icons.star_outline_rounded,
          ),
        ],
        if (data.newArrivals.isNotEmpty) ...[
          const SizedBox(height: 28),
          _buildProductSection(
            'New Desserts',
            'Jelajahi pilihan dessert terbaru kami.',
            data.newArrivals,
            Icons.auto_awesome_outlined,
          ),
        ],
        if (data.categories.isNotEmpty) ...[
          const SizedBox(height: 28),
          _buildCategorySection(data.categories),
        ],
        if (data.bestSellers.isEmpty &&
            data.newArrivals.isEmpty &&
            data.categories.isEmpty)
          _buildEmptyState(),
      ],
    );
  }

  Widget _buildErrorState(Object error) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 350,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 45,
                    color: secondary,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Gagal memuat beranda.',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refresh,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                    ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 18,
        title: const Text(
          'finaamisu',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: primary,
            letterSpacing: -0.8,
          ),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                tooltip: 'Keranjang',
                onPressed: _openCart,
                icon: Badge(
                  label: Text('${cart.totalItems}'),
                  isLabelVisible: cart.totalItems > 0,
                  backgroundColor: accent,
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: primary,
                    size: 23,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Akun',
            onPressed: _openAccount,
            icon: const Icon(
              Icons.person_outline_rounded,
              color: primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: accent,
        child: FutureBuilder<_HomeData>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: accent,
                ),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error!);
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text(
                  'Data tidak tersedia.',
                  style: TextStyle(color: secondary),
                ),
              );
            }

            return _buildHomeContent(snapshot.data!);
          },
        ),
      ),
    );
  }
}
