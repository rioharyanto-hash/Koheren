import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../../core/error/failures.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/entities/survey_floor.dart';
import '../../../domain/survey/repositories/survey_repository.dart';

class MockSurveyRepositoryImpl implements SurveyRepository {
  final List<Survey> _surveys = [
    Survey(
      id: 'mock-survey-1',
      prospectName: 'Budi Santoso',
      address: 'Jl. Melati No. 12',
      city: 'Jakarta Selatan',
      surveyDate: DateTime.now().subtract(const Duration(days: 2)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      totalFloors: 2,
      floors: [
        SurveyFloor(
          id: 'floor-1',
          surveyId: 'mock-survey-1',
          floorNumber: 1,
          floorName: 'Lantai Bawah',
          areaSqm: 120,
          roomCount: 4,
          pestFindings: ['Rayap di kusen pintu utama', 'Jalur rayap di gudang'],
          infestationLevel: 'High',
          createdAt: DateTime.now(),
        ),
        SurveyFloor(
          id: 'floor-2',
          surveyId: 'mock-survey-1',
          floorNumber: 2,
          floorName: 'Lantai Atas',
          areaSqm: 100,
          roomCount: 3,
          pestFindings: ['Bersih'],
          infestationLevel: 'Low',
          createdAt: DateTime.now(),
        ),
      ],
    ),
    Survey(
      id: 'mock-survey-2',
      prospectName: 'PT. Maju Mundur',
      address: 'Kawasan Industri Pulogadung',
      city: 'Jakarta Timur',
      buildingType: 'Office',
      surveyDate: DateTime.now().add(const Duration(days: 1)),
      status: 'scheduled',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      totalFloors: 1,
    ),
  ];

  @override
  Future<Either<Failure, List<Survey>>> getSurveys() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_surveys);
  }

  @override
  Future<Either<Failure, List<Survey>>> getSurveysByCustomerId(
    String customerId,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final filtered = _surveys.where((s) => s.customerId == customerId).toList();
    return Right(filtered);
  }

  @override
  Future<Either<Failure, Survey>> getSurveyById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final survey = _surveys.firstWhere((element) => element.id == id);
      return Right(survey);
    } catch (e) {
      return const Left(SupabaseFailure(message: 'Survey not found'));
    }
  }

  @override
  Future<Either<Failure, Survey>> createSurvey(Survey survey) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final newSurvey = survey.copyWith(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _surveys.add(newSurvey);
    return Right(newSurvey);
  }

  @override
  Future<Either<Failure, Survey>> updateSurvey(Survey survey) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final index = _surveys.indexWhere((s) => s.id == survey.id);
    if (index != -1) {
      _surveys[index] = survey.copyWith(updatedAt: DateTime.now());
      return Right(_surveys[index]);
    }
    return const Left(SupabaseFailure(message: 'Survey not found for update'));
  }

  @override
  Future<Either<Failure, Unit>> deleteSurvey(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _surveys.removeWhere((s) => s.id == id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, SurveyFloor>> addFloor(SurveyFloor floor) async {
    // In memory, we just return the floor.
    // Real impl would save to DB.
    // Since Survey entity holds floors in memory for this mock, updating Survey is enough.
    // But for consistency:
    return Right(floor);
  }

  @override
  Future<Either<Failure, SurveyFloor>> updateFloor(SurveyFloor floor) async {
    return Right(floor);
  }

  @override
  Future<Either<Failure, Unit>> deleteFloor(String id) async {
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<SurveyFloor>>> getFloorsBySurveyId(
    String surveyId,
  ) async {
    // Helper to find floors from the mock surveys list
    final survey = _surveys.firstWhere(
      (s) => s.id == surveyId,
      orElse: () => _surveys.first,
    ); // fallback
    return Right(survey.floors);
  }
}
