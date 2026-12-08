import 'package:json_annotation/json_annotation.dart';

part 'rental_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RentalItemDetail {
  const RentalItemDetail({
    required this.id,
    required this.name,
    this.image,
  });

  final int id;
  final String name;
  final String? image;

  factory RentalItemDetail.fromJson(Map<String, dynamic> json) =>
      _$RentalItemDetailFromJson(json);

  Map<String, dynamic> toJson() => _$RentalItemDetailToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class RentalRecord {
  const RentalRecord({
    required this.id,
    this.status = 'pending',
    this.startDate,
    this.endDate,
    this.rentalDays,
    this.totalPrice,
    this.createdAt,
    this.productDetail,
    this.outfitDetail,
    this.itemDetail,
  });

  final int id;

  @JsonKey(defaultValue: 'pending')
  final String status;

  final String? startDate;
  final String? endDate;
  final int? rentalDays;
  final double? totalPrice;
  final String? createdAt;

  final RentalItemDetail? productDetail;
  final RentalItemDetail? outfitDetail;
  final RentalItemDetail? itemDetail;

  /// Mengambil detail item mana pun yang terisi dari relasi model backend
  RentalItemDetail? get activeItem =>
      productDetail ?? outfitDetail ?? itemDetail;

  String get itemName => activeItem?.name ?? 'Item Sewa #$id';

  String? get itemImage => activeItem?.image;

  factory RentalRecord.fromJson(Map<String, dynamic> json) =>
      _$RentalRecordFromJson(json);

  Map<String, dynamic> toJson() => _$RentalRecordToJson(this);
}