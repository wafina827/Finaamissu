
import 'package:flutter/material.dart';

import '../models/order_detail_model.dart';
import '../services/order_detail_service.dart';
import '../services/auth_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<OrderDetail> _detailFuture;

  String? _selectedStatus;
  String? _selectedPaymentStatus;

  bool _isUpdating = false;
  bool _isUpdatingPayment = false;
  bool _isAdmin = false;

  static const Color background = Color(0xFFFAF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF55483F);
  static const Color secondary = Color(0xFF8A796B);
  static const Color accent = Color(0xFFB69A7D);
  static const Color softAccent = Color(0xFFF0E9E1);
  static const Color border = Color(0xFFECE7E0);

  static const Map<String, String> _statuses = {
    'pending': 'Menunggu',
    'confirmed': 'Dikonfirmasi',
    'completed': 'Selesai',
    'cancelled': 'Dibatalkan',
  };

  static const Map<String, String> _paymentStatuses = {
    'unpaid': 'Belum Dibayar',
    'paid': 'Lunas',
    'failed': 'Gagal',
  };

  @override
  void initState() {
    super.initState();
    _loadDetail();
    _loadUserRole();
  }

  void _loadDetail() {
    _detailFuture = OrderDetailService.getOrderDetail(widget.orderId);
  }

  Future<void> _loadUserRole() async {
    try {
      final role = await AuthService.getUserRole();

      if (!mounted) return;

      setState(() {
        _isAdmin = role == 'admin';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isAdmin = false;
      });
    }
  }

  Future<void> _refreshDetail() async {
    setState(() {
      _selectedStatus = null;
      _selectedPaymentStatus = null;
      _loadDetail();
    });

    await _detailFuture;
  }

  Future<void> _updateStatus(OrderDetail order) async {
    final newStatus = _selectedStatus;

    if (newStatus == null || newStatus == order.status) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text(
            'Konfirmasi Perubahan',
            style: TextStyle(color: primary),
          ),
          content: Text(
            'Ubah status pesanan #${order.orderId} '
            'menjadi "${_statuses[newStatus]}"?',
            style: const TextStyle(color: secondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: secondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Ubah'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdating = true);

    try {
      await OrderDetailService.updateOrderStatus(
        orderId: order.orderId,
        status: newStatus,
      );

      if (!mounted) return;

      setState(() {
        _isUpdating = false;
        _selectedStatus = null;
        _loadDetail();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status pesanan berhasil diperbarui.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isUpdating = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _updatePaymentStatus(OrderDetail order) async {
    final newStatus = _selectedPaymentStatus;
    final currentStatus = order.payment.status?.toLowerCase();

    if (newStatus == null || newStatus == currentStatus) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text(
            'Konfirmasi Pembayaran',
            style: TextStyle(color: primary),
          ),
          content: Text(
            'Ubah status pembayaran pesanan #${order.orderId} '
            'menjadi "${_paymentStatuses[newStatus]}"?',
            style: const TextStyle(color: secondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: secondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Ubah'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdatingPayment = true);

    try {
      await OrderDetailService.updatePaymentStatus(
        orderId: order.orderId,
        paymentStatus: newStatus,
      );

      if (!mounted) return;

      setState(() {
        _isUpdatingPayment = false;
        _selectedPaymentStatus = null;
        _loadDetail();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status pembayaran berhasil diperbarui.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isUpdatingPayment = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui pembayaran: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  String _formatPrice(double price) {
    final value = price.toStringAsFixed(0);

    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year} '
        '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  String _statusLabel(String status) {
    return _statuses[status.toLowerCase()] ?? status;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFF527B9C);
      case 'completed':
        return const Color(0xFF5C8569);
      case 'cancelled':
        return const Color(0xFFB65E58);
      default:
        return const Color(0xFFB18A4F);
    }
  }

  String _paymentMethodLabel(String? method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'transfer':
        return 'Bank Transfer';
      case 'ewallet':
        return 'E-Wallet';
      default:
        return method ?? '-';
    }
  }

  String _paymentStatusLabel(String? status) {
    switch (status) {
      case 'paid':
        return 'Lunas';
      case 'failed':
        return 'Gagal';
      case 'unpaid':
        return 'Belum Dibayar';
      default:
        return status ?? '-';
    }
  }

  Color _paymentStatusColor(String? status) {
    switch (status) {
      case 'paid':
        return const Color(0xFF5C8569);
      case 'failed':
        return const Color(0xFFB65E58);
      default:
        return const Color(0xFFB18A4F);
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: primary,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildStatusManagement(OrderDetail order) {
    final currentStatus = order.status.toLowerCase();

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Manajemen Status Pesanan'),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            key: ValueKey('${order.status}-$_selectedStatus'),
            initialValue: _statuses.containsKey(_selectedStatus)
                ? _selectedStatus
                : currentStatus,
            decoration: InputDecoration(
              labelText: 'Status Pesanan',
              filled: true,
              fillColor: background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: accent),
              ),
            ),
            items: _statuses.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
            onChanged: _isUpdating
                ? null
                : (value) {
                    setState(() => _selectedStatus = value);
                  },
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isUpdating ||
                      (_selectedStatus ?? currentStatus) == currentStatus
                  ? null
                  : () => _updateStatus(order),
              icon: _isUpdating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined, size: 18),
              label: Text(
                _isUpdating ? 'Menyimpan...' : 'Simpan Perubahan',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: border,
                disabledForegroundColor: secondary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentManagement(OrderDetail order) {
    final currentStatus = order.payment.status?.toLowerCase() ?? 'unpaid';

    if (!_isAdmin) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: border, height: 28),

        _buildSectionTitle('Manajemen Status Pembayaran'),

        const SizedBox(height: 14),

        DropdownButtonFormField<String>(
          key: ValueKey(
            '${order.payment.status}-$_selectedPaymentStatus',
          ),
          initialValue: _paymentStatuses.containsKey(
            _selectedPaymentStatus,
          )
              ? _selectedPaymentStatus
              : currentStatus,
          decoration: InputDecoration(
            labelText: 'Status Pembayaran',
            filled: true,
            fillColor: background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: accent),
            ),
          ),
          items: _paymentStatuses.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
          onChanged: _isUpdatingPayment
              ? null
              : (value) {
                  setState(() => _selectedPaymentStatus = value);
                },
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isUpdatingPayment ||
                    (_selectedPaymentStatus ?? currentStatus) ==
                        currentStatus ||
                    !['paid', 'failed'].contains(_selectedPaymentStatus)
                ? null
                : () => _updatePaymentStatus(order),
            icon: _isUpdatingPayment
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.payment_outlined, size: 18),
            label: Text(
              _isUpdatingPayment
                  ? 'Menyimpan...'
                  : 'Simpan Status Pembayaran',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: border,
              disabledForegroundColor: secondary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductItem(OrderDetailItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: item.productImage != null &&
                    item.productImage!.isNotEmpty
                ? Image.network(
                    item.productImage!,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildImagePlaceholder();
                    },
                  )
                : _buildImagePlaceholder(),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  '${item.quantity} x ${_formatPrice(item.price)}',
                  style: const TextStyle(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            _formatPrice(item.subtotal),
            style: const TextStyle(
              color: primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: 68,
      height: 68,
      color: softAccent,
      child: const Icon(
        Icons.cake_outlined,
        color: accent,
        size: 25,
      ),
    );
  }

  Widget _buildOrderHeader(OrderDetail order) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pesanan #${order.orderId}',
            style: const TextStyle(
              color: primary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: secondary,
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(order.orderDate),
                style: const TextStyle(
                  color: secondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          _buildStatusBadge(
            _statusLabel(order.status),
            _statusColor(order.status),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSection(OrderDetail order) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Produk Dipesan'),

          const SizedBox(height: 10),

          ...order.items.asMap().entries.map((entry) {
            return Column(
              children: [
                _buildProductItem(entry.value),
                if (entry.key != order.items.length - 1)
                  const Divider(color: border, height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentSection(OrderDetail order) {
    final paymentColor = _paymentStatusColor(order.payment.status);

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Informasi Pembayaran'),

          const SizedBox(height: 18),

          _infoRow(
            'Metode Pembayaran',
            _paymentMethodLabel(order.payment.method),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Status Pembayaran',
                  style: TextStyle(
                    color: secondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _buildStatusBadge(
                _paymentStatusLabel(order.payment.status),
                paymentColor,
              ),
            ],
          ),

          _buildPaymentManagement(order),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: border, height: 1),
          ),

          _infoRow(
            'Total Pembayaran',
            _formatPrice(order.totalPrice),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: secondary,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: primary,
              fontSize: bold ? 15 : 12,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetail(OrderDetail order) {
    return RefreshIndicator(
      color: primary,
      onRefresh: _refreshDetail,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _buildOrderHeader(order),

          if (_isAdmin) ...[
            const SizedBox(height: 12),
            _buildStatusManagement(order),
          ],

          const SizedBox(height: 12),

          _buildProductSection(order),

          const SizedBox(height: 12),

          _buildPaymentSection(order),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 52,
              color: secondary,
            ),

            const SizedBox(height: 15),

            const Text(
              'Gagal Memuat Detail Pesanan',
              style: TextStyle(
                color: primary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Periksa koneksi internet dan coba kembali.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: secondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: () {
                setState(_loadDetail);
              },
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
          'Detail Pesanan',
          style: TextStyle(
            color: primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: FutureBuilder<OrderDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'Detail pesanan tidak ditemukan.',
                style: TextStyle(color: secondary),
              ),
            );
          }

          return _buildDetail(snapshot.data!);
        },
      ),
    );
  }
}
