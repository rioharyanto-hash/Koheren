import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../domain/operations/entities/spk.dart';

class SpkDriftMapper {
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
      paymentMethod: Value(spk.paymentMethod),
      createdAt: Value(spk.createdAt),
      updatedAt: Value(DateTime.now()),
      lastSyncedAt: const Value(null),
      isDirty: const Value(true),
    );
  }
}
