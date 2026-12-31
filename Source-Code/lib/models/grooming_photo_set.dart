import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A paired before-and-after grooming transformation associated with a pet and
/// an optional booking record.
class GroomingPhotoSet extends Equatable {
  const GroomingPhotoSet({
    required this.id,
    required this.petId,
    required this.petName,
    this.bookingId,
    this.bookingCode,
    required this.serviceName,
    required this.dateLabel,
    this.caption = '',
    this.beforeBase64,
    this.afterBase64,
    this.beforeAsset,
    this.afterAsset,
    this.isSampleData = false,
  });

  final String id;
  final String petId;
  final String petName;
  final String? bookingId;
  final String? bookingCode;
  final String serviceName;
  final String dateLabel;
  final String caption;
  final String? beforeBase64;
  final String? afterBase64;
  final String? beforeAsset;
  final String? afterAsset;
  final bool isSampleData;

  bool get hasBeforePhoto =>
      (beforeBase64 != null && beforeBase64!.isNotEmpty) ||
      (beforeAsset != null && beforeAsset!.isNotEmpty);

  bool get hasAfterPhoto =>
      (afterBase64 != null && afterBase64!.isNotEmpty) ||
      (afterAsset != null && afterAsset!.isNotEmpty);

  bool get hasBothPhotos => hasBeforePhoto && hasAfterPhoto;

  Uint8List? get beforeBytes => _decode(beforeBase64);
  Uint8List? get afterBytes => _decode(afterBase64);

  Uint8List? _decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  GroomingPhotoSet copyWith({
    String? id,
    String? petId,
    String? petName,
    String? bookingId,
    String? bookingCode,
    String? serviceName,
    String? dateLabel,
    String? caption,
    String? beforeBase64,
    String? afterBase64,
    String? beforeAsset,
    String? afterAsset,
    bool? isSampleData,
    bool clearBeforeBase64 = false,
    bool clearAfterBase64 = false,
  }) {
    return GroomingPhotoSet(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      petName: petName ?? this.petName,
      bookingId: bookingId ?? this.bookingId,
      bookingCode: bookingCode ?? this.bookingCode,
      serviceName: serviceName ?? this.serviceName,
      dateLabel: dateLabel ?? this.dateLabel,
      caption: caption ?? this.caption,
      beforeBase64:
          clearBeforeBase64 ? null : (beforeBase64 ?? this.beforeBase64),
      afterBase64: clearAfterBase64 ? null : (afterBase64 ?? this.afterBase64),
      beforeAsset: beforeAsset ?? this.beforeAsset,
      afterAsset: afterAsset ?? this.afterAsset,
      isSampleData: isSampleData ?? this.isSampleData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'petName': petName,
      'bookingId': bookingId,
      'bookingCode': bookingCode,
      'serviceName': serviceName,
      'dateLabel': dateLabel,
      'caption': caption,
      'beforeBase64': beforeBase64,
      'afterBase64': afterBase64,
      'beforeAsset': beforeAsset,
      'afterAsset': afterAsset,
      'isSampleData': isSampleData,
    };
  }

  factory GroomingPhotoSet.fromJson(Map<String, dynamic> json) {
    return GroomingPhotoSet(
      id: json['id'] as String? ?? '',
      petId: json['petId'] as String? ?? '',
      petName: json['petName'] as String? ?? 'Pet',
      bookingId: json['bookingId'] as String?,
      bookingCode: json['bookingCode'] as String?,
      serviceName: json['serviceName'] as String? ?? 'Grooming Session',
      dateLabel: json['dateLabel'] as String? ?? '',
      caption: json['caption'] as String? ?? '',
      beforeBase64: json['beforeBase64'] as String?,
      afterBase64: json['afterBase64'] as String?,
      beforeAsset: json['beforeAsset'] as String?,
      afterAsset: json['afterAsset'] as String?,
      isSampleData: json['isSampleData'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        petId,
        petName,
        bookingId,
        bookingCode,
        serviceName,
        dateLabel,
        caption,
        beforeBase64,
        afterBase64,
        beforeAsset,
        afterAsset,
        isSampleData,
      ];
}
