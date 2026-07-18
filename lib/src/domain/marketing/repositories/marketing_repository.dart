/// Marketing Repository Interface
library;

import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/quotation.dart';

abstract class MarketingRepository {
  Future<Either<Failure, List<Quotation>>> getQuotations();
  Future<Either<Failure, Quotation>> getQuotationById(String id);
  Future<Either<Failure, Quotation>> createQuotation(Quotation quotation);
  Future<Either<Failure, Quotation>> updateQuotation(Quotation quotation);
  Future<Either<Failure, Unit>> deleteQuotation(String id);
  Future<Either<Failure, String>> generateNextQuotationNumber(
    String type,
    DateTime date,
  );
}
