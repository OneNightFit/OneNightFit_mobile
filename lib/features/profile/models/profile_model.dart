import 'package:json_annotation/json_annotation.dart';

part 'profile_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserProfile {
  const UserProfile({
    required this.username,
    this.email = '',
    this.firstName = '',
    this.lastName = '',
    this.role = 'buyer',
    this.bio = '',
    this.phoneNumber = '',
    this.address = '',
    this.city = '',
    this.clothingSize = '',
    this.heightCm,
    this.chestCm,
    this.waistCm,
    this.favoriteStyle = '',
    this.favoriteStyles = const [],
    this.shopName = '',
    this.shopDescription = '',
    this.avatarUrl,
    this.isBuyer = true,
    this.isSeller = false,
  });

  final String username;

  @JsonKey(defaultValue: '')
  final String email;

  @JsonKey(defaultValue: '')
  final String firstName;

  @JsonKey(defaultValue: '')
  final String lastName;

  @JsonKey(defaultValue: 'buyer')
  final String role;

  @JsonKey(defaultValue: '')
  final String bio;

  @JsonKey(defaultValue: '')
  final String phoneNumber;

  @JsonKey(defaultValue: '')
  final String address;

  @JsonKey(defaultValue: '')
  final String city;

  @JsonKey(defaultValue: '')
  final String clothingSize;

  final int? heightCm;
  final int? chestCm;
  final int? waistCm;

  @JsonKey(defaultValue: '')
  final String favoriteStyle;

  @JsonKey(defaultValue: <String>[])
  final List<String> favoriteStyles;

  @JsonKey(defaultValue: '')
  final String shopName;

  @JsonKey(defaultValue: '')
  final String shopDescription;

  final String? avatarUrl;

  @JsonKey(defaultValue: true)
  final bool isBuyer;

  @JsonKey(defaultValue: false)
  final bool isSeller;

  String get displayName {
    final full = '$firstName $lastName'.trim();
    return full.isNotEmpty ? full : username;
  }

  String get initials {
    final parts = displayName.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  List<String> get resolvedStyles {
    if (favoriteStyles.isNotEmpty) return favoriteStyles;
    if (favoriteStyle.trim().isNotEmpty) {
      return favoriteStyle.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}