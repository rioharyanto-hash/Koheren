/// Inventory Repository Interface
library;

import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/medicine.dart';

abstract class InventoryRepository {
  Future<Either<Failure, List<Medicine>>> getMedicines();
  Future<Either<Failure, Medicine>> getMedicineById(String id);
  Future<Either<Failure, Medicine>> createMedicine(Medicine medicine);
  Future<Either<Failure, Medicine>> updateMedicine(Medicine medicine);
  Future<Either<Failure, Unit>> deleteMedicine(String id);
}
