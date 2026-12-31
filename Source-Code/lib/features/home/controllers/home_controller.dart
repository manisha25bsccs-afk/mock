import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local_database_service.dart';
import '../../../data/mock_home_data.dart';
import '../../../data/pet_breeds.dart';
import '../../../models/grooming_models.dart';
import '../../../models/pet.dart';

class HomeState extends Equatable {
  const HomeState({
    required this.pets,
    required this.bookings,
    this.selectedCategoryId = 'all',
    this.location = 'Indiranagar, Bengaluru',
    this.activePromoIndex = 0,
  });

  final List<Pet> pets;
  final List<PetBooking> bookings;
  final String selectedCategoryId;
  final String location;
  final int activePromoIndex;

  Pet? petById(String id) {
    for (final pet in pets) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  PetBooking? bookingById(String id) {
    for (final booking in bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  List<PetBooking> get upcomingBookings {
    return bookings.where((b) {
      if (b.status != BookingStatus.upcoming) return false;
      if (selectedCategoryId == 'all') return true;
      return b.categoryId == selectedCategoryId;
    }).toList();
  }

  List<PetBooking> bookingsByStatus(BookingStatus status) =>
      bookings.where((b) => b.status == status).toList();

  List<PetBooking> get allUpcomingBookings =>
      bookingsByStatus(BookingStatus.upcoming);

  HomeState copyWith({
    List<Pet>? pets,
    List<PetBooking>? bookings,
    String? selectedCategoryId,
    String? location,
    int? activePromoIndex,
  }) {
    return HomeState(
      pets: pets ?? this.pets,
      bookings: bookings ?? this.bookings,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      location: location ?? this.location,
      activePromoIndex: activePromoIndex ?? this.activePromoIndex,
    );
  }

  @override
  List<Object?> get props => [
        pets,
        bookings,
        selectedCategoryId,
        location,
        activePromoIndex,
      ];
}

class HomeController extends Notifier<HomeState> {
  final _db = LocalDatabaseService();
  int _nextBookingSeq = 5001;

  @override
  HomeState build() {
    return const HomeState(
      pets: MockHomeData.pets,
      bookings: MockHomeData.bookings,
    );
  }

  /// Loads persisted pets and bookings if available, keeping seeds on first run.
  Future<void> hydrate() async {
    final savedPets = await _db.readCollection(LocalDatabaseService.petsKey);
    final savedBookings =
        await _db.readCollection(LocalDatabaseService.bookingsKey);

    state = state.copyWith(
      pets: savedPets?.map(Pet.fromJson).toList() ?? state.pets,
      bookings: savedBookings?.map(PetBooking.fromJson).toList() ?? state.bookings,
    );
  }

  /// Backward-compatible alias for [hydrate].
  Future<void> hydratePets() => hydrate();

  void selectCategory(String categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  void setPromoIndex(int index) {
    state = state.copyWith(activePromoIndex: index);
  }

  Pet addPet({
    required String name,
    required PetSpecies species,
    required String breed,
    required String ageLabel,
    required double weightKg,
    PetGender gender = PetGender.male,
    int? accentColorHex,
    String? photoBase64,
    String notes = '',
  }) {
    final nextColor = accentColorHex ??
        PetCatalog.accentColors[state.pets.length % PetCatalog.accentColors.length];
    final newPet = Pet(
      id: 'pet-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      species: species,
      breed: breed.trim(),
      ageLabel: ageLabel.trim(),
      weightKg: weightKg,
      gender: gender,
      nextDueLabel: 'Ready for first groom',
      accentColorHex: nextColor,
      photoBase64: photoBase64,
      notes: notes.trim(),
    );
    final updated = [...state.pets, newPet];
    state = state.copyWith(pets: updated);
    _persistPets(updated);
    return newPet;
  }

  void updatePet(Pet updatedPet) {
    final updated = state.pets
        .map((p) => p.id == updatedPet.id ? updatedPet : p)
        .toList();
    state = state.copyWith(pets: updated);
    _persistPets(updated);
  }

  void addGroomingPreference(String petId, String preference) {
    final clean = preference.trim();
    if (clean.isEmpty) return;
    final pet = state.petById(petId);
    if (pet == null) return;
    final exists = pet.groomingPreferences
        .any((item) => item.toLowerCase() == clean.toLowerCase());
    if (exists) return;
    updatePet(
      pet.copyWith(
        groomingPreferences: [...pet.groomingPreferences, clean],
      ),
    );
  }

  void removeGroomingPreference(String petId, String preference) {
    final pet = state.petById(petId);
    if (pet == null) return;
    updatePet(
      pet.copyWith(
        groomingPreferences: pet.groomingPreferences
            .where((item) => item != preference)
            .toList(),
      ),
    );
  }

  void addAllergy(String petId, String allergy) {
    final clean = allergy.trim();
    if (clean.isEmpty) return;
    final pet = state.petById(petId);
    if (pet == null) return;
    final exists =
        pet.allergies.any((item) => item.toLowerCase() == clean.toLowerCase());
    if (exists) return;
    updatePet(
      pet.copyWith(
        allergies: [...pet.allergies, clean],
      ),
    );
  }

  void removeAllergy(String petId, String allergy) {
    final pet = state.petById(petId);
    if (pet == null) return;
    updatePet(
      pet.copyWith(
        allergies: pet.allergies.where((item) => item != allergy).toList(),
      ),
    );
  }

  void updateSpecialInstructions(String petId, String instructions) {
    final pet = state.petById(petId);
    if (pet == null) return;
    updatePet(
      pet.copyWith(specialInstructions: instructions.trim()),
    );
  }

  void addGroomingHistoryEntry(String petId, GroomingHistoryEntry entry) {
    final pet = state.petById(petId);
    if (pet == null) return;
    updatePet(
      pet.copyWith(
        groomingHistory: [entry, ...pet.groomingHistory],
      ),
    );
  }

  void removePet(String petId) {
    final updated = state.pets.where((p) => p.id != petId).toList();
    state = state.copyWith(pets: updated);
    _persistPets(updated);
  }

  Future<void> _persistPets(List<Pet> pets) async {
    await _db.writeCollection(
      LocalDatabaseService.petsKey,
      pets.map((p) => p.toJson()).toList(),
    );
  }

  Future<void> _persistBookings(List<PetBooking> bookings) async {
    await _db.writeCollection(
      LocalDatabaseService.bookingsKey,
      bookings.map((b) => b.toJson()).toList(),
    );
  }

  PetBooking addBooking({
    required Pet pet,
    required GroomingCategory service,
    required String studioName,
    required String dateLabel,
    required String timeSlot,
    required double finalPrice,
    int durationMinutes = 60,
    String petSizeLabel = 'Small',
    String serviceMode = 'Home Service',
    String serviceAddress = '',
    String pincode = '',
    String specialInstructions = '',
    String? promoCode,
  }) {
    final code = 'GG-${_nextBookingSeq++}';
    final booking = PetBooking(
      id: 'bk-${DateTime.now().microsecondsSinceEpoch}',
      bookingCode: code,
      petName: pet.name,
      petSpecies: pet.species,
      serviceName: service.label,
      categoryId: service.id,
      studioName: studioName,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      durationMinutes: durationMinutes,
      price: finalPrice,
      status: BookingStatus.upcoming,
      petSizeLabel: petSizeLabel,
      serviceMode: serviceMode,
      serviceAddress: serviceAddress.trim(),
      pincode: pincode.trim(),
      specialInstructions: specialInstructions.trim(),
      promoCode: promoCode,
    );
    final updated = [booking, ...state.bookings];
    state = state.copyWith(bookings: updated);
    _persistBookings(updated);
    return booking;
  }

  void cancelBooking(String bookingId, {String reason = ''}) {
    final updated = state.bookings
        .map(
          (b) => b.id == bookingId
              ? b.copyWith(
                  status: BookingStatus.cancelled,
                  cancellationReason: reason.trim().isEmpty
                      ? 'Cancelled by customer'
                      : reason.trim(),
                )
              : b,
        )
        .toList();
    state = state.copyWith(bookings: updated);
    _persistBookings(updated);
  }

  void rescheduleBooking(
    String bookingId, {
    required String dateLabel,
    required String timeSlot,
  }) {
    final updated = state.bookings
        .map(
          (b) => b.id == bookingId
              ? b.copyWith(dateLabel: dateLabel, timeSlot: timeSlot)
              : b,
        )
        .toList();
    state = state.copyWith(bookings: updated);
    _persistBookings(updated);
  }

  void completeBooking(String bookingId) {
    final updated = state.bookings
        .map(
          (b) => b.id == bookingId
              ? b.copyWith(status: BookingStatus.completed)
              : b,
        )
        .toList();
    state = state.copyWith(bookings: updated);
    _persistBookings(updated);
  }
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);
