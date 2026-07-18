/// Survey Floor DTO - Data Transfer Object for Supabase
library;

import '../../../domain/survey/entities/survey_floor.dart';

/// DTO for converting between Supabase JSON and SurveyFloor entity
class SurveyFloorDto {
  final String id;
  final String surveyId;
  final int floorNumber;
  final String? floorName;
  final double? areaSqm;
  final int? roomCount;
  final List<String> pestFindings;
  final String? infestationLevel;
  final List<String> affectedAreas;
  final List<String> photoUrls;
  final String? recommendations;
  final DateTime createdAt;

  const SurveyFloorDto({
    required this.id,
    required this.surveyId,
    required this.floorNumber,
    this.floorName,
    this.areaSqm,
    this.roomCount,
    this.pestFindings = const [],
    this.infestationLevel,
    this.affectedAreas = const [],
    this.photoUrls = const [],
    this.recommendations,
    required this.createdAt,
  });

  /// Create DTO from Supabase JSON response
  factory SurveyFloorDto.fromJson(Map<String, dynamic> json) {
    return SurveyFloorDto(
      id: json['id'] as String,
      surveyId: json['survey_id'] as String,
      floorNumber: json['floor_number'] as int,
      floorName: json['floor_name'] as String?,
      areaSqm: (json['area_sqm'] as num?)?.toDouble(),
      roomCount: json['room_count'] as int?,
      pestFindings: _parseStringList(json['pest_findings']),
      infestationLevel: json['infestation_level'] as String?,
      affectedAreas: _parseStringList(json['affected_areas']),
      photoUrls: _parseStringList(json['photo_urls']),
      recommendations: json['recommendations'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert DTO to JSON for Supabase insert/update
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'survey_id': surveyId,
      'floor_number': floorNumber,
      'floor_name': floorName,
      'area_sqm': areaSqm,
      'room_count': roomCount,
      'pest_findings': pestFindings,
      'infestation_level': infestationLevel,
      'affected_areas': affectedAreas,
      'photo_urls': photoUrls,
      'recommendations': recommendations,
    };
  }

  /// Convert DTO to Domain Entity
  SurveyFloor toEntity() {
    return SurveyFloor(
      id: id,
      surveyId: surveyId,
      floorNumber: floorNumber,
      floorName: floorName,
      areaSqm: areaSqm,
      roomCount: roomCount,
      pestFindings: pestFindings,
      infestationLevel: infestationLevel,
      affectedAreas: affectedAreas,
      photoUrls: photoUrls,
      recommendations: recommendations,
      createdAt: createdAt,
    );
  }

  /// Create DTO from Domain Entity
  factory SurveyFloorDto.fromEntity(SurveyFloor entity) {
    return SurveyFloorDto(
      id: entity.id,
      surveyId: entity.surveyId,
      floorNumber: entity.floorNumber,
      floorName: entity.floorName,
      areaSqm: entity.areaSqm,
      roomCount: entity.roomCount,
      pestFindings: entity.pestFindings,
      infestationLevel: entity.infestationLevel,
      affectedAreas: entity.affectedAreas,
      photoUrls: entity.photoUrls,
      recommendations: entity.recommendations,
      createdAt: entity.createdAt,
    );
  }

  /// Helper to parse PostgreSQL array to a List of Strings
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.cast<String>();
    return [];
  }
}
