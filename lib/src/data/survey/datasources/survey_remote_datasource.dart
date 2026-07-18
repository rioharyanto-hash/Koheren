/// Survey Remote Data Source - Supabase Implementation
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../models/survey_dto.dart';
import '../models/survey_floor_dto.dart';

/// Interface for Survey remote data source
abstract class SurveyRemoteDataSource {
  Future<List<SurveyDto>> getSurveys();
  Future<List<SurveyDto>> getSurveysByCustomerId(String customerId);
  Future<SurveyDto> getSurveyById(String id);
  Future<SurveyDto> createSurvey(SurveyDto survey);
  Future<SurveyDto> updateSurvey(SurveyDto survey);
  Future<void> deleteSurvey(String id);
  Future<List<SurveyFloorDto>> getFloorsBySurveyId(String surveyId);
  Future<SurveyFloorDto> addFloor(SurveyFloorDto floor);
  Future<SurveyFloorDto> updateFloor(SurveyFloorDto floor);
  Future<void> deleteFloor(String id);
}

/// Supabase implementation of Survey data source
class SurveyRemoteDataSourceImpl implements SurveyRemoteDataSource {
  final SupabaseClient client;

  SurveyRemoteDataSourceImpl({required this.client});

  @override
  Future<List<SurveyDto>> getSurveys() async {
    try {
      final response = await client
          .from(AppConstants.surveysTable)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => SurveyDto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch surveys: ${e.message}');
    }
  }

  @override
  Future<List<SurveyDto>> getSurveysByCustomerId(String customerId) async {
    try {
      final response = await client
          .from(AppConstants.surveysTable)
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => SurveyDto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch surveys by customer: ${e.message}');
    }
  }

  @override
  Future<SurveyDto> getSurveyById(String id) async {
    try {
      final response = await client
          .from(AppConstants.surveysTable)
          .select()
          .eq('id', id)
          .single();

      return SurveyDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch survey: ${e.message}');
    }
  }

  @override
  Future<SurveyDto> createSurvey(SurveyDto survey) async {
    try {
      final response = await client
          .from(AppConstants.surveysTable)
          .insert(survey.toJson())
          .select()
          .single();

      return SurveyDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to create survey: ${e.message}');
    }
  }

  @override
  Future<SurveyDto> updateSurvey(SurveyDto survey) async {
    try {
      final data = survey.toJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await client
          .from(AppConstants.surveysTable)
          .update(data)
          .eq('id', survey.id)
          .select()
          .single();

      return SurveyDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update survey: ${e.message}');
    }
  }

  @override
  Future<void> deleteSurvey(String id) async {
    try {
      await client.from(AppConstants.surveysTable).delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Failed to delete survey: ${e.message}');
    }
  }

  @override
  Future<List<SurveyFloorDto>> getFloorsBySurveyId(String surveyId) async {
    try {
      final response = await client
          .from(AppConstants.surveyFloorsTable)
          .select()
          .eq('survey_id', surveyId)
          .order('floor_number');

      return (response as List)
          .map((json) => SurveyFloorDto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch floors: ${e.message}');
    }
  }

  @override
  Future<SurveyFloorDto> addFloor(SurveyFloorDto floor) async {
    try {
      final response = await client
          .from(AppConstants.surveyFloorsTable)
          .insert(floor.toJson())
          .select()
          .single();

      return SurveyFloorDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to add floor: ${e.message}');
    }
  }

  @override
  Future<SurveyFloorDto> updateFloor(SurveyFloorDto floor) async {
    try {
      final response = await client
          .from(AppConstants.surveyFloorsTable)
          .update(floor.toJson())
          .eq('id', floor.id)
          .select()
          .single();

      return SurveyFloorDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update floor: ${e.message}');
    }
  }

  @override
  Future<void> deleteFloor(String id) async {
    try {
      await client.from(AppConstants.surveyFloorsTable).delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Failed to delete floor: ${e.message}');
    }
  }
}
