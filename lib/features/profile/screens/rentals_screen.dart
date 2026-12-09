import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/profile/models/rental_model.dart';
import 'package:onenightfit_mobile/features/profile/services/profile_service.dart';

class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  late Future<List<RentalRecord>> _rentalsFuture;

  @override
  void initState() {
    super.initState();
    _rentalsFuture = ProfileService.getRentals();
  }

  Future<void> _refresh() async {
    setState(() {
      _rentalsFuture = ProfileService.getRentals();
    });
    await _rentalsFuture;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'approved':
        return AppColors.secondary400;
      case 'returned':
      case 'completed':
        return AppColors.primary100;
      case 'cancelled':
      case 'rejected':
        return Colors.redAccent;
      default:
        return AppColors.secondary300;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rentals')),
      body: FutureBuilder<List<RentalRecord>>(
        future: _rentalsFuture,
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

          final rentals = snapshot.data ?? [];
          return RefreshIndicator(
            color: AppColors.secondary400,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Text(
                      'Your ',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    OnfGradientText(
                      'Rentals',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (rentals.isEmpty)
                  const OnfPanel(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No rental history yet. Browse our catalog to rent your first outfit!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.neutral100),
                        ),
                      ),
                    ),
                  )
                else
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
}