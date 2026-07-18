import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/marketing/repositories/marketing_repository.dart';
import '../datasources/marketing_remote_datasource.dart';
import '../models/quotation_dto.dart';
import 'package:uuid/uuid.dart';

class MarketingRepositoryImpl implements MarketingRepository {
  final MarketingRemoteDataSource remoteDataSource;

  MarketingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Quotation>>> getQuotations() async {
    try {
      final dtos = await remoteDataSource.getQuotations();
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Quotation>> getQuotationById(String id) async {
    try {
      final dto = await remoteDataSource.getQuotationById(id);
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Quotation>> createQuotation(
    Quotation quotation,
  ) async {
    try {
      final id = const Uuid().v4();
      final newQuotation = quotation.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final dto = await remoteDataSource.createQuotation(
        QuotationDto.fromEntity(newQuotation),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Quotation>> updateQuotation(
    Quotation quotation,
  ) async {
    try {
      final updatedQuotation = quotation.copyWith(updatedAt: DateTime.now());
      final dto = await remoteDataSource.updateQuotation(
        QuotationDto.fromEntity(updatedQuotation),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteQuotation(String id) async {
    try {
      await remoteDataSource.deleteQuotation(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> generateNextQuotationNumber(
    String type,
    DateTime date,
  ) async {
    try {
      final year = date.year;
      final month = date.month;
      final maxSeq = await remoteDataSource.getLatestQuotationSequence(
        type,
        month,
        year,
      );

      final nextSeq = maxSeq + 1;
      final seqStr = nextSeq.toString().padLeft(3, '0');
      final monthStr = month.toString().padLeft(2, '0');
      final yearStr = year.toString();

      return Right('$seqStr/$type/$monthStr/$yearStr');
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }
}
