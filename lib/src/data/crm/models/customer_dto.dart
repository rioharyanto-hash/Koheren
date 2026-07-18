/// Customer DTO - Data Transfer Object for Supabase
library;

import '../../../domain/crm/entities/customer.dart';
import 'location_dto.dart';

class CustomerDto {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? companyName;
  final String? marketingPic;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<CustomerLocationDto> locations;

  const CustomerDto({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.companyName,
    this.marketingPic,
    required this.createdAt,
    required this.updatedAt,
    this.locations = const [],
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) {
    final locList = json['locations'] as List?;
    final parsedLocations =
        locList?.map((e) => CustomerLocationDto.fromJson(e)).toList() ?? [];

    return CustomerDto(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      companyName: json['company_name'] as String?,
      marketingPic: json['marketing_pic'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      locations: parsedLocations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'company_name': companyName,
      'marketing_pic': marketingPic,
    };
  }

  Customer toEntity() {
    return Customer(
      id: id,
      name: name,
      phone: phone,
      email: email,
      companyName: companyName,
      marketingPic: marketingPic,
      locations: locations.map((e) => e.toEntity()).toList(),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory CustomerDto.fromEntity(Customer entity) {
    return CustomerDto(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      email: entity.email,
      companyName: entity.companyName,
      marketingPic: entity.marketingPic,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
