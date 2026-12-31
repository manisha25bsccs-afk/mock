import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/mock_packages_data.dart';
import '../../../models/grooming_package.dart';
import '../../../models/pet.dart';

class PackagesState extends Equatable {
  const PackagesState({
    required this.packages,
    this.selectedSize = PetSize.small,
    this.speciesFilter,
  });

  final List<GroomingPackage> packages;
  final PetSize selectedSize;
  final PetSpecies? speciesFilter; // null => All

  List<GroomingPackage> get filteredPackages {
    if (speciesFilter == null) return packages;
    return packages
        .where((p) => p.supportsSpecies(speciesFilter!))
        .toList();
  }

  GroomingPackage? packageById(String id) {
    for (final pkg in packages) {
      if (pkg.id == id) return pkg;
    }
    return null;
  }

  PackagesState copyWith({
    List<GroomingPackage>? packages,
    PetSize? selectedSize,
    PetSpecies? speciesFilter,
    bool clearSpeciesFilter = false,
  }) {
    return PackagesState(
      packages: packages ?? this.packages,
      selectedSize: selectedSize ?? this.selectedSize,
      speciesFilter:
          clearSpeciesFilter ? null : (speciesFilter ?? this.speciesFilter),
    );
  }

  @override
  List<Object?> get props => [packages, selectedSize, speciesFilter];
}

class PackagesController extends Notifier<PackagesState> {
  static const _storageKey = 'groomgo_packages_v1';

  @override
  PackagesState build() {
    return const PackagesState(packages: MockPackagesData.defaults);
  }

  Future<void> hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = decoded
            .whereType<Map<String, dynamic>>()
            .map(GroomingPackage.fromJson)
            .toList();
        if (loaded.isNotEmpty) {
          state = state.copyWith(packages: loaded);
        }
      }
    } catch (_) {
      // Fall back to defaults in restricted/test environments.
    }
  }

  void selectSize(PetSize size) {
    state = state.copyWith(selectedSize: size);
  }

  void setSpeciesFilter(PetSpecies? species) {
    if (species == null) {
      state = state.copyWith(clearSpeciesFilter: true);
    } else {
      state = state.copyWith(speciesFilter: species);
    }
  }

  void updateBasePrice(String packageId, double newBasePrice) {
    if (newBasePrice <= 0) return;
    final updated = state.packages
        .map(
          (p) => p.id == packageId ? p.copyWith(basePrice: newBasePrice) : p,
        )
        .toList();
    state = state.copyWith(packages: updated);
    _persist(updated);
  }

  void updatePackageDetails({
    required String packageId,
    required double basePrice,
    required int durationMinutes,
    required String description,
  }) {
    final updated = state.packages
        .map(
          (p) => p.id == packageId
              ? p.copyWith(
                  basePrice: basePrice,
                  durationMinutes: durationMinutes,
                  description: description.trim(),
                )
              : p,
        )
        .toList();
    state = state.copyWith(packages: updated);
    _persist(updated);
  }

  void resetDefaults() {
    state = state.copyWith(packages: MockPackagesData.defaults);
    _persist(MockPackagesData.defaults);
  }

  Future<void> _persist(List<GroomingPackage> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(items.map((p) => p.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // Ignore storage errors.
    }
  }
}

final packagesControllerProvider =
    NotifierProvider<PackagesController, PackagesState>(
  PackagesController.new,
);
