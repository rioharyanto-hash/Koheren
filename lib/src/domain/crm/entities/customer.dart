/// Customer Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';
import 'location.dart';

class Customer extends Equatable {
  final String id;
  final String name;
  final String type;
  final String? phone;
  final String? email;
  final String? companyName;
  final String? marketingPic;
  final List<String> pics;
  final List<CustomerLocation> locations;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Customer({
    required this.id,
    required this.name,
    this.type = 'Pribadi',
    this.phone,
    this.email,
    this.companyName,
    this.marketingPic,
    this.pics = const [],
    this.locations = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Customer copyWith({
    String? id,
    String? name,
    String? type,
    String? phone,
    String? email,
    String? companyName,
    String? marketingPic,
    List<String>? pics,
    List<CustomerLocation>? locations,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      companyName: companyName ?? this.companyName,
      marketingPic: marketingPic ?? this.marketingPic,
      pics: pics ?? this.pics,
      locations: locations ?? this.locations,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    phone,
    email,
    companyName,
    marketingPic,
    pics,
    locations,
    createdAt,
    updatedAt,
  ];
}
