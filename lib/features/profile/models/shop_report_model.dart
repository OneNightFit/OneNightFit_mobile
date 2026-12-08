import 'package:json_annotation/json_annotation.dart';

part 'shop_report_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ShopReportResponse {
  const ShopReportResponse({
    required this.status,
    this.shopName = '',
    this.report = const <String, dynamic>{},
  });

  final bool status;

  @JsonKey(defaultValue: '')
  final String shopName;

  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> report;

  factory ShopReportResponse.fromJson(Map<String, dynamic> json) =>
      _$ShopReportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ShopReportResponseToJson(this);
}