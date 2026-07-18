/// Mock Auth Repository Implementation
library;

import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/auth/entities/user.dart';
import '../../../domain/auth/repositories/auth_repository.dart';

class MockAuthRepositoryImpl implements AuthRepository {
  User? _currentUser;

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'admin@test.com' && password == 'password') {
      _currentUser = User(
        id: 'admin-1',
        name: 'Admin User',
        email: email,
        role: UserRole.admin,
        createdAt: DateTime.now(),
      );
      return Right(_currentUser!);
    } else if (email == 'sales@test.com' && password == 'password') {
      _currentUser = User(
        id: 'sales-1',
        name: 'Sales Rep',
        email: email,
        role: UserRole.sales,
        createdAt: DateTime.now(),
      );
      return Right(_currentUser!);
    } else if (email == 'survey@test.com' && password == 'password') {
      _currentUser = User(
        id: 'survey-1',
        name: 'Field Surveyor',
        email: email,
        role: UserRole.surveyor,
        createdAt: DateTime.now(),
      );
      return Right(_currentUser!);
    }

    return const Left(ServerFailure(message: 'Invalid email or password'));
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    _currentUser = null;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    if (_currentUser != null) {
      return Right(_currentUser!);
    }
    return const Left(CacheFailure(message: 'No user logged in'));
  }
}
