import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/mock_home_data.dart';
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
  static const _petColors = [
    0xFFC28E36,
    0xFF2B5B84,
    0xFF1E7E5A,
    0xFF8C4A32,
    0xFF6B4E71,
  ];

  int _nextBookingSeq = 5001;

  @override
  HomeState build() {
    return const HomeState(
      pets: MockHomeData.pets,
      bookings: MockHomeData.bookings,
    );
  }

  void selectCategory(String categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  void setPromoIndex(int index) {
    state = state.copyWith(activePromoIndex: index);
  }

  void addPet({
    required String name,
    required PetSpecies species,
    required String breed,
    required String ageLabel,
    required double weightKg,
  }) {
    final nextColor = _petColors[state.pets.length % _petColors.length];
    final newPet = Pet(
      id: 'pet-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      species: species,
      breed: breed.trim(),
      ageLabel: ageLabel.trim(),
      weightKg: weightKg,
      nextDueLabel: 'Ready for first groom',
      accentColorHex: nextColor,
    );
    state = state.copyWith(pets: [...state.pets, newPet]);
  }

  void removePet(String petId) {
    state = state.copyWith(
      pets: state.pets.where((p) => p.id != petId).toList(),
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
    );
    state = state.copyWith(bookings: [booking, ...state.bookings]);
    return booking;
  }

  void cancelBooking(String bookingId) {
    state = state.copyWith(
      bookings: state.bookings
          .map(
            (b) => b.id == bookingId
                ? b.copyWith(status: BookingStatus.cancelled)
                : b,
          )
          .toList(),
    );
  }

  void completeBooking(String bookingId) {
    state = state.copyWith(
      bookings: state.bookings
          .map(
            (b) => b.id == bookingId
                ? b.copyWith(status: BookingStatus.completed)
                : b,
          )
          .toList(),
    );
  }
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);
