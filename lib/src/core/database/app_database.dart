import 'dart:io';

import 'package:drift/native.dart'
    if (dart.library.html) 'package:drift/web.dart';
import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

@DataClassName('MedicineLocal')
class Medicines extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get unit => text()();
  RealColumn get currentStock => real().withDefault(const Constant(0))();
  RealColumn get minStock => real().withDefault(const Constant(0))();
  RealColumn get pricePerUnit => real().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InvoiceLocal')
class Invoices extends Table {
  TextColumn get id => text()();
  TextColumn get quotationId => text().nullable()();
  TextColumn get locationId => text()();
  TextColumn get invoiceNumber => text().unique()();
  RealColumn get totalAmount => real().withDefault(const Constant(0))();
  RealColumn get taxAmount => real().withDefault(const Constant(0))();
  RealColumn get grandTotal => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('unpaid'))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get paidAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== CRM ====================

@DataClassName('CustomerLocal')
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get marketingPic =>
      text().nullable()(); // NEW: Personal In Charge / Marketing Name
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // Sync fields
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CustomerLocationLocal')
class CustomerLocations extends Table {
  TextColumn get id => text()();
  TextColumn get customerId =>
      text().references(Customers, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().nullable()(); // e.g., "Head Office", "Branch A"
  TextColumn get address => text()();
  TextColumn get city => text().nullable()();
  TextColumn get buildingType => text().nullable()();
  IntColumn get totalFloors => integer().withDefault(const Constant(1))();
  TextColumn get notes => text().nullable()();
  TextColumn get contactPerson => text().nullable()();
  TextColumn get contactPhone => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // Sync fields
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== Survey ====================

@DataClassName('SurveyLocal')
class Surveys extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().nullable()();
  TextColumn get prospectName =>
      text().nullable()(); // If not linked to customer yet
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get buildingType => text().nullable()();
  IntColumn get totalFloors => integer().withDefault(const Constant(1))();
  DateTimeColumn get surveyDate => dateTime()();
  TextColumn get description => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get surveyorId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // Sync fields
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SurveyFloorLocal')
class SurveyFloors extends Table {
  TextColumn get id => text()();
  TextColumn get surveyId =>
      text().references(Surveys, #id, onDelete: KeyAction.cascade)();
  IntColumn get floorNumber => integer()();
  TextColumn get floorName => text()();
  RealColumn get areaSqm => real().nullable()();
  IntColumn get roomCount => integer().nullable()();
  TextColumn get pestFindings => text().nullable()(); // JSON string
  TextColumn get infestationLevel => text().nullable()(); // Low, Medium, High
  TextColumn get recommendations => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  // Sync fields (Owned by Survey parent usually, but good to have)
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== Marketing (Directly using Quotations table now) ====================

@DataClassName('QuotationLocal')
class Quotations extends Table {
  TextColumn get id => text()();
  TextColumn get quotationNumber => text()();
  TextColumn get customerId => text().nullable().references(Customers, #id)();
  TextColumn get surveyId => text().nullable().references(Surveys, #id)();
  TextColumn get locationId =>
      text().nullable()(); // Can link to CustomerLocations
  TextColumn get salesId => text().nullable()();
  RealColumn get totalAmount => real().withDefault(const Constant(0))();
  RealColumn get taxAmount => real().withDefault(const Constant(0))();
  RealColumn get grandTotal => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get notes => text().nullable()();
  TextColumn get termsConditions => text().nullable()();

  // PDF Generation Fields
  TextColumn get termiticide =>
      text().withDefault(const Constant('Premise 200 SL'))();
  IntColumn get warrantyYears => integer().withDefault(const Constant(3))();
  TextColumn get paymentTerm =>
      text().nullable()(); // Dynamic "DP x% - Pelunasan y%"

  DateTimeColumn get quotationDate => dateTime().nullable()();
  TextColumn get subject => text().nullable()();
  TextColumn get scopeOfWork => text().nullable()();
  TextColumn get materials => text().nullable()();
  BoolColumn get includeTax => boolean().withDefault(const Constant(true))();
  RealColumn get discountPercent => real().withDefault(const Constant(0))();

  DateTimeColumn get expiryDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // Sync fields
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== Operations (SPK) ====================

@DataClassName('SpkLocal')
class Spks extends Table {
  TextColumn get id => text()();
  TextColumn get spkNumber => text()();
  TextColumn get quotationId => text().references(Quotations, #id)();
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get surveyId => text().references(Surveys, #id)();
  TextColumn get technicianId => text().nullable()();
  DateTimeColumn get scheduleDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get notes => text().nullable()();

  // PDF Generation Fields
  TextColumn get paymentMethod => text().nullable()(); // "Tunai" / "Transfer"

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // Sync fields
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Medicines,
    Invoices,
    Customers,
    CustomerLocations,
    Surveys,
    SurveyFloors,
    Quotations,
    Spks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(customers, customers.marketingPic);
          await m.addColumn(quotations, quotations.quotationDate);
          await m.addColumn(quotations, quotations.subject);
          await m.addColumn(quotations, quotations.scopeOfWork);
          await m.addColumn(quotations, quotations.materials);
          await m.addColumn(quotations, quotations.includeTax);
          await m.addColumn(quotations, quotations.discountPercent);
        }
        if (from < 3) {
          await m.addColumn(quotations, quotations.termiticide);
          await m.addColumn(quotations, quotations.warrantyYears);
          await m.addColumn(quotations, quotations.paymentTerm);
        }
        if (from < 4) {
          await m.addColumn(surveys, surveys.customerId);
        }
        if (from < 5) {
          await m.addColumn(customerLocations, customerLocations.buildingType);
          await m.addColumn(customerLocations, customerLocations.totalFloors);
          await m.addColumn(customerLocations, customerLocations.notes);
        }
        if (from < 6) {
          await m.addColumn(surveys, surveys.buildingType);
          await m.addColumn(surveys, surveys.totalFloors);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pest_control.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
