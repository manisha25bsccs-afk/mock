import 'package:equatable/equatable.dart';

enum PetSpecies { dog, cat }

/// Immutable profile model for a customer's pet.
class Pet extends Equatable {
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.ageLabel,
    required this.weightKg,
    required this.nextDueLabel,
    required this.accentColorHex,
  });

  final String id;
  final String name;
  final PetSpecies species;
  final String breed;
  final String ageLabel;
  final double weightKg;
  final String nextDueLabel;
  final int accentColorHex;

  String get initials {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'P' : trimmed[0].toUpperCase();
  }

  String get speciesLabel => species == PetSpecies.dog ? 'Dog' : 'Cat';

  Pet copyWith({
    String? id,
    String? name,
    PetSpecies? species,
    String? breed,
    String? ageLabel,
    double? weightKg,
    String? nextDueLabel,
    int? accentColorHex,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      ageLabel: ageLabel ?? this.ageLabel,
      weightKg: weightKg ?? this.weightKg,
      nextDueLabel: nextDueLabel ?? this.nextDueLabel,
      accentColorHex: accentColorHex ?? this.accentColorHex,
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
        nextDueLabel,
        accentColorHex,
      ];
}
