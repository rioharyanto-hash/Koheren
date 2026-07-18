import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/finance/entities/invoice.dart';
import '../../../domain/finance/repositories/finance_repository.dart';
import '../datasources/finance_remote_datasource.dart';
import '../models/invoice_dto.dart';
import 'package:uuid/uuid.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final FinanceRemoteDataSource remoteDataSource;

  FinanceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Invoice>>> getInvoices() async {
    try {
      final dtos = await remoteDataSource.getInvoices();
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Invoice>> getInvoiceById(String id) async {
    try {
      final dto = await remoteDataSource.getInvoiceById(id);
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Invoice>> createInvoice(Invoice invoice) async {
    try {
      final id = const Uuid().v4();
      final newInvoice = invoice.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final dto = await remoteDataSource.createInvoice(
        InvoiceDto.fromEntity(newInvoice),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Invoice>> updateInvoice(Invoice invoice) async {
    try {
      final updatedInvoice = invoice.copyWith(updatedAt: DateTime.now());
      final dto = await remoteDataSource.updateInvoice(
        InvoiceDto.fromEntity(updatedInvoice),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteInvoice(String id) async {
    try {
      await remoteDataSource.deleteInvoice(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }
}
