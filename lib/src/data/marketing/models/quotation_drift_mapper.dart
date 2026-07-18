import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../domain/marketing/entities/quotation.dart';

class QuotationDriftMapper {
  static Quotation fromDrift(QuotationLocal data) {
    return Quotation(
      id: data.id,
      quotationNumber: data.quotationNumber,
      customerId: data.customerId,
      surveyId: data.surveyId,
      locationId: data.locationId ?? '',
      salesId: data.salesId,
      totalAmount: data.totalAmount,
      taxAmount: data.taxAmount,
      grandTotal: data.grandTotal,
      status: data.status,
      notes: data.notes,
      termsConditions: data.termsConditions,
      termiticide: data.termiticide,
      warrantyYears: data.warrantyYears,
      paymentTerm: data.paymentTerm,
      expiryDate: data.expiryDate,
      quotationDate: data.quotationDate,
      subject: data.subject,
      scopeOfWork: data.scopeOfWork,
      materials: data.materials,
      includeTax: data.includeTax,
      discountPercent: data.discountPercent,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  static QuotationsCompanion toDrift(Quotation quotation) {
    return QuotationsCompanion(
      id: Value(quotation.id),
      quotationNumber: Value(quotation.quotationNumber),
      customerId: Value(quotation.customerId),
      surveyId: Value(quotation.surveyId),
      locationId: Value(quotation.locationId),
      salesId: Value(quotation.salesId),
      totalAmount: Value(quotation.totalAmount),
      taxAmount: Value(quotation.taxAmount),
      grandTotal: Value(quotation.grandTotal),
      status: Value(quotation.status),
      notes: Value(quotation.notes),
      termsConditions: Value(quotation.termsConditions),
      termiticide: Value(quotation.termiticide),
      warrantyYears: Value(quotation.warrantyYears),
      paymentTerm: Value(quotation.paymentTerm),
      expiryDate: Value(quotation.expiryDate),
      quotationDate: Value(quotation.quotationDate),
      subject: Value(quotation.subject),
      scopeOfWork: Value(quotation.scopeOfWork),
      materials: Value(quotation.materials),
      includeTax: Value(quotation.includeTax),
      discountPercent: Value(quotation.discountPercent),
      createdAt: Value(quotation.createdAt),
      updatedAt: Value(DateTime.now()),
      lastSyncedAt: const Value(null),
      isDirty: const Value(true),
    );
  }
}
