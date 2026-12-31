import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import 'pet.dart';

/// Pet size tier used for dynamic configurable grooming package pricing.
enum PetSize {
  small('Small', 'Up to 10 kg', 0),
  medium('Medium', '10–22 kg', 200),
  large('Large', '22+ kg', 400);

  const PetSize(this.label, this.rangeLabel, this.surcharge);

  final String label;
  final String rangeLabel;
  final double surcharge;
}

/// Immutable grooming package model with configurable pricing & full details.
class GroomingPackage extends Equatable {
  const GroomingPackage({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.durationMinutes,
    required this.basePrice,
    required this.includedServices,
    required this.recommendedFor,
    required this.supportedSpecies,
    required this.iconKey,
    this.isPopular = false,
    this.coatNote = '',
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final int durationMinutes;
  final double basePrice;
  final List<String> includedServices;
  final List<String> recommendedFor;
  final List<PetSpecies> supportedSpecies;
  final String iconKey;
  final bool isPopular;
  final String coatNote;

  IconData get icon => switch (iconKey) {
        'bath' => Icons.bathtub_outlined,
        'full_grooming' => Icons.content_cut_rounded,
        'nail_care' => Icons.pets_rounded,
        'tick_treatment' => Icons.shield_outlined,
        'premium_spa' => Icons.spa_outlined,
        _ => Icons.auto_awesome_outlined,
      };

  /// Computes the final package price for a given pet size tier.
  double priceForSize(PetSize size) => basePrice + size.surcharge;

  bool supportsSpecies(PetSpecies species) => supportedSpecies.contains(species);

  GroomingPackage copyWith({
    String? id,
    String? name,
    String? tagline,
    String? description,
    int? durationMinutes,
    double? basePrice,
    List<String>? includedServices,
    List<String>? recommendedFor,
    List<PetSpecies>? supportedSpecies,
    String? iconKey,
    bool? isPopular,
    String? coatNote,
  }) {
    return GroomingPackage(
      id: id ?? this.id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      basePrice: basePrice ?? this.basePrice,
      includedServices: includedServices ?? this.includedServices,
      recommendedFor: recommendedFor ?? this.recommendedFor,
      supportedSpecies: supportedSpecies ?? this.supportedSpecies,
      iconKey: iconKey ?? this.iconKey,
      isPopular: isPopular ?? this.isPopular,
      coatNote: coatNote ?? this.coatNote,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tagline': tagline,
      'description': description,
      'durationMinutes': durationMinutes,
      'basePrice': basePrice,
      'includedServices': includedServices,
      'recommendedFor': recommendedFor,
      'supportedSpecies': supportedSpecies.map((e) => e.name).toList(),
      'iconKey': iconKey,
      'isPopular': isPopular,
      'coatNote': coatNote,
    };
  }

  factory GroomingPackage.fromJson(Map<String, dynamic> json) {
    final rawServices = json['includedServices'];
    final rawRecs = json['recommendedFor'];
    final rawSpecies = json['supportedSpecies'];

    return GroomingPackage(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      tagline: json['tagline'] as String? ?? '',
      description: json['description'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 45,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 499,
      includedServices: rawServices is List
          ? rawServices.whereType<String>().toList()
          : const [],
      recommendedFor:
          rawRecs is List ? rawRecs.whereType<String>().toList() : const [],
      supportedSpecies: rawSpecies is List
          ? rawSpecies
              .whereType<String>()
              .map(
                (s) => PetSpecies.values.firstWhere(
                  (e) => e.name == s,
                  orElse: () => PetSpecies.dog,
                ),
              )
              .toList()
          : const [PetSpecies.dog, PetSpecies.cat],
      iconKey: json['iconKey'] as String? ?? 'bath',
      isPopular: json['isPopular'] as bool? ?? false,
      coatNote: json['coatNote'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        tagline,
        description,
        durationMinutes,
        basePrice,
        includedServices,
        recommendedFor,
        supportedSpecies,
        iconKey,
        isPopular,
        coatNote,
      ];
}
