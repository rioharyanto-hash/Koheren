/// Survey Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

import 'survey_floor.dart';

/// Represents a pest control survey for a prospect
/// This is the aggregate root for the Survey module
class Survey extends Equatable {
  final String id;
  final String? customerId;
  final String prospectName;
  final String? prospectPhone;
  final String? prospectEmail;
  final String address;
  final String? city;
  final String? surveyorId;
  final DateTime surveyDate;
  final String? buildingType;
  final int totalFloors;
  final String? notes;
  final String status;
  final String surveyType;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Floors associated with this survey
  final List<SurveyFloor> floors;

  const Survey({
    required this.id,
    this.customerId,
    required this.prospectName,
    this.prospectPhone,
    this.prospectEmail,
    required this.address,
    this.city,
    this.surveyorId,
    required this.surveyDate,
    this.buildingType,
    this.totalFloors = 1,
    this.notes,
    this.status = 'pending',
    this.surveyType = 'Termite Control',
    required this.createdAt,
    required this.updatedAt,
    this.floors = const [],
  });

  /// Create a copy with modified fields
  Survey copyWith({
    String? id,
    String? customerId,
    String? prospectName,
    String? prospectPhone,
    String? prospectEmail,
    String? address,
    String? city,
    String? surveyorId,
    DateTime? surveyDate,
    String? buildingType,
    int? totalFloors,
    String? notes,
    String? status,
    String? surveyType,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<SurveyFloor>? floors,
  }) {
    return Survey(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      prospectName: prospectName ?? this.prospectName,
      prospectPhone: prospectPhone ?? this.prospectPhone,
      prospectEmail: prospectEmail ?? this.prospectEmail,
      address: address ?? this.address,
      city: city ?? this.city,
      surveyorId: surveyorId ?? this.surveyorId,
      surveyDate: surveyDate ?? this.surveyDate,
      buildingType: buildingType ?? this.buildingType,
      totalFloors: totalFloors ?? this.totalFloors,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      surveyType: surveyType ?? this.surveyType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      floors: floors ?? this.floors,
    );
  }

  @override
  List<Object?> get props => [
    id,
    customerId,
    prospectName,
    prospectPhone,
    prospectEmail,
    address,
    city,
    surveyorId,
    surveyDate,
    buildingType,
    totalFloors,
    notes,
    status,
    surveyType,
    createdAt,
    updatedAt,
    floors,
  ];
}
