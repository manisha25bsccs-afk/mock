import 'package:equatable/equatable.dart';

/// Saved service address for GroomGo home grooming appointments.
class SavedAddress extends Equatable {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.street,
    this.landmark = '',
    required this.city,
    required this.pincode,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String street;
  final String landmark;
  final String city;
  final String pincode;
  final bool isDefault;

  String get formatted => [
        street.trim(),
        if (landmark.trim().isNotEmpty) landmark.trim(),
        '${city.trim()} - ${pincode.trim()}',
      ].join(', ');

  SavedAddress copyWith({
    String? id,
    String? label,
    String? street,
    String? landmark,
    String? city,
    String? pincode,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'street': street,
      'landmark': landmark,
      'city': city,
      'pincode': pincode,
      'isDefault': isDefault,
    };
  }

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? 'Home',
      street: json['street'] as String? ?? '',
      landmark: json['landmark'] as String? ?? '',
      city: json['city'] as String? ?? 'Bengaluru',
      pincode: json['pincode'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        label,
        street,
        landmark,
        city,
        pincode,
        isDefault,
      ];
}
