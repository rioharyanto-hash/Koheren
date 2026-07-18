/// SPK Repository Interface
library;

import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/spk.dart';

abstract class SpkRepository {
  Future<Either<Failure, List<Spk>>> getSpks();
  Future<Either<Failure, Spk>> getSpkById(String id);
  Future<Either<Failure, Spk>> createSpk(Spk spk);
  Future<Either<Failure, Spk>> updateSpk(Spk spk);
  Future<Either<Failure, Unit>> deleteSpk(String id);
  Future<Either<Failure, List<Spk>>> getSpksByTechnician(String technicianId);
}
