/// Survey DTO - Data Transfer Object for Supabase
library;

import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/entities/survey_floor.dart';
import 'survey_floor_dto.dart';

/// DTO for converting between Supabase JSON and Survey entity
class SurveyDto {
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
  final DateTime createdAt;
  final DateTime updatedAt;

  const SurveyDto({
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
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create DTO from Supabase JSON response
  factory SurveyDto.fromJson(Map<String, dynamic> json) {
    return SurveyDto(
      id: json['id'] as String,
      customerId: json['customer_id'] as String?,
      prospectName: json['prospect_name'] as String,
      prospectPhone: json['prospect_phone'] as String?,
      prospectEmail: json['prospect_email'] as String?,
      address: json['address'] as String,
      city: json['city'] as String?,
      surveyorId: json['surveyor_id'] as String?,
      surveyDate: DateTime.parse(json['survey_date'] as String),
      buildingType: json['building_type'] as String?,
      totalFloors: json['total_floors'] as int? ?? 1,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Convert DTO to JSON for Supabase insert/update
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'prospect_name': prospectName,
      'prospect_phone': prospectPhone,
      'prospect_email': prospectEmail,
      'address': address,
      'city': city,
      'surveyor_id': surveyorId,
      'survey_date': surveyDate.toIso8601String(),
      'building_type': buildingType,
      'total_floors': totalFloors,
      'notes': notes,
      'status': status,
    };
  }

  /// Convert DTO to Domain Entity
  Survey toEntity({List<SurveyFloor> floors = const []}) {
    return Survey(
      id: id,
      customerId: customerId,
      prospectName: prospectName,
      prospectPhone: prospectPhone,
      prospectEmail: prospectEmail,
      address: address,
      city: city,
      surveyorId: surveyorId,
      surveyDate: surveyDate,
      buildingType: buildingType,
      totalFloors: totalFloors,
      notes: notes,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      floors: floors,
    );
  }

  /// Create DTO from Domain Entity
  factory SurveyDto.fromEntity(Survey entity) {
    return SurveyDto(
      id: entity.id,
      customerId: entity.customerId,
      prospectName: entity.prospectName,
      prospectPhone: entity.prospectPhone,
      prospectEmail: entity.prospectEmail,
      address: entity.address,
      city: entity.city,
      surveyorId: entity.surveyorId,
      surveyDate: entity.surveyDate,
      buildingType: entity.buildingType,
      totalFloors: entity.totalFloors,
      notes: entity.notes,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Create DTO from JSON with embedded floors
  factory SurveyDto.fromJsonWithFloors(
    Map<String, dynamic> json,
    List<Map<String, dynamic>> floorsJson,
  ) {
    final dto = SurveyDto.fromJson(json);
    return dto;
  }

  /// Convert floors JSON to entities
  static List<SurveyFloor> parseFloors(List<dynamic>? floorsJson) {
    if (floorsJson == null) return [];
    return floorsJson
        .map((f) => SurveyFloorDto.fromJson(f as Map<String, dynamic>))
        .map((dto) => dto.toEntity())
        .toList();
  }
}
