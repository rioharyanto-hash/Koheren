/// SPK (Surat Perintah Kerja) / Work Order Entity
library;

import 'package:equatable/equatable.dart';

class Spk extends Equatable {
  final String id;
  final String spkNumber;
  final String quotationId;
  final String customerId;
  final String surveyId;
  final String? technicianId;
  final DateTime scheduleDate;
  final String status; // pending, scheduled, in_progress, completed, cancelled
  final String? notes;

  // PDF Generation Fields
  final String? paymentMethod;

  final DateTime createdAt;
  final DateTime updatedAt;

  const Spk({
    required this.id,
    required this.spkNumber,
    required this.quotationId,
    required this.customerId,
    required this.surveyId,
    this.technicianId,
    required this.scheduleDate,
    this.status = 'pending',
    this.notes,
    this.paymentMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  Spk copyWith({
    String? id,
    String? spkNumber,
    String? quotationId,
    String? customerId,
    String? surveyId,
    String? technicianId,
    DateTime? scheduleDate,
    String? status,
    String? notes,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Spk(
      id: id ?? this.id,
      spkNumber: spkNumber ?? this.spkNumber,
      quotationId: quotationId ?? this.quotationId,
      customerId: customerId ?? this.customerId,
      surveyId: surveyId ?? this.surveyId,
      technicianId: technicianId ?? this.technicianId,
      scheduleDate: scheduleDate ?? this.scheduleDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    spkNumber,
    quotationId,
    customerId,
    surveyId,
    technicianId,
    scheduleDate,
    status,
    notes,
    paymentMethod,
    createdAt,
    updatedAt,
  ];
}
