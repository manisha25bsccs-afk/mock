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
