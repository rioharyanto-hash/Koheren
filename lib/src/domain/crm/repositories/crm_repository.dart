/// CRM Repository Interface
library;

import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/customer.dart';
import '../entities/location.dart';

abstract class CrmRepository {
  Future<Either<Failure, List<Customer>>> getCustomers();
  Future<Either<Failure, Customer>> getCustomerById(String id);
  Future<Either<Failure, Customer>> createCustomer(Customer customer);
  Future<Either<Failure, Customer>> updateCustomer(Customer customer);
  Future<Either<Failure, Unit>> deleteCustomer(String id);

  Future<Either<Failure, List<CustomerLocation>>> getLocationsByCustomerId(
    String customerId,
  );
  Future<Either<Failure, CustomerLocation>> addLocation(
    CustomerLocation location,
  );
  Future<Either<Failure, CustomerLocation>> updateLocation(
    CustomerLocation location,
  );
  Future<Either<Failure, Unit>> deleteLocation(String id);
}
