import '../models/groomer.dart';

/// Clearly labeled sample/demo groomer profiles for GroomGo MVP.
///
/// All names, ratings, photos, phone numbers (`+91 90000 000XX`), and email
/// addresses (`*.sample@groomgo.example`) are fictional sample data.
abstract final class MockGroomersData {
  static const String sampleDisclaimer =
      'Sample Data — Names, photos, ratings, and contact details shown below are fictional demo profiles.';

  static const List<Groomer> sampleGroomers = [
    Groomer(
      id: 'gr-1',
      name: 'Rhea Nair',
      role: 'Lead Pet Stylist',
      experienceYears: 7,
      rating: 4.9,
      reviewCount: 214,
      completedGrooms: 1480,
      phone: '+91 90000 00011',
      email: 'rhea.nair.sample@groomgo.example',
      location: 'Indiranagar, Bengaluru',
      availabilityLabel: 'Available today · 10:30 AM – 6:30 PM',
      bio:
          'Breed-standard scissoring specialist focused on calm handling for golden retrievers, poodles, and shy first-time puppies.',
      specialties: ['Full Grooming', 'Breed Styling', 'De-shedding', 'Puppies'],
      certifications: ['Certified Master Groomer (Sample)', 'Pet First Aid'],
      accentColorHex: 0xFFC28E36,
      photoAsset: 'assets/images/groomer_rhea.jpg',
      isAvailableToday: true,
      isSampleData: true,
    ),
    Groomer(
      id: 'gr-2',
      name: 'Karan Verma',
      role: 'Senior Canine Groomer',
      experienceYears: 5,
      rating: 4.8,
      reviewCount: 162,
      completedGrooms: 960,
      phone: '+91 90000 00022',
      email: 'karan.verma.sample@groomgo.example',
      location: 'Koramangala, Bengaluru',
      availabilityLabel: 'Available today · 9:30 AM – 5:30 PM',
      bio:
          'Experienced in double-coat blowouts, tick & flea therapeutic baths, and stress-free nail buffing for active dogs.',
      specialties: ['Basic Bath', 'Tick Treatment', 'Nail Care', 'Home Van'],
      certifications: ['Canine Skin & Coat Care (Sample)', 'Safe Handling'],
      accentColorHex: 0xFF2B5B84,
      photoAsset: 'assets/images/groomer_karan.jpg',
      isAvailableToday: true,
      isSampleData: true,
    ),
    Groomer(
      id: 'gr-3',
      name: 'Meera Iyer',
      role: 'Feline & Sensitive Skin Specialist',
      experienceYears: 6,
      rating: 4.9,
      reviewCount: 138,
      completedGrooms: 820,
      phone: '+91 90000 00033',
      email: 'meera.iyer.sample@groomgo.example',
      location: 'HSR Layout, Bengaluru',
      availabilityLabel: 'Next slot tomorrow · 11:00 AM',
      bio:
          'Quiet-room cat groomer specializing in long-coat Persian detangling, hypoallergenic oatmeal soaks, and gentle eye/ear care.',
      specialties: ['Cat Grooming', 'Premium Spa', 'Sensitive Skin', 'De-matting'],
      certifications: ['Feline Low-Stress Handling (Sample)', 'Spa Therapy'],
      accentColorHex: 0xFF6B4E71,
      photoAsset: 'assets/images/groomer_meera.jpg',
      isAvailableToday: false,
      isSampleData: true,
    ),
    Groomer(
      id: 'gr-4',
      name: 'Arjun Menon',
      role: 'Mobile Grooming Specialist',
      experienceYears: 4,
      rating: 4.7,
      reviewCount: 95,
      completedGrooms: 540,
      phone: '+91 90000 00044',
      email: 'arjun.menon.sample@groomgo.example',
      location: 'Whitefield, Bengaluru',
      availabilityLabel: 'Available today · 12:00 PM – 7:00 PM',
      bio:
          'Dedicated home-van groomer known for hygienic setups, punctual doorstep visits, and patient nail trims for nervous pets.',
      specialties: ['Home Service', 'Nail Care', 'Basic Bath', 'Ear Hygiene'],
      certifications: ['Mobile Van Hygiene Certified (Sample)'],
      accentColorHex: 0xFF1E7E5A,
      photoAsset: 'assets/images/groomer_arjun.jpg',
      isAvailableToday: true,
      isSampleData: true,
    ),
  ];

  static Groomer? byId(String id) {
    for (final groomer in sampleGroomers) {
      if (groomer.id == id) return groomer;
    }
    return null;
  }
}
