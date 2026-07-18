/// Quotation DTO - Data Transfer Object for Supabase
library;

import '../../../domain/marketing/entities/quotation.dart';

class QuotationDto {
  final String id;
  final String quotationNumber;
  final String? customerId;
  final String? surveyId;
  final String locationId;
  final String? salesId;
  final double totalAmount;
  final double taxAmount;
  final double grandTotal;
  final String status;
  final String? notes;
  final String? termsConditions;
  final String termiticide;
  final int warrantyYears;
  final String? paymentTerm;

  // NEW Fields
  final DateTime? quotationDate;
  final String? subject;
  final String? scopeOfWork;
  final String? materials;
  final bool includeTax;
  final double discountPercent;

  final DateTime? expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const QuotationDto({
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
    this.termiticide = 'Premise 200 SL',
    this.warrantyYears = 3,
    this.paymentTerm,
    this.quotationDate,
    this.subject,
    this.scopeOfWork,
    this.materials,
    this.includeTax = true,
    this.discountPercent = 10.0,
    this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuotationDto.fromJson(Map<String, dynamic> json) {
    return QuotationDto(
      id: json['id'] as String,
      quotationNumber: json['quotation_number'] as String? ?? '',
      customerId: json['customer_id'] as String?,
      surveyId: json['survey_id'] as String?,
      locationId: json['location_id'] as String,
      salesId: json['sales_id'] as String?,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grand_total'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'draft',
      notes: json['notes'] as String?,
      termsConditions: json['terms_conditions'] as String?,
      termiticide: json['termiticide'] as String? ?? 'Premise 200 SL',
      warrantyYears: (json['warranty_years'] as num?)?.toInt() ?? 3,
      paymentTerm: json['payment_term'] as String?,
      quotationDate: json['quotation_date'] != null
          ? DateTime.parse(json['quotation_date'] as String)
          : null,
      subject: json['subject'] as String?,
      scopeOfWork: json['scope_of_work'] as String?,
      materials: json['materials'] as String?,
      includeTax: json['include_tax'] as bool? ?? true,
      discountPercent: (json['discount_percent'] as num?)?.toDouble() ?? 10.0,
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quotation_number': quotationNumber,
      'customer_id': customerId,
      'survey_id': surveyId,
      'location_id': locationId,
      'sales_id': salesId,
      'total_amount': totalAmount,
      'tax_amount': taxAmount,
      'grand_total': grandTotal,
      'status': status,
      'notes': notes,
      'terms_conditions': termsConditions,
      'termiticide': termiticide,
      'warranty_years': warrantyYears,
      'payment_term': paymentTerm,
      'quotation_date': quotationDate?.toIso8601String(),
      'subject': subject,
      'scope_of_work': scopeOfWork,
      'materials': materials,
      'include_tax': includeTax,
      'discount_percent': discountPercent,
      'expiry_date': expiryDate?.toIso8601String(),
    };
  }

  Quotation toEntity() {
    return Quotation(
      id: id,
      quotationNumber: quotationNumber,
      customerId: customerId,
      surveyId: surveyId,
      locationId: locationId,
      salesId: salesId,
      totalAmount: totalAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      status: status,
      notes: notes,
      termsConditions: termsConditions,
      termiticide: termiticide,
      warrantyYears: warrantyYears,
      paymentTerm: paymentTerm,
      quotationDate: quotationDate,
      subject: subject,
      scopeOfWork: scopeOfWork,
      materials: materials,
      includeTax: includeTax,
      discountPercent: discountPercent,
      expiryDate: expiryDate,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory QuotationDto.fromEntity(Quotation entity) {
    return QuotationDto(
      id: entity.id,
      quotationNumber: entity.quotationNumber,
      customerId: entity.customerId,
      surveyId: entity.surveyId,
      locationId: entity.locationId,
      salesId: entity.salesId,
      totalAmount: entity.totalAmount,
      taxAmount: entity.taxAmount,
      grandTotal: entity.grandTotal,
      status: entity.status,
      notes: entity.notes,
      termsConditions: entity.termsConditions,
      termiticide: entity.termiticide,
      warrantyYears: entity.warrantyYears,
      paymentTerm: entity.paymentTerm,
      quotationDate: entity.quotationDate,
      subject: entity.subject,
      scopeOfWork: entity.scopeOfWork,
      materials: entity.materials,
      includeTax: entity.includeTax,
      discountPercent: entity.discountPercent,
      expiryDate: entity.expiryDate,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
