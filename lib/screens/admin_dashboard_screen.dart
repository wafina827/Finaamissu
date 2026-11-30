
import 'package:flutter/material.dart';

import '../models/dashboard_stats_model.dart';
import '../services/dashboard_service.dart';
import 'admin_product_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  DashboardStats? _stats;

  bool _isLoading = true;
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Navigasi ke halaman manajemen produk
  void _openProductManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminProductScreen(),
      ),
    );
  }

  Widget _buildManagementMenu() {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE4E9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            color: Color(0xFFD98291),
            size: 28,
          ),
        ),
        title: const Text(
          'Manajemen Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: const Text(
          'Tambah, edit, dan hapus produk toko.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _openProductManagement,
      ),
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
        ],
      ),
      body: _isLoading && _stats == null
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFD98291),
              ),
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
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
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
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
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
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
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
                          physics:
                              const NeverScrollableScrollPhysics(),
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
                              value: _formatRupiah(
                                _stats!.totalRevenue,
                              ),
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

                        _buildManagementMenu(),

                        const SizedBox(height: 24),

                        if (_errorMessage != null)
                          Text(
                            'Gagal memperbarui data: $_errorMessage',
                            style: const TextStyle(
                              color: Colors.red,
                            ),
                          ),

                        if (_isLoading)
                          const LinearProgressIndicator(
                            color: Color(0xFFD98291),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
