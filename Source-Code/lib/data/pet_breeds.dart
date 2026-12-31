import '../models/pet.dart';

/// Curated dog & cat breed lists and avatar accent colors for GroomGo.
abstract final class PetCatalog {
  static const List<String> dogBreeds = [
    'Golden Retriever',
    'Labrador Retriever',
    'Beagle',
    'Shih Tzu',
    'Pug',
    'German Shepherd',
    'Pomeranian',
    'Poodle',
    'Cocker Spaniel',
    'Siberian Husky',
    'Dachshund',
    'Indie / Mixed',
    'Other',
  ];

  static const List<String> catBreeds = [
    'Persian Cat',
    'Siamese',
    'British Shorthair',
    'Maine Coon',
    'Ragdoll',
    'Bengal',
    'Scottish Fold',
    'Indian Domestic',
    'Other',
  ];

  static const List<int> accentColors = [
    0xFFC28E36, // Brass Gold
    0xFF2B5B84, // Slate Blue
    0xFF1E7E5A, // Emerald
    0xFF8C4A32, // Terracotta
    0xFF6B4E71, // Plum
  ];

  static List<String> breedsFor(PetSpecies species) =>
      species == PetSpecies.dog ? dogBreeds : catBreeds;
}
