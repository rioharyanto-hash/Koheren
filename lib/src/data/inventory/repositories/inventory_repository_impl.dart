import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/inventory/entities/medicine.dart';
import '../../../domain/inventory/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_datasource.dart';
import '../models/medicine_dto.dart';
import 'package:uuid/uuid.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource remoteDataSource;

  InventoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Medicine>>> getMedicines() async {
    try {
      final dtos = await remoteDataSource.getMedicines();
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Medicine>> getMedicineById(String id) async {
    try {
      final dto = await remoteDataSource.getMedicineById(id);
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Medicine>> createMedicine(Medicine medicine) async {
    try {
      final id = const Uuid().v4();
      final newMedicine = medicine.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final dto = await remoteDataSource.createMedicine(
        MedicineDto.fromEntity(newMedicine),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Medicine>> updateMedicine(Medicine medicine) async {
    try {
      final updatedMedicine = medicine.copyWith(updatedAt: DateTime.now());
      final dto = await remoteDataSource.updateMedicine(
        MedicineDto.fromEntity(updatedMedicine),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteMedicine(String id) async {
    try {
      await remoteDataSource.deleteMedicine(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }
}
