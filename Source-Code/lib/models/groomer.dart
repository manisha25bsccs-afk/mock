import 'package:equatable/equatable.dart';

/// Immutable profile model for a GroomGo pet grooming specialist.
///
/// Sample profiles carry [isSampleData] set to `true` so UI surfaces can
/// clearly disclose placeholder/demo identity and contact information.
class Groomer extends Equatable {
  const Groomer({
    required this.id,
    required this.name,
    required this.role,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    required this.completedGrooms,
    required this.phone,
    required this.email,
    required this.location,
    required this.availabilityLabel,
    required this.bio,
    required this.specialties,
    required this.certifications,
    required this.accentColorHex,
    this.photoAsset,
    this.isAvailableToday = true,
    this.isSampleData = true,
  });

  final String id;
  final String name;
  final String role;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final int completedGrooms;
  final String phone;
  final String email;
  final String location;
  final String availabilityLabel;
  final String bio;
  final List<String> specialties;
  final List<String> certifications;
  final int accentColorHex;
  final String? photoAsset;
  final bool isAvailableToday;
  final bool isSampleData;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get experienceLabel =>
      experienceYears == 1 ? '1 yr exp' : '$experienceYears yrs exp';

  @override
  List<Object?> get props => [
        id,
        name,
        role,
        experienceYears,
        rating,
        reviewCount,
        completedGrooms,
        phone,
        email,
        location,
        availabilityLabel,
        bio,
        specialties,
        certifications,
        accentColorHex,
        photoAsset,
        isAvailableToday,
        isSampleData,
      ];
}
