import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/cart/models/seller_report_model.dart';

class SellerReportSection extends StatelessWidget {
  const SellerReportSection({super.key, required this.report});

  final SellerReport report;

  static const double _maxBarHeight = 80;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OnfPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Earnings',
                style: TextStyle(color: AppColors.neutral300, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                report.totalEarningsDisplay,
                style: const TextStyle(
                  color: AppColors.secondary0,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _stat('Produk', report.productsListed),
                  _stat('Disewa aktif', report.activeRentals),
                  _stat('Total sewa', report.totalRentals),
                ],
              ),
              if (report.monthlyBars.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: _maxBarHeight + 40,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: report.monthlyBars.map(_bar).toList(),
                  ),
                ),
              ],
              if (report.topItems.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Item terlaris',
                  style: TextStyle(color: AppColors.neutral300, fontSize: 12),
                ),
                const SizedBox(height: 6),
                ...report.topItems.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.secondary0),
                          ),
                        ),
                        Text(
                          '${t.rentals}x',
                          style: const TextStyle(color: AppColors.neutral300),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _stat(String label, int value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: const TextStyle(
              color: AppColors.secondary0,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.neutral300, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _bar(MonthlyBar bar) {
    final height = (bar.percent.clamp(0, 100) / 100) * _maxBarHeight;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              bar.amountDisplay,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.neutral300, fontSize: 9),
            ),
            const SizedBox(height: 4),
            Container(
              height: height < 4 ? 4 : height,
              decoration: BoxDecoration(
                color: AppColors.secondary300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bar.label,
              style: const TextStyle(color: AppColors.neutral300, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
