import '../../../domain/finance/entities/invoice.dart';

class InvoiceDto {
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

  InvoiceDto({
    required this.id,
    this.quotationId,
    required this.locationId,
    required this.invoiceNumber,
    required this.totalAmount,
    required this.taxAmount,
    required this.grandTotal,
    required this.status,
    this.dueDate,
    this.paidAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InvoiceDto.fromJson(Map<String, dynamic> json) {
    return InvoiceDto(
      id: json['id'],
      quotationId: json['quotation_id'],
      locationId: json['location_id'],
      invoiceNumber: json['invoice_number'],
      totalAmount: (json['total_amount'] as num).toDouble(),
      taxAmount: (json['tax_amount'] as num).toDouble(),
      grandTotal: (json['grand_total'] as num).toDouble(),
      status: json['status'],
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : null,
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quotation_id': quotationId,
      'location_id': locationId,
      'invoice_number': invoiceNumber,
      'total_amount': totalAmount,
      'tax_amount': taxAmount,
      'grand_total': grandTotal,
      'status': status,
      'due_date': dueDate?.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Invoice toEntity() {
    return Invoice(
      id: id,
      quotationId: quotationId,
      locationId: locationId,
      invoiceNumber: invoiceNumber,
      totalAmount: totalAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      status: status,
      dueDate: dueDate,
      paidAt: paidAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static InvoiceDto fromEntity(Invoice invoice) {
    return InvoiceDto(
      id: invoice.id,
      quotationId: invoice.quotationId,
      locationId: invoice.locationId,
      invoiceNumber: invoice.invoiceNumber,
      totalAmount: invoice.totalAmount,
      taxAmount: invoice.taxAmount,
      grandTotal: invoice.grandTotal,
      status: invoice.status,
      dueDate: invoice.dueDate,
      paidAt: invoice.paidAt,
      createdAt: invoice.createdAt,
      updatedAt: invoice.updatedAt,
    );
  }
}
