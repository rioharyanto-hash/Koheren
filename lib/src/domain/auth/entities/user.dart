/// User Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

enum UserRole { admin, sales, surveyor, technician }

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isSales => role == UserRole.sales;
  bool get isSurveyor => role == UserRole.surveyor;
  bool get isTechnician => role == UserRole.technician;

  @override
  List<Object?> get props => [id, name, email, role, avatarUrl, createdAt];
}
