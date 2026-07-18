import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../../core/error/failures.dart';
import '../../../domain/operations/entities/spk.dart';
import '../../../domain/operations/repositories/spk_repository.dart';

class MockSpkRepositoryImpl implements SpkRepository {
  final List<Spk> _spks = [
    Spk(
      id: 'mock-spk-1',
      spkNumber: 'SPK-001/XI/2025',
      quotationId: 'mock-quote-1',
      customerId: 'mock-customer-1',
      surveyId: 'mock-survey-1',
      scheduleDate: DateTime.now().add(const Duration(days: 2)),
      status: 'scheduled',
      notes: 'Harap bawa tangga tinggi',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now(),
    ),
    Spk(
      id: 'mock-spk-2',
      spkNumber: 'SPK-002/XI/2025',
      quotationId: 'mock-quote-2',
      customerId: 'mock-customer-2',
      surveyId: 'mock-survey-2',
      scheduleDate: DateTime.now().add(const Duration(days: 5)),
      status: 'pending',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  @override
  Future<Either<Failure, List<Spk>>> getSpks() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Right(_spks);
  }

  @override
  Future<Either<Failure, Spk>> getSpkById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final spk = _spks.firstWhere((element) => element.id == id);
      return Right(spk);
    } catch (e) {
      return const Left(SupabaseFailure(message: 'SPK not found'));
    }
  }

  @override
  Future<Either<Failure, Spk>> createSpk(Spk spk) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final newSpk = spk.copyWith(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _spks.add(newSpk);
    return Right(newSpk);
  }

  @override
  Future<Either<Failure, Spk>> updateSpk(Spk spk) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final index = _spks.indexWhere((s) => s.id == spk.id);
    if (index != -1) {
      _spks[index] = spk.copyWith(updatedAt: DateTime.now());
      return Right(_spks[index]);
    }
    return const Left(SupabaseFailure(message: 'SPK not found for update'));
  }

  @override
  Future<Either<Failure, Unit>> deleteSpk(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _spks.removeWhere((s) => s.id == id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<Spk>>> getSpksByTechnician(
    String technicianId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Right(_spks.where((s) => s.technicianId == technicianId).toList());
  }
}
