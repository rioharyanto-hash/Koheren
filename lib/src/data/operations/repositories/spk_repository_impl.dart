import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/operations/entities/spk.dart';
import '../../../domain/operations/repositories/spk_repository.dart';
import '../datasources/spk_remote_datasource.dart';
import '../models/spk_dto.dart';
import 'package:uuid/uuid.dart';

class SpkRepositoryImpl implements SpkRepository {
  final SpkRemoteDataSource remoteDataSource;

  SpkRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Spk>>> getSpks() async {
    try {
      final dtos = await remoteDataSource.getSpks();
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Spk>> getSpkById(String id) async {
    try {
      final dto = await remoteDataSource.getSpkById(id);
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Spk>> createSpk(Spk spk) async {
    try {
      final id = const Uuid().v4();
      final newSpk = spk.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final dto = await remoteDataSource.createSpk(SpkDto.fromEntity(newSpk));
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Spk>> updateSpk(Spk spk) async {
    try {
      final updatedSpk = spk.copyWith(updatedAt: DateTime.now());
      final dto = await remoteDataSource.updateSpk(
        SpkDto.fromEntity(updatedSpk),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteSpk(String id) async {
    try {
      await remoteDataSource.deleteSpk(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Spk>>> getSpksByTechnician(
    String technicianId,
  ) async {
    try {
      final dtos = await remoteDataSource.getSpksByTechnician(technicianId);
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }
}
