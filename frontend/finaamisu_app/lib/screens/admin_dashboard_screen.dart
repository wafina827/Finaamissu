
import 'package:flutter/material.dart';

import '../models/dashboard_stats_model.dart';
import '../services/dashboard_service.dart';
import '../services/auth_service.dart';

import 'admin_product_screen.dart';
import 'admin_category_screen.dart';
import 'admin_order_screen.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DashboardStats? _stats;

  bool _isLoading = true;
  bool _isLoggingOut = false;
  String? _errorMessage;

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
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await DashboardService.getStats();

      if (!mounted) return;

      setState(() {
        _stats = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text(
            'Konfirmasi Logout',
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun admin?',
            style: TextStyle(color: secondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: secondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal logout: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  String _formatRupiah(double value) {
    final digits = value.round().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);

      final remaining = digits.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp $buffer';
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: softAccent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 23,
              color: color,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: secondary,
            ),
          ),
        ],
      ),
    );
  }

  void _openProductManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminProductScreen(),
      ),
    );
  }

  void _openCategoryManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminCategoryScreen(),
      ),
    );
  }

  void _openOrderManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminOrderScreen(),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 8,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: softAccent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: primary,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: secondary,
              fontSize: 11,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: secondary,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: primary,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDashboardContent() {
    return RefreshIndicator(
      onRefresh: _loadStats,
      color: accent,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: softAccent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang, Admin!',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Berikut ringkasan toko Finaamisu.',
                    style: TextStyle(
                      fontSize: 13,
                      color: secondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            _buildSectionTitle('Ringkasan Statistik'),

            const SizedBox(height: 13),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                _buildStatCard(
                  title: 'Total Produk',
                  value: _stats!.totalProducts.toString(),
                  icon: Icons.inventory_2_outlined,
                  color: primary,
                ),
                _buildStatCard(
                  title: 'Total Pesanan',
                  value: _stats!.totalOrders.toString(),
                  icon: Icons.shopping_bag_outlined,
                  color: accent,
                ),
                _buildStatCard(
                  title: 'Total Pelanggan',
                  value: _stats!.totalCustomers.toString(),
                  icon: Icons.people_outline,
                  color: secondary,
                ),
                _buildStatCard(
                  title: 'Total Pendapatan',
                  value: _formatRupiah(_stats!.totalRevenue),
                  icon: Icons.account_balance_wallet_outlined,
                  color: const Color(0xFF8A796B),
                ),
              ],
            ),

            const SizedBox(height: 27),

            _buildSectionTitle('Menu Manajemen'),

            const SizedBox(height: 13),

            _buildMenuCard(
              title: 'Manajemen Produk',
              subtitle: 'Tambah, edit, dan hapus produk toko.',
              icon: Icons.inventory_2_outlined,
              onTap: _openProductManagement,
            ),

            const SizedBox(height: 12),

            _buildMenuCard(
              title: 'Manajemen Kategori',
              subtitle: 'Tambah, edit, dan hapus kategori produk.',
              icon: Icons.category_outlined,
              onTap: _openCategoryManagement,
            ),

            const SizedBox(height: 12),

            _buildMenuCard(
              title: 'Manajemen Pesanan',
              subtitle: 'Lihat dan kelola seluruh pesanan pelanggan.',
              icon: Icons.receipt_long_outlined,
              onTap: _openOrderManagement,
            ),

            const SizedBox(height: 22),

            if (_errorMessage != null)
              Text(
                'Gagal memperbarui data: $_errorMessage',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),

            if (_isLoading)
              const LinearProgressIndicator(
                color: accent,
                backgroundColor: softAccent,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            color: primary,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: background,
        foregroundColor: primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadStats,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh statistik',
          ),
          IconButton(
            onPressed: _isLoggingOut ? null : _logout,
            icon: _isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primary,
                    ),
                  )
                : const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _isLoading && _stats == null
          ? const Center(
              child: CircularProgressIndicator(color: accent),
            )
          : _errorMessage != null && _stats == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 55,
                          color: secondary,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Gagal Memuat Dashboard',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: secondary),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: _loadStats,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildDashboardContent(),
    );
  }
}
