/// Finance Repository Interface
library;

import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/invoice.dart';

abstract class FinanceRepository {
  Future<Either<Failure, List<Invoice>>> getInvoices();
  Future<Either<Failure, Invoice>> getInvoiceById(String id);
  Future<Either<Failure, Invoice>> createInvoice(Invoice invoice);
  Future<Either<Failure, Invoice>> updateInvoice(Invoice invoice);
  Future<Either<Failure, Unit>> deleteInvoice(String id);
}
