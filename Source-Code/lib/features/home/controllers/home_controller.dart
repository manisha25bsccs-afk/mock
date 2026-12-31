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
    this.activeTabIndex = 0,
  });

  final List<Pet> pets;
  final List<PetBooking> bookings;
  final String selectedCategoryId;
  final String location;
  final int activePromoIndex;
  final int activeTabIndex;

  List<PetBooking> get upcomingBookings {
    return bookings.where((b) {
      if (b.status != BookingStatus.upcoming) return false;
      if (selectedCategoryId == 'all') return true;
      return b.categoryId == selectedCategoryId;
    }).toList();
  }

  List<PetBooking> get allUpcomingBookings =>
      bookings.where((b) => b.status == BookingStatus.upcoming).toList();

  HomeState copyWith({
    List<Pet>? pets,
    List<PetBooking>? bookings,
    String? selectedCategoryId,
    String? location,
    int? activePromoIndex,
    int? activeTabIndex,
  }) {
    return HomeState(
      pets: pets ?? this.pets,
      bookings: bookings ?? this.bookings,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      location: location ?? this.location,
      activePromoIndex: activePromoIndex ?? this.activePromoIndex,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
    );
  }

  @override
  List<Object?> get props => [
        pets,
        bookings,
        selectedCategoryId,
        location,
        activePromoIndex,
        activeTabIndex,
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

  void setTabIndex(int index) {
    state = state.copyWith(activeTabIndex: index);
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
      id: 'pet-${state.pets.length + 1}',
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

  void cancelBooking(String bookingId) {
    final updated = state.bookings.map((b) {
      if (b.id == bookingId) {
        return b.copyWith(status: BookingStatus.cancelled);
      }
      return b;
    }).toList();
    state = state.copyWith(bookings: updated);
  }
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);
