/// Invoice Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

class Invoice extends Equatable {
  final String id;
  final String? quotationId;
  final String locationId;
  final String invoiceNumber;
  final double totalAmount;
  final double taxAmount;
  final double grandTotal;
  final String status;
  final DateTime? dueDate;
  final DateTime? paidAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Invoice({
    required this.id,
    this.quotationId,
    required this.locationId,
    required this.invoiceNumber,
    this.totalAmount = 0,
    this.taxAmount = 0,
    this.grandTotal = 0,
    this.status = 'unpaid',
    this.dueDate,
    this.paidAt,
    required this.createdAt,
    required this.updatedAt,
  });

  Invoice copyWith({
    String? id,
    String? quotationId,
    String? locationId,
    String? invoiceNumber,
    double? totalAmount,
    double? taxAmount,
    double? grandTotal,
    String? status,
    DateTime? dueDate,
    DateTime? paidAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      quotationId: quotationId ?? this.quotationId,
      locationId: locationId ?? this.locationId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      totalAmount: totalAmount ?? this.totalAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    quotationId,
    locationId,
    invoiceNumber,
    totalAmount,
    taxAmount,
    grandTotal,
    status,
    dueDate,
    paidAt,
    createdAt,
    updatedAt,
  ];
}
