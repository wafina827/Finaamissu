
import 'package:flutter/material.dart';

import 'customer_home_screen.dart';
import 'product_catalog_screen.dart';
import 'order_history_screen.dart';
import 'customer_account_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _selectedIndex = 0;
  int? _selectedCategoryId;

  static const Color _background = Color(0xFFFAF9F6);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primary = Color(0xFF55483F);
  static const Color _secondary = Color(0xFF8A796B);
  static const Color _softAccent = Color(0xFFF0E9E1);

  void _openCategory(int categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _selectedIndex = 1;
    });
  }

  void _clearCategory() {
    setState(() {
      _selectedCategoryId = null;
    });
  }

  final List<IconData> _icons = const [
    Icons.home_outlined,
    Icons.grid_view_rounded,
    Icons.receipt_long_outlined,
    Icons.person_outline,
  ];

  final List<String> _labels = const [
    'Beranda',
    'Produk',
    'Pesanan',
    'Akun',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      CustomerHomeScreen(onCategorySelected: _openCategory),
      ProductCatalogScreen(
        selectedCategoryId: _selectedCategoryId,
        onClearCategory: _clearCategory,
      ),
      const OrderHistoryScreen(),
      const CustomerAccountScreen(),
    ];

    return Scaffold(
      backgroundColor: _background,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFECE7E0),
            ),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_labels.length, (index) {
              final selected = _selectedIndex == index;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: selected
                          ? _softAccent
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _icons[index],
                          color: selected ? _primary : _secondary,
                          size: 23,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _labels[index],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: selected ? _primary : _secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
