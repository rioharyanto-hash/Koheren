import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../domain/operations/entities/spk.dart';

class SpkDto {
  final String id;
  final String spkNumber;
  final String quotationId;
  final String customerId;
  final String surveyId;
  final String? technicianId;
  final DateTime scheduleDate;
  final String status;
  final String? notes;
  final String? paymentMethod;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SpkDto({
    required this.id,
    required this.spkNumber,
    required this.quotationId,
    required this.customerId,
    required this.surveyId,
    this.technicianId,
    required this.scheduleDate,
    required this.status,
    this.notes,
    this.paymentMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SpkDto.fromEntity(Spk spk) {
    return SpkDto(
      id: spk.id,
      spkNumber: spk.spkNumber,
      quotationId: spk.quotationId,
      customerId: spk.customerId,
      surveyId: spk.surveyId,
      technicianId: spk.technicianId,
      scheduleDate: spk.scheduleDate,
      status: spk.status,
      notes: spk.notes,
      paymentMethod: spk.paymentMethod,
      createdAt: spk.createdAt,
      updatedAt: spk.updatedAt,
    );
  }

  Spk toEntity() {
    return Spk(
      id: id,
      spkNumber: spkNumber,
      quotationId: quotationId,
      customerId: customerId,
      surveyId: surveyId,
      technicianId: technicianId,
      scheduleDate: scheduleDate,
      status: status,
      notes: notes,
      paymentMethod: paymentMethod,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory SpkDto.fromJson(Map<String, dynamic> json) {
    return SpkDto(
      id: json['id'],
      spkNumber: json['spk_number'],
      quotationId: json['quotation_id'],
      customerId: json['customer_id'],
      surveyId: json['survey_id'],
      technicianId: json['technician_id'],
      scheduleDate: DateTime.parse(json['schedule_date']),
      status: json['status'],
      notes: json['notes'],
      paymentMethod: json['payment_method'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'spk_number': spkNumber,
      'quotation_id': quotationId,
      'customer_id': customerId,
      'survey_id': surveyId,
      'technician_id': technicianId,
      'schedule_date': scheduleDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'payment_method': paymentMethod,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Drift helpers if needed, but SpkDriftMapper handles it usually.
  // Including for completeness if we decide to use DTOs in mapper logic.
  static Spk fromDrift(SpkLocal data) {
    return Spk(
      id: data.id,
      spkNumber: data.spkNumber,
      quotationId: data.quotationId,
      customerId: data.customerId,
      surveyId: data.surveyId,
      technicianId: data.technicianId,
      scheduleDate: data.scheduleDate,
      status: data.status,
      notes: data.notes,
      paymentMethod: data.paymentMethod,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  static SpksCompanion toDrift(Spk spk) {
    return SpksCompanion(
      id: Value(spk.id),
      spkNumber: Value(spk.spkNumber),
      quotationId: Value(spk.quotationId),
      customerId: Value(spk.customerId),
      surveyId: Value(spk.surveyId),
      technicianId: Value(spk.technicianId),
      scheduleDate: Value(spk.scheduleDate),
      status: Value(spk.status),
      notes: Value(spk.notes),
      createdAt: Value(spk.createdAt),
      updatedAt: Value(DateTime.now()),
      lastSyncedAt: const Value(null),
      isDirty: const Value(true),
    );
  }
}
