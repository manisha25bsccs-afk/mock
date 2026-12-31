import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import 'pet.dart';

enum BookingStatus {
  upcoming('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const BookingStatus(this.label);
  final String label;
}

/// Grooming service category displayed on the Home Dashboard.
class GroomingCategory extends Equatable {
  const GroomingCategory({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.startingPrice,
    required this.icon,
  });

  final String id;
  final String label;
  final String subtitle;
  final double startingPrice;
  final IconData icon;

  @override
  List<Object?> get props => [id, label, subtitle, startingPrice, icon];
}

/// Promotional banner model for GroomGo offers.
class PromoOffer extends Equatable {
  const PromoOffer({
    required this.id,
    required this.code,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.validUntil,
  });

  final String id;
  final String code;
  final String badge;
  final String title;
  final String subtitle;
  final String validUntil;

  @override
  List<Object?> get props => [id, code, badge, title, subtitle, validUntil];
}

/// Scheduled or historical pet grooming appointment.
class PetBooking extends Equatable {
  const PetBooking({
    required this.id,
    required this.bookingCode,
    required this.petName,
    required this.petSpecies,
    required this.serviceName,
    required this.categoryId,
    required this.studioName,
    required this.dateLabel,
    required this.timeSlot,
    required this.durationMinutes,
    required this.price,
    required this.status,
    this.petSizeLabel = 'Small',
    this.serviceMode = 'In-Studio',
    this.serviceAddress = '',
    this.pincode = '',
    this.specialInstructions = '',
    this.promoCode,
    this.cancellationReason = '',
    this.createdAtLabel = 'Dec 31, 2026',
  });

  final String id;
  final String bookingCode;
  final String petName;
  final PetSpecies petSpecies;
  final String serviceName;
  final String categoryId;
  final String studioName;
  final String dateLabel;
  final String timeSlot;
  final int durationMinutes;
  final double price;
  final BookingStatus status;
  final String petSizeLabel;
  final String serviceMode;
  final String serviceAddress;
  final String pincode;
  final String specialInstructions;
  final String? promoCode;
  final String cancellationReason;
  final String createdAtLabel;

  String get displayAddress => serviceAddress.trim().isNotEmpty
      ? (pincode.trim().isNotEmpty
          ? '${serviceAddress.trim()} - ${pincode.trim()}'
          : serviceAddress.trim())
      : studioName;

  PetBooking copyWith({
    BookingStatus? status,
    String? dateLabel,
    String? timeSlot,
    String? cancellationReason,
  }) {
    return PetBooking(
      id: id,
      bookingCode: bookingCode,
      petName: petName,
      petSpecies: petSpecies,
      serviceName: serviceName,
      categoryId: categoryId,
      studioName: studioName,
      dateLabel: dateLabel ?? this.dateLabel,
      timeSlot: timeSlot ?? this.timeSlot,
      durationMinutes: durationMinutes,
      price: price,
      status: status ?? this.status,
      petSizeLabel: petSizeLabel,
      serviceMode: serviceMode,
      serviceAddress: serviceAddress,
      pincode: pincode,
      specialInstructions: specialInstructions,
      promoCode: promoCode,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAtLabel: createdAtLabel,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingCode': bookingCode,
      'petName': petName,
      'petSpecies': petSpecies.name,
      'serviceName': serviceName,
      'categoryId': categoryId,
      'studioName': studioName,
      'dateLabel': dateLabel,
      'timeSlot': timeSlot,
      'durationMinutes': durationMinutes,
      'price': price,
      'status': status.name,
      'petSizeLabel': petSizeLabel,
      'serviceMode': serviceMode,
      'serviceAddress': serviceAddress,
      'pincode': pincode,
      'specialInstructions': specialInstructions,
      'promoCode': promoCode,
      'cancellationReason': cancellationReason,
      'createdAtLabel': createdAtLabel,
    };
  }

  factory PetBooking.fromJson(Map<String, dynamic> json) {
    return PetBooking(
      id: json['id'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      petName: json['petName'] as String? ?? 'Pet',
      petSpecies: PetSpecies.values.firstWhere(
        (s) => s.name == json['petSpecies'],
        orElse: () => PetSpecies.dog,
      ),
      serviceName: json['serviceName'] as String? ?? 'Grooming Service',
      categoryId: json['categoryId'] as String? ?? 'basic_bath',
      studioName: json['studioName'] as String? ?? 'PawSpa Atelier',
      dateLabel: json['dateLabel'] as String? ?? '',
      timeSlot: json['timeSlot'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 60,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      status: BookingStatus.values.firstWhere(
        (st) => st.name == json['status'],
        orElse: () => BookingStatus.upcoming,
      ),
      petSizeLabel: json['petSizeLabel'] as String? ?? 'Small',
      serviceMode: json['serviceMode'] as String? ?? 'Home Service',
      serviceAddress: json['serviceAddress'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      specialInstructions: json['specialInstructions'] as String? ?? '',
      promoCode: json['promoCode'] as String?,
      cancellationReason: json['cancellationReason'] as String? ?? '',
      createdAtLabel: json['createdAtLabel'] as String? ?? 'Dec 31, 2026',
    );
  }

  @override
  List<Object?> get props => [
        id,
        bookingCode,
        petName,
        petSpecies,
        serviceName,
        categoryId,
        studioName,
        dateLabel,
        timeSlot,
        durationMinutes,
        price,
        status,
        petSizeLabel,
        serviceMode,
        serviceAddress,
        pincode,
        specialInstructions,
        promoCode,
        cancellationReason,
        createdAtLabel,
      ];
}
