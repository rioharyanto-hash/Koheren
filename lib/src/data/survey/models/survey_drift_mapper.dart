import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/entities/survey_floor.dart';

class SurveyDriftMapper {
  static Survey fromDrift(
    SurveyLocal surveyData,
    List<SurveyFloorLocal> floorDataList,
  ) {
    return Survey(
      id: surveyData.id,
      customerId: surveyData.customerId,
      prospectName: surveyData.prospectName ?? '',
      prospectPhone: surveyData.phone,
      prospectEmail: surveyData.email,
      address: surveyData.address ?? '',
      city: surveyData.city,
      surveyorId: surveyData.surveyorId,
      surveyDate: surveyData.surveyDate,
      buildingType: surveyData.buildingType,
      totalFloors: surveyData.totalFloors,
      notes: surveyData.notes,
      createdAt: surveyData.createdAt,
      updatedAt: surveyData.updatedAt,
      floors: floorDataList.map(fromDriftFloor).toList(),
      // Add other fields if matched
    );
  }

  static SurveysCompanion toDrift(Survey survey) {
    return SurveysCompanion(
      id: Value(survey.id),
      customerId: Value(survey.customerId),
      prospectName: Value(survey.prospectName),
      phone: Value(survey.prospectPhone),
      email: Value(survey.prospectEmail),
      address: Value(survey.address),
      city: Value(survey.city),
      surveyorId: Value(survey.surveyorId),
      surveyDate: Value(survey.surveyDate),
      buildingType: Value(survey.buildingType),
      totalFloors: Value(survey.totalFloors),
      notes: Value(survey.notes),
      createdAt: Value(survey.createdAt),
      updatedAt: Value(DateTime.now()),
      lastSyncedAt: const Value(null), // Mark as unsynced
      isDirty: const Value(true),
    );
  }

  static SurveyFloor fromDriftFloor(SurveyFloorLocal data) {
    List<String> findings = [];
    if (data.pestFindings != null) {
      try {
        findings = List<String>.from(jsonDecode(data.pestFindings!));
      } catch (_) {}
    }

    return SurveyFloor(
      id: data.id,
      surveyId: data.surveyId,
      floorNumber: data.floorNumber,
      floorName: data.floorName,
      areaSqm: data.areaSqm,
      roomCount: data.roomCount,
      pestFindings: findings,
      infestationLevel: data.infestationLevel ?? 'Low',
      recommendations: data.recommendations,
      createdAt: data.createdAt,
    );
  }

  static SurveyFloorsCompanion toDriftFloor(SurveyFloor floor) {
    return SurveyFloorsCompanion(
      id: Value(floor.id),
      surveyId: Value(floor.surveyId),
      floorNumber: Value(floor.floorNumber),
      floorName: Value(floor.floorName ?? ''),
      areaSqm: Value(floor.areaSqm),
      roomCount: Value(floor.roomCount),
      pestFindings: Value(jsonEncode(floor.pestFindings)),
      infestationLevel: Value(floor.infestationLevel),
      recommendations: Value(floor.recommendations),
      createdAt: Value(floor.createdAt),
      lastSyncedAt: const Value(null),
      isDirty: const Value(true),
    );
  }
}
