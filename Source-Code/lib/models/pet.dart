import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

enum PetSpecies { dog, cat }

enum PetGender { male, female, unknown }

/// Immutable profile model for a customer's pet with full serialization support.
class Pet extends Equatable {
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.ageLabel,
    required this.weightKg,
    this.gender = PetGender.male,
    required this.nextDueLabel,
    required this.accentColorHex,
    this.photoBase64,
    this.notes = '',
  });

  final String id;
  final String name;
  final PetSpecies species;
  final String breed;
  final String ageLabel;
  final double weightKg;
  final PetGender gender;
  final String nextDueLabel;
  final int accentColorHex;
  final String? photoBase64;
  final String notes;

  String get initials {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'P' : trimmed[0].toUpperCase();
  }

  String get speciesLabel => species == PetSpecies.dog ? 'Dog' : 'Cat';

  String get genderLabel => switch (gender) {
        PetGender.male => 'Male',
        PetGender.female => 'Female',
        PetGender.unknown => 'Other',
      };

  Uint8List? get photoBytes {
    if (photoBase64 == null || photoBase64!.isEmpty) return null;
    try {
      return base64Decode(photoBase64!);
    } catch (_) {
      return null;
    }
  }

  Pet copyWith({
    String? id,
    String? name,
    PetSpecies? species,
    String? breed,
    String? ageLabel,
    double? weightKg,
    PetGender? gender,
    String? nextDueLabel,
    int? accentColorHex,
    String? photoBase64,
    bool clearPhoto = false,
    String? notes,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      ageLabel: ageLabel ?? this.ageLabel,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      nextDueLabel: nextDueLabel ?? this.nextDueLabel,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species.name,
      'breed': breed,
      'ageLabel': ageLabel,
      'weightKg': weightKg,
      'gender': gender.name,
      'nextDueLabel': nextDueLabel,
      'accentColorHex': accentColorHex,
      'photoBase64': photoBase64,
      'notes': notes,
    };
  }

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      species: PetSpecies.values.firstWhere(
        (e) => e.name == json['species'],
        orElse: () => PetSpecies.dog,
      ),
      breed: json['breed'] as String? ?? '',
      ageLabel: json['ageLabel'] as String? ?? '1 yr',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 5.0,
      gender: PetGender.values.firstWhere(
        (e) => e.name == json['gender'],
        orElse: () => PetGender.unknown,
      ),
      nextDueLabel: json['nextDueLabel'] as String? ?? 'Ready for first groom',
      accentColorHex: (json['accentColorHex'] as num?)?.toInt() ?? 0xFFC28E36,
      photoBase64: json['photoBase64'] as String?,
      notes: json['notes'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        species,
        breed,
        ageLabel,
        weightKg,
        gender,
        nextDueLabel,
        accentColorHex,
        photoBase64,
        notes,
      ];
}
