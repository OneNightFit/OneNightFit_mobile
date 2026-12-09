import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/cart/models/rental_history_model.dart';
import 'package:onenightfit_mobile/features/cart/services/rental_history_service.dart';
import 'package:onenightfit_mobile/features/cart/widgets/cart_widgets.dart';
import 'package:onenightfit_mobile/features/profile/models/shop_report_model.dart';
import 'package:onenightfit_mobile/features/profile/services/profile_service.dart';

class ShopReportScreen extends StatefulWidget {
  const ShopReportScreen({super.key});

  @override
  State<ShopReportScreen> createState() => _ShopReportScreenState();
}

class _ShopReportScreenState extends State<ShopReportScreen> {
  late Future<ShopReportResponse> _reportFuture;
  final RentalHistoryService _rentalService = RentalHistoryService();
  late Future<RentalHistoryResult> _rentalsFuture;
  final Set<int> _busyRentalIds = {};

  @override
  void initState() {
    super.initState();
    _reportFuture = ProfileService.getShopReport();
    _rentalsFuture = _rentalService.fetchRentals();
  }

  Future<void> _refresh() async {
    setState(() {
      _reportFuture = ProfileService.getShopReport();
      _rentalsFuture = _rentalService.fetchRentals();
    });
    await _reportFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop Report')),
      body: FutureBuilder<ShopReportResponse>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.secondary400),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error.toString(),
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

          final data = snapshot.data!;
          final report = data.report;
          final monthlyBars = (report['monthly_bars'] as List<dynamic>? ?? []);
          final topItems = (report['top_items'] as List<dynamic>? ?? []);
          return RefreshIndicator(
            color: AppColors.secondary400,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Text(
                      'Shop ',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    OnfGradientText(
                      'Report',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'A summary of how ${data.shopName.isNotEmpty ? data.shopName : "your shop"} is doing.',
                  style: const TextStyle(color: AppColors.neutral100, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Kartu Ringkasan Statistik Utama
                Row(
                  children: [
                    Expanded(
                      child: OnfPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Earnings',
                              style: TextStyle(
                                color: AppColors.secondary100,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${report['total_earnings_display'] ?? report['total_earnings'] ?? "Rp 0"}',
                              style: const TextStyle(
                                color: AppColors.secondary0,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OnfPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Rentals',
                              style: TextStyle(
                                color: AppColors.secondary100,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${report['total_rentals'] ?? 0}',
                              style: const TextStyle(
                                color: AppColors.secondary0,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Grafik Batang 6 Bulan Terakhir
                if (monthlyBars.isNotEmpty) ...[
                  OnfPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Earnings, last 6 months',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary100,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 150,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: monthlyBars.map((raw) {
                              final bar = raw as Map<String, dynamic>;
                              final percent =
                                  (bar['percent'] as num?)?.toDouble() ?? 0.0;
                              final factor = (percent / 100).clamp(0.05, 1.0);
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${bar['amount_display'] ?? ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.neutral100,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        height: 95 * factor,
                                        decoration: BoxDecoration(
                                          gradient: AppColors.buttonGradient,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${bar['label'] ?? ''}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.secondary100,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Most Rented Items
                OnfPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Most rented items',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary100,
                        ),
                      ),
                      const Divider(color: AppColors.primary700),
                      if (topItems.isEmpty)
                        const Text(
                          'No rentals yet.',
                          style: TextStyle(color: AppColors.neutral400),
                        )
                      else
                        ...topItems.map((raw) {
                          final item = raw as Map<String, dynamic>;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item['name'] ?? '-'}',
                                    style: const TextStyle(
                                      color: AppColors.secondary0,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${item['rentals'] ?? 0}x',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.secondary300,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _buildRecentRentals(),
                // Recent Rentals
                OnfPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent rentals',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary100,
                        ),
                      ),
                      const Divider(color: AppColors.primary700),
                      if (recentRentals.isEmpty)
                        const Text(
                          'No rentals yet.',
                          style: TextStyle(color: AppColors.neutral400),
                        )
                      else
                        ...recentRentals.map((raw) {
                          final r = raw as Map<String, dynamic>;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${r['item'] ?? '-'}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.secondary0,
                                        ),
                                      ),
                                      Text(
                                        '${r['renter'] ?? '-'}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.neutral400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${r['status'] ?? ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.secondary300,
                                      ),
                                    ),
                                    Text(
                                      '${r['amount_display'] ?? ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.neutral100,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentRentals() {
    return FutureBuilder<RentalHistoryResult>(
      future: _rentalsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const OnfPanel(
            child: Center(
              child: CircularProgressIndicator(color: AppColors.orange4),
            ),
          );
        }
        if (snapshot.hasError) {
          return OnfPanel(
            child: Text(
              'Gagal memuat rental: ${snapshot.error}',
              style: const TextStyle(color: AppColors.orange1),
            ),
          );
        }

        final rentals = snapshot.data?.rentals ?? const <RentalHistoryItem>[];
        return OnfPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recent rentals',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orange1,
                ),
              ),
              const Divider(color: AppColors.purple7),
              if (rentals.isEmpty)
                const Text(
                  'No rentals yet.',
                  style: TextStyle(color: AppColors.gray4),
                )
              else
                ...rentals.map(_rentalRow),
            ],
          ),
        );
      },
    );
  }

  Widget _rentalRow(RentalHistoryItem rental) {
    final busy = _busyRentalIds.contains(rental.id);
    final isPending = rental.status == 'pending';
    final status = rental.status == 'approved' ? 'Active' : rental.status;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rental.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.orange0,
                  ),
                ),
                Text(
                  rental.storeName,
                  style: const TextStyle(fontSize: 12, color: AppColors.gray4),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isPending) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.purple1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'Pending',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ] else
                Text(
                  status,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.orange3,
                  ),
                ),
              Text(
                rental.totalDisplay,
                style: const TextStyle(fontSize: 12, color: AppColors.gray1),
              ),
              if (isPending) ...[
                const SizedBox(height: 8),
                CartGradientButton(
                  label: busy ? 'Approving...' : 'Approve',
                  onPressed: busy ? null : () => _approveRental(rental),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _approveRental(RentalHistoryItem rental) async {
    if (_busyRentalIds.contains(rental.id)) return;
    setState(() => _busyRentalIds.add(rental.id));
    try {
      await _rentalService.approveRental(rental.id);
      if (!mounted) return;
      _showMessage('${rental.productName} approved.');
      setState(() {
        _busyRentalIds.remove(rental.id);
        _rentalsFuture = _rentalService.fetchRentals();
        _reportFuture = ProfileService.getShopReport();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _busyRentalIds.remove(rental.id));
      _showMessage('Approval failed: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
