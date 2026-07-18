/// Medicine Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

class Medicine extends Equatable {
  final String id;
  final String name;
  final String unit;
  final double currentStock;
  final double minStock;
  final double pricePerUnit;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Medicine({
    required this.id,
    required this.name,
    required this.unit,
    this.currentStock = 0,
    this.minStock = 0,
    this.pricePerUnit = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  Medicine copyWith({
    String? id,
    String? name,
    String? unit,
    double? currentStock,
    double? minStock,
    double? pricePerUnit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      minStock: minStock ?? this.minStock,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    unit,
    currentStock,
    minStock,
    pricePerUnit,
    createdAt,
    updatedAt,
  ];
}
