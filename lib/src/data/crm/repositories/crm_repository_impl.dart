import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart';
import '../../../domain/crm/repositories/crm_repository.dart';
import '../datasources/crm_remote_datasource.dart';
import '../models/customer_dto.dart';
import '../models/location_dto.dart';
import 'package:uuid/uuid.dart';

class CrmRepositoryImpl implements CrmRepository {
  final CrmRemoteDataSource remoteDataSource;

  CrmRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Customer>>> getCustomers() async {
    try {
      final dtos = await remoteDataSource.getCustomers();
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> getCustomerById(String id) async {
    try {
      final dto = await remoteDataSource.getCustomerById(id);
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> createCustomer(Customer customer) async {
    try {
      final id = const Uuid().v4();
      final newCustomer = customer.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final dto = await remoteDataSource.createCustomer(
        CustomerDto.fromEntity(newCustomer),
      );

      for (var loc in customer.locations) {
        final locWithCustId = loc.copyWith(customerId: id);
        await remoteDataSource.addLocation(
          CustomerLocationDto.fromEntity(locWithCustId),
        );
      }

      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> updateCustomer(Customer customer) async {
    try {
      final updatedCustomer = customer.copyWith(updatedAt: DateTime.now());
      final dto = await remoteDataSource.updateCustomer(
        CustomerDto.fromEntity(updatedCustomer),
      );

      final existingLocations = await remoteDataSource.getLocationsByCustomerId(
        customer.id,
      );
      final existingIds = existingLocations.map((e) => e.id).toSet();
      final currentIds = customer.locations.map((e) => e.id).toSet();

      final toDelete = existingIds.difference(currentIds);
      for (var id in toDelete) {
        await remoteDataSource.deleteLocation(id);
      }

      for (var loc in customer.locations) {
        final locWithCustId = loc.copyWith(customerId: customer.id);
        if (existingIds.contains(loc.id)) {
          await remoteDataSource.updateLocation(
            CustomerLocationDto.fromEntity(locWithCustId),
          );
        } else {
          await remoteDataSource.addLocation(
            CustomerLocationDto.fromEntity(locWithCustId),
          );
        }
      }

      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCustomer(String id) async {
    try {
      await remoteDataSource.deleteCustomer(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CustomerLocation>>> getLocationsByCustomerId(
    String customerId,
  ) async {
    try {
      final dtos = await remoteDataSource.getLocationsByCustomerId(customerId);
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerLocation>> addLocation(
    CustomerLocation location,
  ) async {
    try {
      final id = const Uuid().v4();
      final newLocation = location.copyWith(id: id, createdAt: DateTime.now());
      final dto = await remoteDataSource.addLocation(
        CustomerLocationDto.fromEntity(newLocation),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerLocation>> updateLocation(
    CustomerLocation location,
  ) async {
    try {
      final dto = await remoteDataSource.updateLocation(
        CustomerLocationDto.fromEntity(location),
      );
      return Right(dto.toEntity());
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteLocation(String id) async {
    try {
      await remoteDataSource.deleteLocation(id);
      return const Right(unit);
    } catch (e) {
      return Left(SupabaseFailure(message: e.toString()));
    }
  }
}
