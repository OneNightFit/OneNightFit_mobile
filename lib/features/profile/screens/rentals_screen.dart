import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/cart/models/rental_history_model.dart';
import 'package:onenightfit_mobile/features/cart/models/seller_report_model.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';
import 'package:onenightfit_mobile/features/cart/services/rental_history_service.dart';
import 'package:onenightfit_mobile/widgets/seller_report_section.dart';

class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  final RentalHistoryService _service = RentalHistoryService();
  late Future<RentalHistoryResult> _future;

  /// Laporan seller. Hanya dimuat saat role yang login adalah seller.
  Future<SellerReport>? _reportFuture;

  /// ID rental yang sedang dikirim ke server. Mencegah tombol ditekan dua kali.
  final Set<int> _busyIds = {};

  @override
  void initState() {
    super.initState();
    _future = _service.fetchRentals();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _service.fetchRentals();
      _reportFuture = null;
    });
    await _future;
  }

  Future<void> _approveRental(RentalHistoryItem rental) async {
    if (_busyIds.contains(rental.id)) return;
    setState(() => _busyIds.add(rental.id));
    try {
      await _service.approveRental(rental.id);
      if (!mounted) return;
      _showMessage('${rental.productName} disetujui.');
      await _refresh();
    } on CartException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _busyIds.remove(rental.id));
    }
  }

  Future<void> _returnRental(RentalHistoryItem rental) async {
    if (_busyIds.contains(rental.id)) return;
    setState(() => _busyIds.add(rental.id));
    try {
      await _service.returnRental(rental.id);
      if (!mounted) return;
      _showMessage('${rental.productName} sudah dikembalikan.');
      await _refresh();
    } on CartException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _busyIds.remove(rental.id));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _statusLabel(String status, bool isSeller) {
    switch (status) {
      case 'pending':
        return isSeller
            ? 'Menunggu persetujuan'
            : 'Menunggu persetujuan seller';
      case 'approved':
        return 'Sedang disewa';
      case 'returned':
        return 'Dikembalikan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.secondary400;
      case 'returned':
        return AppColors.purple1;
      case 'completed':
        return AppColors.primary100;
      case 'cancelled':
      case 'rejected':
        return Colors.redAccent;
      default:
        return AppColors.secondary300;
    }
  }

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Mengubah '2026-12-09' menjadi '09 Dec 2026'. Jika format tidak dikenali, dikembalikan apa adanya.
  String _formatDate(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    final month = int.tryParse(parts[1]) ?? 0;
    if (month < 1 || month > 12) return iso;
    return '${parts[2]} ${_months[month - 1]} ${parts[0]}';
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.isLoggedIn) {
      return const Scaffold(
        body: Center(
          child: Text('Silakan login untuk melihat riwayat rental.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rentals')),
      body: FutureBuilder<RentalHistoryResult>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.secondary400),
            );
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is CartException
                ? error.message
                : error.toString();
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.secondary100),
                    ),
                    const SizedBox(height: 16),
                    OnfGradientButton(label: 'Retry', onPressed: _refresh),
                  ],
                ),
              ),
            );
          }

          final result = snapshot.data!;
          final isSeller = result.isSeller;
          final rentals = result.rentals;

          if (isSeller) {
            _reportFuture ??= _service.fetchReport();
          }

          return RefreshIndicator(
            color: AppColors.secondary400,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Text(
                      isSeller ? 'Shop ' : 'Your ',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    OnfGradientText(
                      isSeller ? 'overview' : 'Rentals',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (isSeller && _reportFuture != null) _buildReport(),
                Text(
                  isSeller ? 'Rentals of your products' : 'Rental history',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (rentals.isEmpty)
                  OnfPanel(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          isSeller ? 'No rentals of your products yet.' : 'No rental history yet. Browse our catalog to rent your first outfit!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.neutral100),
                        ),
                      ),
                    ),
                  )
                else
                  ...rentals.map((r) => _buildRentalCard(r, isSeller)),
                  ...rentals.map((r) {
                    final badgeColor = _statusColor(r.status);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OnfPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    r.itemName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondary0,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: badgeColor),
                                  ),
                                  child: Text(
                                    r.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: badgeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (r.startDate != null || r.endDate != null)
                              Text(
                                'Period: ${r.startDate ?? "-"} → ${r.endDate ?? "-"}'
                                '${r.rentalDays != null ? " (${r.rentalDays} days)" : ""}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.neutral100,
                                ),
                              ),
                            if (r.totalPrice != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Total: Rp ${r.totalPrice!.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondary300,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReport() {
    return FutureBuilder<SellerReport>(
      future: _reportFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.orange4),
            ),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is CartException && error.statusCode == 500
              ? 'Laporan toko sedang tidak tersedia. Riwayat rental tetap dapat digunakan.'
              : error is CartException
                  ? error.message
                  : error.toString();
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              message,
              style: const TextStyle(color: AppColors.orange1),
            ),
          );
        }
        return SellerReportSection(report: snapshot.data!);
      },
    );
  }

  Widget _buildRentalCard(RentalHistoryItem r, bool isSeller) {
    final color = _statusColor(r.status);
    final busy = _busyIds.contains(r.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OnfPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r.image.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 64,
                      height: 80,
                      child: Image.network(r.image, fit: BoxFit.cover),
                    ),
                  ),
                if (r.image.isNotEmpty) const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.productName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orange0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isSeller
                            ? 'Penyewa: ${r.renterName ?? '-'}'
                            : r.storeName,
                        style: const TextStyle(
                          color: AppColors.gray1,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    _statusLabel(r.status, isSeller),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${r.days} hari',
                  style: const TextStyle(color: AppColors.gray1, fontSize: 12),
                ),
                const SizedBox(width: 12),
                Text(
                  'Mulai ${_formatDate(r.rentalDate)}',
                  style: const TextStyle(color: AppColors.gray1, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  r.totalDisplay,
                  style: const TextStyle(
                    color: AppColors.orange0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (isSeller && r.status == 'pending') ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: _actionButton(
                  label: busy ? 'Memproses...' : 'Approve',
                  color: AppColors.orange4,
                  onPressed: busy ? null : () => _approveRental(r),
                ),
              ),
            ],
            if (r.status == 'approved') ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: _actionButton(
                  label: busy ? 'Memproses...' : 'Kembalikan produk',
                  color: AppColors.orange3,
                  onPressed: busy ? null : () => _returnRental(r),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.orange0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      child: Text(label),
    );
  }
}
