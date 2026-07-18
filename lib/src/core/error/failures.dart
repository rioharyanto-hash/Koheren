/// Base failure classes for error handling
library;

import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Failure for server/network related errors
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Failure for local database errors (Drift/SQLite)
class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.message, super.code});
}

/// Failure for Supabase specific errors
class SupabaseFailure extends Failure {
  const SupabaseFailure({required super.message, super.code});
}

/// Failure for cache/local storage errors
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

/// Failure for validation errors
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

/// Failure when no internet connection
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection',
    super.code = 'NETWORK_ERROR',
  });
}
