/// Quotation Entity - Pure Dart
library;

import 'package:equatable/equatable.dart';

class Quotation extends Equatable {
  final String id;
  final String quotationNumber;
  final String? customerId;
  final String? surveyId;
  final String locationId;
  final String? salesId; // Added for Access Control
  final double totalAmount;
  final double taxAmount;
  final double grandTotal;
  final String status;
  final String? notes;
  final String? termsConditions;
  // PDF Generation Fields
  final String termiticide;
  final int warrantyYears;
  final String? paymentTerm;

  // NEW Fields based on requirements
  final DateTime? quotationDate;
  final String? subject; // "Surat Penawaran Termite Control"
  final String? scopeOfWork;
  final String? materials;
  final bool includeTax;
  final double discountPercent;

  final DateTime? expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Quotation({
    required this.id,
    required this.quotationNumber,
    this.customerId,
    this.surveyId,
    required this.locationId,
    this.salesId,
    this.totalAmount = 0,
    this.taxAmount = 0,
    this.grandTotal = 0,
    this.status = 'draft',
    this.notes,
    this.termsConditions,
    this.termiticide =
        'PREMISE 200 SL buatan ENVU\nBahan Aktif : Imidakloprid 200 g/L.\nKonsentrasi : 2,5 cc / liter air.',
    this.warrantyYears = 3,
    this.paymentTerm,
    this.quotationDate,
    this.subject,
    this.scopeOfWork,
    this.materials,
    this.includeTax = false,
    this.discountPercent = 10.0,
    this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
  });

  Quotation copyWith({
    String? id,
    String? quotationNumber,
    String? customerId,
    String? surveyId,
    String? locationId,
    String? salesId,
    double? totalAmount,
    double? taxAmount,
    double? grandTotal,
    String? status,
    String? notes,
    String? termsConditions,
    String? termiticide,
    int? warrantyYears,
    String? paymentTerm,
    DateTime? quotationDate,
    String? subject,
    String? scopeOfWork,
    String? materials,
    bool? includeTax,
    double? discountPercent,
    DateTime? expiryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Quotation(
      id: id ?? this.id,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      customerId: customerId ?? this.customerId,
      surveyId: surveyId ?? this.surveyId,
      locationId: locationId ?? this.locationId,
      salesId: salesId ?? this.salesId,
      totalAmount: totalAmount ?? this.totalAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      termsConditions: termsConditions ?? this.termsConditions,
      termiticide: termiticide ?? this.termiticide,
      warrantyYears: warrantyYears ?? this.warrantyYears,
      paymentTerm: paymentTerm ?? this.paymentTerm,
      quotationDate: quotationDate ?? this.quotationDate,
      subject: subject ?? this.subject,
      scopeOfWork: scopeOfWork ?? this.scopeOfWork,
      materials: materials ?? this.materials,
      includeTax: includeTax ?? this.includeTax,
      discountPercent: discountPercent ?? this.discountPercent,
      expiryDate: expiryDate ?? this.expiryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    quotationNumber,
    customerId,
    surveyId,
    locationId,
    salesId,
    totalAmount,
    taxAmount,
    grandTotal,
    status,
    notes,
    termsConditions,
    termiticide,
    warrantyYears,
    paymentTerm,
    quotationDate,
    subject,
    scopeOfWork,
    materials,
    includeTax,
    discountPercent,
    expiryDate,
    createdAt,
    updatedAt,
  ];
}
