String _str(Object? value) => value?.toString() ?? '';

int _int(Object? value) => value is num ? value.toInt() : 0;

class RentalHistoryItem {
  const RentalHistoryItem({
    required this.id,
    required this.status,
    required this.productName,
    required this.image,
    required this.storeName,
    required this.days,
    required this.total,
    required this.totalDisplay,
    required this.rentalDate,
    this.renterName,
  });

  final int id;
  final String status;
  final String productName;
  final String image;
  final String storeName;
  final int days;
  final int total;
  final String totalDisplay;
  final String rentalDate;

  /// Hanya terisi untuk seller (nama penyewa).
  final String? renterName;

  factory RentalHistoryItem.fromJson(Map<String, dynamic> json) {
    final renter = json['renter_name'];
    return RentalHistoryItem(
      id: _int(json['id']),
      status: _str(json['status']),
      productName: _str(json['product_name']),
      image: _str(json['image']),
      storeName: _str(json['store_name']),
      days: _int(json['days']),
      total: _int(json['total']),
      totalDisplay: _str(json['total_display']),
      rentalDate: _str(json['rental_date']),
      renterName: renter == null ? null : _str(renter),
    );
  }
}

class RentalHistoryResult {
  const RentalHistoryResult({required this.role, required this.rentals});

  final String role;
  final List<RentalHistoryItem> rentals;

  bool get isSeller => role == 'seller';

  factory RentalHistoryResult.fromJson(Map<String, dynamic> json) {
    final raw = (json['rentals'] as List?) ?? const [];
    return RentalHistoryResult(
      role: _str(json['role']),
      rentals: raw
          .map((e) => RentalHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}