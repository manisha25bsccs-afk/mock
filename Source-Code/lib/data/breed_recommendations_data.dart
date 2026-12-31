import '../models/pet.dart';
import '../models/recurring_schedule.dart';

/// Curated breed-based grooming cadence & package recommendations.
abstract final class BreedRecommendationsData {
  static const Map<String, BreedRecommendation> _byBreed = {
    'golden retriever': BreedRecommendation(
      breed: 'Golden Retriever',
      species: PetSpecies.dog,
      coatType: 'Long Double Coat',
      recommendedPackageId: 'full_grooming',
      recommendedPackageName: 'Full Grooming',
      recommendedFrequency: GroomingFrequency.every6Weeks,
      rationale:
          'Dense double coats trap loose undercoat and moisture. Regular full grooms prevent matting and keep feathers neat.',
    ),
    'labrador retriever': BreedRecommendation(
      breed: 'Labrador Retriever',
      species: PetSpecies.dog,
      coatType: 'Short Dense Coat',
      recommendedPackageId: 'basic_bath',
      recommendedPackageName: 'Basic Bath',
      recommendedFrequency: GroomingFrequency.every4Weeks,
      rationale:
          'Monthly bath & de-shedding keeps natural coat oils balanced and reduces shedding indoors.',
    ),
    'beagle': BreedRecommendation(
      breed: 'Beagle',
      species: PetSpecies.dog,
      coatType: 'Short Smooth Coat',
      recommendedPackageId: 'basic_bath',
      recommendedPackageName: 'Basic Bath',
      recommendedFrequency: GroomingFrequency.every4Weeks,
      rationale:
          'Short coats stay clean with monthly washes, careful floppy-ear drying, and nail care every few weeks.',
    ),
    'shih tzu': BreedRecommendation(
      breed: 'Shih Tzu',
      species: PetSpecies.dog,
      coatType: 'Silky Long Coat',
      recommendedPackageId: 'full_grooming',
      recommendedPackageName: 'Full Grooming',
      recommendedFrequency: GroomingFrequency.every4Weeks,
      rationale:
          'Fast-growing facial and eye fur needs monthly trims, sanitary tidy-ups, and gentle detangling.',
    ),
    'poodle': BreedRecommendation(
      breed: 'Poodle',
      species: PetSpecies.dog,
      coatType: 'Curly Dense Coat',
      recommendedPackageId: 'full_grooming',
      recommendedPackageName: 'Full Grooming',
      recommendedFrequency: GroomingFrequency.every4Weeks,
      rationale:
          'Continuously growing curls require structured monthly haircuts and ear hygiene.',
    ),
    'german shepherd': BreedRecommendation(
      breed: 'German Shepherd',
      species: PetSpecies.dog,
      coatType: 'Thick Double Coat',
      recommendedPackageId: 'premium_spa',
      recommendedPackageName: 'Premium Spa',
      recommendedFrequency: GroomingFrequency.every6Weeks,
      rationale:
          'Undercoat de-shedding therapy keeps thick seasonal fur breathable and comfortable.',
    ),
    'pomeranian': BreedRecommendation(
      breed: 'Pomeranian',
      species: PetSpecies.dog,
      coatType: 'Fluffy Double Coat',
      recommendedPackageId: 'full_grooming',
      recommendedPackageName: 'Full Grooming',
      recommendedFrequency: GroomingFrequency.every6Weeks,
      rationale:
          'Regular shaping and thorough blowouts preserve volume without stripping undercoat.',
    ),
    'persian cat': BreedRecommendation(
      breed: 'Persian Cat',
      species: PetSpecies.cat,
      coatType: 'Long Plush Coat',
      recommendedPackageId: 'premium_spa',
      recommendedPackageName: 'Premium Spa',
      recommendedFrequency: GroomingFrequency.every4Weeks,
      rationale:
          'Long Persian fur tangles quickly; monthly gentle detangling, eye care, and oatmeal soak prevent mats.',
    ),
    'maine coon': BreedRecommendation(
      breed: 'Maine Coon',
      species: PetSpecies.cat,
      coatType: 'Heavy Semi-Long Coat',
      recommendedPackageId: 'full_grooming',
      recommendedPackageName: 'Full Grooming',
      recommendedFrequency: GroomingFrequency.every6Weeks,
      rationale:
          'Scheduled de-shedding keeps heavy tufted coats light, hygienic, and knot-free.',
    ),
    'ragdoll': BreedRecommendation(
      breed: 'Ragdoll',
      species: PetSpecies.cat,
      coatType: 'Silky Medium-Long Coat',
      recommendedPackageId: 'basic_bath',
      recommendedPackageName: 'Basic Bath',
      recommendedFrequency: GroomingFrequency.every6Weeks,
      rationale:
          'Gentle brush-outs and sanitary tidy-ups keep plush coats silky.',
    ),
  };

  /// Returns a tailored breed recommendation, falling back gracefully by species.
  static BreedRecommendation forPet(Pet pet) {
    final key = pet.breed.trim().toLowerCase();
    final exact = _byBreed[key];
    if (exact != null) return exact;

    if (pet.species == PetSpecies.cat) {
      return BreedRecommendation(
        breed: pet.breed,
        species: PetSpecies.cat,
        coatType: 'Feline Coat',
        recommendedPackageId: 'basic_bath',
        recommendedPackageName: 'Basic Bath',
        recommendedFrequency: GroomingFrequency.every6Weeks,
        rationale:
            'Low-stress periodic brushing, nail trim, and coat refresh keep indoor cats clean and comfortable.',
      );
    }

    return BreedRecommendation(
      breed: pet.breed,
      species: PetSpecies.dog,
      coatType: 'Canine Coat',
      recommendedPackageId: 'full_grooming',
      recommendedPackageName: 'Full Grooming',
      recommendedFrequency: GroomingFrequency.every6Weeks,
      rationale:
          'Balanced 6-week grooming keeps skin healthy, nails rounded, and ears clean year-round.',
    );
  }
}
