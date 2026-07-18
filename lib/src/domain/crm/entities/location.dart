/// Customer Location Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

class CustomerLocation extends Equatable {
  final String id;
  final String customerId;
  final String address;
  final String? city;
  final String? buildingType;
  final int totalFloors;
  final String? notes;
  final String? contactPerson;
  final String? contactPhone;
  final DateTime createdAt;

  const CustomerLocation({
    required this.id,
    required this.customerId,
    required this.address,
    this.city,
    this.buildingType,
    this.totalFloors = 1,
    this.notes,
    this.contactPerson,
    this.contactPhone,
    required this.createdAt,
  });

  CustomerLocation copyWith({
    String? id,
    String? customerId,
    String? address,
    String? city,
    String? buildingType,
    int? totalFloors,
    String? notes,
    String? contactPerson,
    String? contactPhone,
    DateTime? createdAt,
  }) {
    return CustomerLocation(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      address: address ?? this.address,
      city: city ?? this.city,
      buildingType: buildingType ?? this.buildingType,
      totalFloors: totalFloors ?? this.totalFloors,
      notes: notes ?? this.notes,
      contactPerson: contactPerson ?? this.contactPerson,
      contactPhone: contactPhone ?? this.contactPhone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    customerId,
    address,
    city,
    buildingType,
    totalFloors,
    notes,
    contactPerson,
    contactPhone,
    createdAt,
  ];
}
