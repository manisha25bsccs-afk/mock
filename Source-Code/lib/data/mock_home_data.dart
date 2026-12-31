import 'package:material_ui/material_ui.dart';

import '../models/grooming_models.dart';
import '../models/pet.dart';

/// Seeded mock data powering the GroomGo Home Dashboard.
abstract final class MockHomeData {
  static const List<Pet> pets = [
    Pet(
      id: 'pet-1',
      name: 'Milo',
      species: PetSpecies.dog,
      breed: 'Golden Retriever',
      ageLabel: '2 yrs',
      weightKg: 26.5,
      gender: PetGender.male,
      nextDueLabel: 'Bath due in 3 days',
      accentColorHex: 0xFFC28E36,
      notes: 'Loves warm water and gentle ear cleaning.',
      groomingPreferences: [
        'Feather trim',
        'Lukewarm bath',
        'De-shedding brush',
        'Paw balm finish',
      ],
      allergies: [
        'Heavy fragrance shampoo',
        'Sulfates',
      ],
      specialInstructions:
          'Slightly shy around high-velocity dryers — start on low heat and give a quick treat break before nail trimming.',
      groomingHistory: [
        GroomingHistoryEntry(
          id: 'gh-1',
          dateLabel: 'Dec 10, 2026',
          serviceName: 'Signature Full Groom',
          studioName: 'PawSpa Atelier · Indiranagar',
          stylistName: 'Rhea Nair',
          price: 1299,
          rating: 5.0,
          notes: 'Double-coat blowout completed cleanly; zero matting.',
        ),
        GroomingHistoryEntry(
          id: 'gh-2',
          dateLabel: 'Nov 14, 2026',
          serviceName: 'Bath & Brush',
          studioName: 'PawSpa Atelier · Indiranagar',
          stylistName: 'Karan Verma',
          price: 599,
          rating: 4.8,
          notes: 'Used mild aloe wash and trimmed paw pad fur.',
        ),
      ],
    ),
    Pet(
      id: 'pet-2',
      name: 'Luna',
      species: PetSpecies.cat,
      breed: 'Persian Cat',
      ageLabel: '1.5 yrs',
      weightKg: 4.2,
      gender: PetGender.female,
      nextDueLabel: 'Coat trim next week',
      accentColorHex: 0xFF2B5B84,
      notes: 'Sensitive skin — use hypoallergenic oatmeal shampoo.',
      groomingPreferences: [
        'Sanitary trim',
        'Quiet room',
        'Wide-tooth detangle',
      ],
      allergies: [
        'Tea tree oil',
        'Citrus scents',
      ],
      specialInstructions:
          'Keep carrier nearby during sessions. Avoid spraying mist near face; gently wipe around eyes with damp cotton pad.',
      groomingHistory: [
        GroomingHistoryEntry(
          id: 'gh-3',
          dateLabel: 'Dec 02, 2026',
          serviceName: 'Cat Coat Brush & Nail Trim',
          studioName: 'Velvet Paws · Koramangala',
          stylistName: 'Meera Iyer',
          price: 749,
          rating: 5.0,
          notes: 'Relaxed throughout; removed light tangles behind ears.',
        ),
      ],
    ),
    Pet(
      id: 'pet-3',
      name: 'Rocky',
      species: PetSpecies.dog,
      breed: 'Beagle',
      ageLabel: '3 yrs',
      weightKg: 11.8,
      gender: PetGender.male,
      nextDueLabel: 'All caught up',
      accentColorHex: 0xFF1E7E5A,
      notes: 'Short coat; prefers quiet drying.',
      groomingPreferences: [
        'Ear cleaning',
        'Short coat polish',
        'Nail buffing',
      ],
      allergies: [],
      specialInstructions:
          'Very food-motivated and loves belly rubs. Check ears carefully after bath to keep them completely dry.',
      groomingHistory: [
        GroomingHistoryEntry(
          id: 'gh-4',
          dateLabel: 'Dec 22, 2026',
          serviceName: 'Warm Oatmeal Bath & Brush',
          studioName: 'PawSpa Atelier · Indiranagar',
          stylistName: 'Karan Verma',
          price: 599,
          rating: 4.9,
          notes: 'Fresh coat and smooth rounded nails.',
        ),
      ],
    ),
  ];

  static const List<GroomingCategory> categories = [
    GroomingCategory(
      id: 'all',
      label: 'All',
      subtitle: 'Everything',
      startingPrice: 299,
      icon: Icons.grid_view_rounded,
    ),
    GroomingCategory(
      id: 'bath',
      label: 'Bath & Brush',
      subtitle: 'Warm wash & blowout',
      startingPrice: 499,
      icon: Icons.bathtub_outlined,
    ),
    GroomingCategory(
      id: 'full_groom',
      label: 'Full Groom',
      subtitle: 'Bath, cut & styling',
      startingPrice: 999,
      icon: Icons.content_cut_rounded,
    ),
    GroomingCategory(
      id: 'nails',
      label: 'Nail Trim',
      subtitle: 'Clip & paw balm',
      startingPrice: 299,
      icon: Icons.pets_rounded,
    ),
    GroomingCategory(
      id: 'spa',
      label: 'Spa & Coat',
      subtitle: 'De-shedding mask',
      startingPrice: 799,
      icon: Icons.spa_outlined,
    ),
    GroomingCategory(
      id: 'dental',
      label: 'Ear & Teeth',
      subtitle: 'Gentle hygiene care',
      startingPrice: 349,
      icon: Icons.clean_hands_outlined,
    ),
  ];

  static const List<PromoOffer> promos = [
    PromoOffer(
      id: 'promo-1',
      code: 'PAW20',
      badge: 'NEW MEMBER',
      title: '20% off first Full Groom',
      subtitle: 'Includes soothing bath, breed styling, nail trim & paw balm.',
      validUntil: 'Valid till Jan 31',
    ),
    PromoOffer(
      id: 'promo-2',
      code: 'GROOM10',
      badge: 'WEEKDAY DEAL',
      title: 'Flat 10% off Mon–Thu',
      subtitle: 'Save on every bath, brush, and de-shedding spa session.',
      validUntil: 'No min spend',
    ),
    PromoOffer(
      id: 'promo-3',
      code: 'SPA150',
      badge: 'LIMITED',
      title: '₹150 off Cat & Puppy Spa',
      subtitle: 'Hypoallergenic oatmeal soak crafted for sensitive coats.',
      validUntil: 'Limited slots',
    ),
  ];

  static const List<PetBooking> bookings = [
    PetBooking(
      id: 'bk-1',
      bookingCode: 'GG-4821',
      petName: 'Milo',
      petSpecies: PetSpecies.dog,
      serviceName: 'Signature Full Groom',
      categoryId: 'full_groom',
      studioName: 'PawSpa Atelier · Indiranagar',
      dateLabel: 'Tomorrow, Jan 1',
      timeSlot: '10:30 AM',
      durationMinutes: 75,
      price: 1299,
      status: BookingStatus.upcoming,
    ),
    PetBooking(
      id: 'bk-2',
      bookingCode: 'GG-4894',
      petName: 'Luna',
      petSpecies: PetSpecies.cat,
      serviceName: 'Gentle Coat Brush & Nail Trim',
      categoryId: 'nails',
      studioName: 'Velvet Paws · Koramangala',
      dateLabel: 'Sat, Jan 3',
      timeSlot: '04:00 PM',
      durationMinutes: 45,
      price: 749,
      status: BookingStatus.upcoming,
    ),
    PetBooking(
      id: 'bk-3',
      bookingCode: 'GG-4712',
      petName: 'Rocky',
      petSpecies: PetSpecies.dog,
      serviceName: 'Warm Oatmeal Bath & Brush',
      categoryId: 'bath',
      studioName: 'PawSpa Atelier · Indiranagar',
      dateLabel: 'Dec 22, 2026',
      timeSlot: '11:30 AM',
      durationMinutes: 50,
      price: 599,
      status: BookingStatus.completed,
    ),
  ];
}
