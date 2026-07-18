/// Survey Repository Interface (Contract)
/// This is the Domain layer - pure Dart, no external dependencies
library;

import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import '../entities/survey.dart';
import '../entities/survey_floor.dart';

/// Abstract repository for Survey operations
/// Implementations will handle the actual data source (Supabase)
abstract class SurveyRepository {
  /// Get all surveys
  /// Returns [Right] with list of surveys on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, List<Survey>>> getSurveys();

  /// Get surveys for a specific customer
  Future<Either<Failure, List<Survey>>> getSurveysByCustomerId(
    String customerId,
  );

  /// Get a single survey by ID with its floors
  /// Returns [Right] with the survey on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, Survey>> getSurveyById(String id);

  /// Create a new survey
  /// Returns [Right] with the created survey on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, Survey>> createSurvey(Survey survey);

  /// Update an existing survey
  /// Returns [Right] with the updated survey on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, Survey>> updateSurvey(Survey survey);

  /// Delete a survey by ID
  /// Returns [Right] with unit on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, Unit>> deleteSurvey(String id);

  /// Add a floor to a survey
  /// Returns [Right] with the created floor on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, SurveyFloor>> addFloor(SurveyFloor floor);

  /// Update a floor
  /// Returns [Right] with the updated floor on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, SurveyFloor>> updateFloor(SurveyFloor floor);

  /// Delete a floor by ID
  /// Returns [Right] with unit on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, Unit>> deleteFloor(String id);

  /// Get floors for a specific survey
  /// Returns [Right] with list of floors on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, List<SurveyFloor>>> getFloorsBySurveyId(
    String surveyId,
  );
}
