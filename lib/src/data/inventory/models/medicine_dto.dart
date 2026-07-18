import '../../../domain/inventory/entities/medicine.dart';

class MedicineDto {
  final String id;
  final String name;
  final String unit;
  final double currentStock;
  final double minStock;
  final double pricePerUnit;
  final DateTime createdAt;
  final DateTime updatedAt;

  MedicineDto({
    required this.id,
    required this.name,
    required this.unit,
    required this.currentStock,
    required this.minStock,
    required this.pricePerUnit,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicineDto.fromJson(Map<String, dynamic> json) {
    return MedicineDto(
      id: json['id'],
      name: json['name'],
      unit: json['unit'],
      currentStock: (json['current_stock'] as num).toDouble(),
      minStock: (json['min_stock'] as num).toDouble(),
      pricePerUnit: (json['price_per_unit'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'unit': unit,
      'current_stock': currentStock,
      'min_stock': minStock,
      'price_per_unit': pricePerUnit,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Medicine toEntity() {
    return Medicine(
      id: id,
      name: name,
      unit: unit,
      currentStock: currentStock,
      minStock: minStock,
      pricePerUnit: pricePerUnit,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static MedicineDto fromEntity(Medicine medicine) {
    return MedicineDto(
      id: medicine.id,
      name: medicine.name,
      unit: medicine.unit,
      currentStock: medicine.currentStock,
      minStock: medicine.minStock,
      pricePerUnit: medicine.pricePerUnit,
      createdAt: medicine.createdAt,
      updatedAt: medicine.updatedAt,
    );
  }
}
