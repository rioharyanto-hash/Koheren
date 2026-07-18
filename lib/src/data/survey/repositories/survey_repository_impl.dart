import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/survey/entities/survey_floor.dart';
import '../../../domain/survey/repositories/survey_repository.dart';
import '../datasources/survey_remote_datasource.dart';
import '../models/survey_dto.dart';
import '../models/survey_floor_dto.dart';
import 'package:uuid/uuid.dart';

class SurveyRepositoryImpl implements SurveyRepository {
  final SurveyRemoteDataSource remoteDataSource;

  SurveyRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Survey>>> getSurveys() async {
    try {
      final dtos = await remoteDataSource.getSurveys();

      final surveys = <Survey>[];
      for (final dto in dtos) {
        // We fetch floors sequentially here. In a real app, you might want to fetch all floors at once
        // or join them in the backend query.
        final floorDtos = await remoteDataSource.getFloorsBySurveyId(dto.id);
        final floors = floorDtos.map((f) => f.toEntity()).toList();
        surveys.add(dto.toEntity(floors: floors));
      }
      return Right(surveys);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Survey>>> getSurveysByCustomerId(
    String customerId,
  ) async {
    try {
      // In a real scenario, you'd add a method to RemoteDataSource to fetch by customerId.
      // For simplicity, we filter locally if the remote source doesn't support it.
      // Assuming getSurveys returns all, but it's better to add getSurveysByCustomerId to the data source.
      // Wait, let's check if the remote data source has it. If not, we fetch all and filter.
      final dtos = await remoteDataSource.getSurveys();
      final customerDtos = dtos
          .where((d) => d.customerId == customerId)
          .toList();

      final surveys = <Survey>[];
      for (final dto in customerDtos) {
        final floorDtos = await remoteDataSource.getFloorsBySurveyId(dto.id);
        final floors = floorDtos.map((f) => f.toEntity()).toList();
        surveys.add(dto.toEntity(floors: floors));
      }
      return Right(surveys);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Survey>> getSurveyById(String id) async {
    try {
      final dto = await remoteDataSource.getSurveyById(id);
      final floorDtos = await remoteDataSource.getFloorsBySurveyId(id);
      final floors = floorDtos.map((f) => f.toEntity()).toList();
      return Right(dto.toEntity(floors: floors));
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Survey>> createSurvey(Survey survey) async {
    try {
      final id = const Uuid().v4();
      final newFloors = survey.floors
          .map((f) => f.copyWith(surveyId: id))
          .toList();
      final newSurvey = survey.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        floors: newFloors,
      );

      await remoteDataSource.createSurvey(SurveyDto.fromEntity(newSurvey));

      for (final floor in newFloors) {
        await remoteDataSource.addFloor(SurveyFloorDto.fromEntity(floor));
      }

      return Right(newSurvey);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Survey>> updateSurvey(Survey survey) async {
    try {
      final updatedSurvey = survey.copyWith(updatedAt: DateTime.now());
      await remoteDataSource.updateSurvey(SurveyDto.fromEntity(updatedSurvey));

      // Update floors. Naive approach: try update, if fail, add.
      for (final floor in updatedSurvey.floors) {
        final floorDto = SurveyFloorDto.fromEntity(floor);
        try {
          await remoteDataSource.updateFloor(floorDto);
        } catch (_) {
          await remoteDataSource.addFloor(floorDto);
        }
      }

      return Right(updatedSurvey);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteSurvey(String id) async {
    try {
      await remoteDataSource.deleteSurvey(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, SurveyFloor>> addFloor(SurveyFloor floor) async {
    try {
      final id = const Uuid().v4();
      final newFloor = floor.copyWith(id: id, createdAt: DateTime.now());
      final dto = await remoteDataSource.addFloor(
        SurveyFloorDto.fromEntity(newFloor),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, SurveyFloor>> updateFloor(SurveyFloor floor) async {
    try {
      final dto = await remoteDataSource.updateFloor(
        SurveyFloorDto.fromEntity(floor),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteFloor(String floorId) async {
    try {
      await remoteDataSource.deleteFloor(floorId);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SurveyFloor>>> getFloorsBySurveyId(
    String surveyId,
  ) async {
    try {
      final dtos = await remoteDataSource.getFloorsBySurveyId(surveyId);
      return Right(dtos.map((f) => f.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }
}
