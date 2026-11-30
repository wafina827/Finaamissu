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
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DashboardStats? _stats;

  bool _isLoading = true;
  bool _isLoggingOut = false;
  String? _errorMessage;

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
          title: const Text('Konfirmasi Logout'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun admin?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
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
        MaterialPageRoute(builder: (context) => const LoginScreen()),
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
          backgroundColor: Colors.red,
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
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  void _openProductManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminProductScreen()),
    );
  }

  void _openCategoryManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminCategoryScreen()),
    );
  }

  void _openOrderManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminOrderScreen()),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _buildProductMenu() {
    return _buildMenuCard(
      title: 'Manajemen Produk',
      subtitle: 'Tambah, edit, dan hapus produk toko.',
      icon: Icons.inventory_2_outlined,
      backgroundColor: const Color(0xFFFFE4E9),
      iconColor: const Color(0xFFD98291),
      onTap: _openProductManagement,
    );
  }

  Widget _buildCategoryMenu() {
    return _buildMenuCard(
      title: 'Manajemen Kategori',
      subtitle: 'Tambah, edit, dan hapus kategori produk.',
      icon: Icons.category_outlined,
      backgroundColor: const Color(0xFFE8E0FF),
      iconColor: const Color(0xFF8B72C9),
      onTap: _openCategoryManagement,
    );
  }

  Widget _buildOrderMenu() {
    return _buildMenuCard(
      title: 'Manajemen Pesanan',
      subtitle: 'Lihat dan kelola seluruh pesanan pelanggan.',
      icon: Icons.receipt_long_outlined,
      backgroundColor: const Color(0xFFE0F2F1),
      iconColor: const Color(0xFF388E83),
      onTap: _openOrderManagement,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFFD98291),
        foregroundColor: Colors.white,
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
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading && _stats == null
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD98291)),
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
                      size: 60,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Gagal Memuat Dashboard',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadStats,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadStats,
              color: const Color(0xFFD98291),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat Datang, Admin!',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Berikut ringkasan toko Finaamisu.',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Ringkasan Statistik',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.25,
                      children: [
                        _buildStatCard(
                          title: 'Total Produk',
                          value: _stats!.totalProducts.toString(),
                          icon: Icons.inventory_2,
                          color: Colors.blue,
                        ),
                        _buildStatCard(
                          title: 'Total Pesanan',
                          value: _stats!.totalOrders.toString(),
                          icon: Icons.shopping_bag,
                          color: Colors.orange,
                        ),
                        _buildStatCard(
                          title: 'Total Pelanggan',
                          value: _stats!.totalCustomers.toString(),
                          icon: Icons.people,
                          color: Colors.green,
                        ),
                        _buildStatCard(
                          title: 'Total Pendapatan',
                          value: _formatRupiah(_stats!.totalRevenue),
                          icon: Icons.account_balance_wallet,
                          color: const Color(0xFFD98291),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Menu Manajemen',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildProductMenu(),
                    const SizedBox(height: 12),
                    _buildCategoryMenu(),
                    const SizedBox(height: 12),
                    _buildOrderMenu(),
                    const SizedBox(height: 24),
                    if (_errorMessage != null)
                      Text(
                        'Gagal memperbarui data: $_errorMessage',
                        style: const TextStyle(color: Colors.red),
                      ),
                    if (_isLoading)
                      const LinearProgressIndicator(color: Color(0xFFD98291)),
                  ],
                ),
              ),
            ),
    );
  }
}
