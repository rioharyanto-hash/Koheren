/// Survey Floor Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

/// Represents a floor detail in a survey
/// Part of the Survey aggregate
class SurveyFloor extends Equatable {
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

  const SurveyFloor({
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

  /// Create a copy with modified fields
  SurveyFloor copyWith({
    String? id,
    String? surveyId,
    int? floorNumber,
    String? floorName,
    double? areaSqm,
    int? roomCount,
    List<String>? pestFindings,
    String? infestationLevel,
    List<String>? affectedAreas,
    List<String>? photoUrls,
    String? recommendations,
    DateTime? createdAt,
  }) {
    return SurveyFloor(
      id: id ?? this.id,
      surveyId: surveyId ?? this.surveyId,
      floorNumber: floorNumber ?? this.floorNumber,
      floorName: floorName ?? this.floorName,
      areaSqm: areaSqm ?? this.areaSqm,
      roomCount: roomCount ?? this.roomCount,
      pestFindings: pestFindings ?? this.pestFindings,
      infestationLevel: infestationLevel ?? this.infestationLevel,
      affectedAreas: affectedAreas ?? this.affectedAreas,
      photoUrls: photoUrls ?? this.photoUrls,
      recommendations: recommendations ?? this.recommendations,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    surveyId,
    floorNumber,
    floorName,
    areaSqm,
    roomCount,
    pestFindings,
    infestationLevel,
    affectedAreas,
    photoUrls,
    recommendations,
    createdAt,
  ];
}
