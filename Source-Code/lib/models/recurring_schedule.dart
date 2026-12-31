import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'pet.dart';

/// Standard recurring grooming cadence options.
enum GroomingFrequency {
  every2Weeks('Every 2 Weeks', 14),
  every4Weeks('Monthly (4 Weeks)', 28),
  every6Weeks('Every 6 Weeks', 42),
  every8Weeks('Every 8 Weeks', 56),
  every12Weeks('Seasonal (12 Weeks)', 84);

  const GroomingFrequency(this.label, this.intervalDays);

  final String label;
  final int intervalDays;
}

/// Breed-specific grooming guidance surfaced from a pet's saved profile.
class BreedRecommendation extends Equatable {
  const BreedRecommendation({
    required this.breed,
    required this.species,
    required this.coatType,
    required this.recommendedPackageId,
    required this.recommendedPackageName,
    required this.recommendedFrequency,
    required this.rationale,
  });

  final String breed;
  final PetSpecies species;
  final String coatType;
  final String recommendedPackageId;
  final String recommendedPackageName;
  final GroomingFrequency recommendedFrequency;
  final String rationale;

  @override
  List<Object?> get props => [
        breed,
        species,
        coatType,
        recommendedPackageId,
        recommendedPackageName,
        recommendedFrequency,
        rationale,
      ];
}

/// Recurring grooming plan with preferred date, frequency, and reminder rules.
class RecurringSchedule extends Equatable {
  const RecurringSchedule({
    required this.id,
    required this.petId,
    required this.petName,
    required this.packageId,
    required this.packageName,
    required this.frequency,
    required this.preferredDay,
    required this.preferredTimeSlot,
    required this.nextAppointmentDate,
    this.reminderEnabled = true,
    this.reminderDaysBefore = 2,
    this.isActive = true,
  });

  final String id;
  final String petId;
  final String petName;
  final String packageId;
  final String packageName;
  final GroomingFrequency frequency;
  final String preferredDay;
  final String preferredTimeSlot;
  final DateTime nextAppointmentDate;
  final bool reminderEnabled;
  final int reminderDaysBefore;
  final bool isActive;

  String get formattedNextDate =>
      DateFormat('EEE, MMM d, y').format(nextAppointmentDate);

  int get daysUntilNext {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      nextAppointmentDate.year,
      nextAppointmentDate.month,
      nextAppointmentDate.day,
    );
    return target.difference(today).inDays;
  }

  String get countdownLabel {
    final diff = daysUntilNext;
    if (diff < 0) return 'Overdue by ${diff.abs()}d';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'In $diff days';
  }

  DateTime get nextReminderDate =>
      nextAppointmentDate.subtract(Duration(days: reminderDaysBefore));

  String get reminderSummary {
    if (!reminderEnabled) return 'Reminders off';
    final dayWord = reminderDaysBefore == 1 ? 'day' : 'days';
    return 'Remind $reminderDaysBefore $dayWord before (${DateFormat('MMM d').format(nextReminderDate)})';
  }

  RecurringSchedule advanceToNextCycle() {
    return copyWith(
      nextAppointmentDate: nextAppointmentDate.add(
        Duration(days: frequency.intervalDays),
      ),
    );
  }

  RecurringSchedule copyWith({
    String? id,
    String? petId,
    String? petName,
    String? packageId,
    String? packageName,
    GroomingFrequency? frequency,
    String? preferredDay,
    String? preferredTimeSlot,
    DateTime? nextAppointmentDate,
    bool? reminderEnabled,
    int? reminderDaysBefore,
    bool? isActive,
  }) {
    return RecurringSchedule(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      petName: petName ?? this.petName,
      packageId: packageId ?? this.packageId,
      packageName: packageName ?? this.packageName,
      frequency: frequency ?? this.frequency,
      preferredDay: preferredDay ?? this.preferredDay,
      preferredTimeSlot: preferredTimeSlot ?? this.preferredTimeSlot,
      nextAppointmentDate: nextAppointmentDate ?? this.nextAppointmentDate,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'petName': petName,
      'packageId': packageId,
      'packageName': packageName,
      'frequency': frequency.name,
      'preferredDay': preferredDay,
      'preferredTimeSlot': preferredTimeSlot,
      'nextAppointmentDate': nextAppointmentDate.toIso8601String(),
      'reminderEnabled': reminderEnabled,
      'reminderDaysBefore': reminderDaysBefore,
      'isActive': isActive,
    };
  }

  factory RecurringSchedule.fromJson(Map<String, dynamic> json) {
    final rawDate = json['nextAppointmentDate'] as String?;
    return RecurringSchedule(
      id: json['id'] as String? ?? '',
      petId: json['petId'] as String? ?? '',
      petName: json['petName'] as String? ?? 'Pet',
      packageId: json['packageId'] as String? ?? 'basic_bath',
      packageName: json['packageName'] as String? ?? 'Basic Bath',
      frequency: GroomingFrequency.values.firstWhere(
        (f) => f.name == json['frequency'],
        orElse: () => GroomingFrequency.every4Weeks,
      ),
      preferredDay: json['preferredDay'] as String? ?? 'Saturday',
      preferredTimeSlot: json['preferredTimeSlot'] as String? ?? '10:30 AM',
      nextAppointmentDate: rawDate != null
          ? DateTime.tryParse(rawDate) ?? DateTime.now()
          : DateTime.now(),
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderDaysBefore: (json['reminderDaysBefore'] as num?)?.toInt() ?? 2,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        petId,
        petName,
        packageId,
        packageName,
        frequency,
        preferredDay,
        preferredTimeSlot,
        nextAppointmentDate,
        reminderEnabled,
        reminderDaysBefore,
        isActive,
      ];
}
