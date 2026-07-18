/// Customer Location DTO - Data Transfer Object for Supabase
library;

import '../../../domain/crm/entities/location.dart';

class CustomerLocationDto {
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

  const CustomerLocationDto({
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

  factory CustomerLocationDto.fromJson(Map<String, dynamic> json) {
    return CustomerLocationDto(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      address: json['address'] as String,
      city: json['city'] as String?,
      buildingType: json['building_type'] as String?,
      totalFloors: json['total_floors'] as int? ?? 1,
      notes: json['notes'] as String?,
      contactPerson: json['contact_person'] as String?,
      contactPhone: json['contact_phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'address': address,
      'city': city,
      'building_type': buildingType,
      'total_floors': totalFloors,
      'notes': notes,
      'contact_person': contactPerson,
      'contact_phone': contactPhone,
    };
  }

  CustomerLocation toEntity() {
    return CustomerLocation(
      id: id,
      customerId: customerId,
      address: address,
      city: city,
      buildingType: buildingType,
      totalFloors: totalFloors,
      notes: notes,
      contactPerson: contactPerson,
      contactPhone: contactPhone,
      createdAt: createdAt,
    );
  }

  factory CustomerLocationDto.fromEntity(CustomerLocation entity) {
    return CustomerLocationDto(
      id: entity.id,
      customerId: entity.customerId,
      address: entity.address,
      city: entity.city,
      buildingType: entity.buildingType,
      totalFloors: entity.totalFloors,
      notes: entity.notes,
      contactPerson: entity.contactPerson,
      contactPhone: entity.contactPhone,
      createdAt: entity.createdAt,
    );
  }
}
