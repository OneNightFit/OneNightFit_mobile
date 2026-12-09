String _s(Object? value) => value?.toString() ?? '';

int _i(Object? value) => value is num ? value.toInt() : 0;

class MonthlyBar {
  const MonthlyBar({
    required this.label,
    required this.amount,
    required this.amountDisplay,
    required this.percent,
  });

  final String label;
  final int amount;
  final String amountDisplay;
  final int percent;

  factory MonthlyBar.fromJson(Map<String, dynamic> json) {
    return MonthlyBar(
      label: _s(json['label']),
      amount: _i(json['amount']),
      amountDisplay: _s(json['amount_display']),
      percent: _i(json['percent']),
    );
  }
}

class TopItem {
  const TopItem({required this.name, required this.rentals});

  final String name;
  final int rentals;

  factory TopItem.fromJson(Map<String, dynamic> json) {
    return TopItem(name: _s(json['name']), rentals: _i(json['rentals']));
  }
}

class SellerReport {
  const SellerReport({
    required this.productsListed,
    required this.activeRentals,
    required this.totalRentals,
    required this.totalEarnings,
    required this.totalEarningsDisplay,
    required this.monthlyBars,
    required this.topItems,
  });

  final int productsListed;
  final int activeRentals;
  final int totalRentals;
  final int totalEarnings;
  final String totalEarningsDisplay;
  final List<MonthlyBar> monthlyBars;
  final List<TopItem> topItems;

  factory SellerReport.fromJson(Map<String, dynamic> json) {
    final bars = (json['monthly_bars'] as List?) ?? const [];
    final tops = (json['top_items'] as List?) ?? const [];
    return SellerReport(
      productsListed: _i(json['products_listed']),
      activeRentals: _i(json['active_rentals']),
      totalRentals: _i(json['total_rentals']),
      totalEarnings: _i(json['total_earnings']),
      totalEarningsDisplay: _s(json['total_earnings_display']),
      monthlyBars: bars
          .map((e) => MonthlyBar.fromJson(e as Map<String, dynamic>))
          .toList(),
      topItems: tops
          .map((e) => TopItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}