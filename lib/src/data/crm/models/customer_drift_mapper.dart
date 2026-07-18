import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart';

class CustomerDriftMapper {
  static Customer fromDrift(
    CustomerLocal customer,
    List<CustomerLocationLocal> locations,
  ) {
    return Customer(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      email: customer.email,
      companyName: customer.notes, // Mapping notes to companyName
      marketingPic: customer.marketingPic, // NEW
      locations: locations.map(fromDriftLocation).toList(),
      createdAt: customer.createdAt,
      updatedAt: customer.updatedAt,
    );
  }

  static CustomersCompanion toDrift(Customer customer) {
    return CustomersCompanion(
      id: Value(customer.id),
      name: Value(customer.name),
      phone: Value(customer.phone),
      email: Value(customer.email),
      notes: Value(customer.companyName), // Mapping companyName to notes
      marketingPic: Value(customer.marketingPic), // NEW
      address: const Value(null), // Unused in entity
      city: const Value(null), // Unused in entity
      createdAt: Value(customer.createdAt),
      updatedAt: Value(customer.updatedAt),
      lastSyncedAt: const Value(null),
      isDirty: const Value(true),
    );
  }

  static CustomerLocation fromDriftLocation(CustomerLocationLocal location) {
    return CustomerLocation(
      id: location.id,
      customerId: location.customerId,
      address: location.address,
      city: location.city,
      buildingType: location.buildingType,
      totalFloors: location.totalFloors,
      notes: location.notes,
      contactPerson: location.contactPerson,
      contactPhone: location.contactPhone,
      createdAt: location.createdAt,
    );
  }

  static CustomerLocationsCompanion toDriftLocation(CustomerLocation location) {
    return CustomerLocationsCompanion(
      id: Value(location.id),
      customerId: Value(location.customerId),
      name: const Value(''),
      address: Value(location.address),
      city: Value(location.city),
      buildingType: Value(location.buildingType),
      totalFloors: Value(location.totalFloors),
      notes: Value(location.notes),
      contactPerson: Value(location.contactPerson),
      contactPhone: Value(location.contactPhone),
      createdAt: Value(location.createdAt),
      updatedAt: Value(DateTime.now()),
      lastSyncedAt: const Value(null),
      isDirty: const Value(true),
    );
  }
}
