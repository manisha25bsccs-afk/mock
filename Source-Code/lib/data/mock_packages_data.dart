import '../models/grooming_package.dart';
import '../models/pet.dart';

/// Default GroomGo service packages with configurable base prices.
abstract final class MockPackagesData {
  static const List<GroomingPackage> defaults = [
    GroomingPackage(
      id: 'basic_bath',
      name: 'Basic Bath',
      tagline: 'Warm wash, gentle blow-dry & brush out',
      description:
          'A refreshing hygiene wash tailored to your pet’s coat type using pH-balanced, sulfate-free shampoo. Ideal between full trims to keep coats soft, clean, and odor-free.',
      durationMinutes: 40,
      basePrice: 499,
      iconKey: 'bath',
      isPopular: false,
      supportedSpecies: [PetSpecies.dog, PetSpecies.cat],
      recommendedFor: ['Dogs & Cats', 'Short Coats', 'Bi-weekly Care'],
      includedServices: [
        'Temperature-controlled bath with mild shampoo',
        'Conditioning rinse & tangle check',
        'Low-noise towel & blow dry',
        'Full brush-out & coat refresh mist',
        'Quick ear wipe & tear-stain clean',
      ],
      coatNote: 'Hypoallergenic oatmeal cleanser available at no extra cost.',
    ),
    GroomingPackage(
      id: 'full_grooming',
      name: 'Full Grooming',
      tagline: 'Complete bath, breed haircut, hygiene & nail trim',
      description:
          'Our signature head-to-paw makeover combining a deep cleansing bath, custom breed-standard styling or scissor trim, sanitary tidy-up, ear cleaning, and nail clipping.',
      durationMinutes: 75,
      basePrice: 1199,
      iconKey: 'full_grooming',
      isPopular: true,
      supportedSpecies: [PetSpecies.dog, PetSpecies.cat],
      recommendedFor: ['Dogs & Cats', 'Long & Double Coats', 'Monthly Reset'],
      includedServices: [
        'Double cleanse warm bath & coat conditioning',
        'Breed-specific haircut & face/paw shaping',
        'Sanitary & paw-pad fur trim',
        'Nail clipping & smooth rounding',
        'Gentle ear cleaning & teeth wipe',
        'Finishing botanical balm & bow/bandana',
      ],
      coatNote: 'Heavy matting may require extra detangling time.',
    ),
    GroomingPackage(
      id: 'nail_care',
      name: 'Nail Care',
      tagline: 'Precision clip, smooth buffing & paw pad balm',
      description:
          'Quick, low-stress paw maintenance designed to keep nails at a healthy length, prevent splitting or snagging, and moisturize dry paw pads.',
      durationMinutes: 25,
      basePrice: 299,
      iconKey: 'nail_care',
      isPopular: false,
      supportedSpecies: [PetSpecies.dog, PetSpecies.cat],
      recommendedFor: ['Dogs & Cats', 'Indoor Pets', 'Express Visit'],
      includedServices: [
        'Safe stress-free nail clipping',
        'Quiet diamond-bit smoothing & buffing',
        'Paw-pad fur tidy-up',
        'Warm cloth paw wipe',
        'Nourishing shea & beeswax paw balm massage',
      ],
      coatNote: 'Ideal every 3–4 weeks for indoor flooring grip.',
    ),
    GroomingPackage(
      id: 'tick_treatment',
      name: 'Tick Treatment',
      tagline: 'Vet-safe medicated soak & thorough parasite check',
      description:
          'Targeted anti-tick and flea cleansing session using gentle, vet-recommended neem and botanical actives, followed by a careful full-body comb inspection and soothing skin rinse.',
      durationMinutes: 55,
      basePrice: 899,
      iconKey: 'tick_treatment',
      isPopular: false,
      supportedSpecies: [PetSpecies.dog],
      recommendedFor: ['Dogs', 'Outdoor Active', 'Monsoon Protection'],
      includedServices: [
        'Full nose-to-tail tick & flea inspection',
        'Medicated anti-parasite soak (10-min contact)',
        'Fine-tooth comb removal & ear check',
        'Soothing aloe & chamomile skin rinse',
        'Complete warm blow-dry & coat check',
        'Post-visit home prevention care tips',
      ],
      coatNote: 'Recommended for dogs only; consult vet for puppies under 12 weeks.',
    ),
    GroomingPackage(
      id: 'premium_spa',
      name: 'Premium Spa',
      tagline: 'Aromatherapy soak, de-shed mask & full styling',
      description:
          'An indulgent restorative spa experience featuring a warm mineral and oatmeal soak, deep coat hydration mask, relaxing paw-to-shoulder massage, full haircut, and complete hygiene suite.',
      durationMinutes: 95,
      basePrice: 1699,
      iconKey: 'premium_spa',
      isPopular: true,
      supportedSpecies: [PetSpecies.dog, PetSpecies.cat],
      recommendedFor: ['Dogs & Cats', 'Sensitive Skin', 'Show-Ready Coat'],
      includedServices: [
        'Everything in Full Grooming',
        'Deep hydration keratin & oatmeal spa mask',
        'De-shedding undercoat therapy treatment',
        'Blueberry facial brighten & tear-stain care',
        '10-minute calming aroma massage',
        'Teeth brushing with enzymatic pet paste',
        'Luxury paw & nose butter finish',
      ],
      coatNote: 'Includes quiet-room preference for anxious pets.',
    ),
  ];
}
