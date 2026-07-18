/// CRM Remote Data Source - Supabase Implementation
library;

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/customer_dto.dart';
import '../models/location_dto.dart';

abstract class CrmRemoteDataSource {
  Future<List<CustomerDto>> getCustomers();
  Future<CustomerDto> getCustomerById(String id);
  Future<CustomerDto> createCustomer(CustomerDto customer);
  Future<CustomerDto> updateCustomer(CustomerDto customer);
  Future<void> deleteCustomer(String id);

  Future<List<CustomerLocationDto>> getLocationsByCustomerId(String customerId);
  Future<CustomerLocationDto> addLocation(CustomerLocationDto location);
  Future<CustomerLocationDto> updateLocation(CustomerLocationDto location);
  Future<void> deleteLocation(String id);
}

class CrmRemoteDataSourceImpl implements CrmRemoteDataSource {
  final SupabaseClient client;
  static const String customersTable = 'customers';
  static const String locationsTable = 'customer_locations';

  CrmRemoteDataSourceImpl({required this.client});

  @override
  Future<List<CustomerDto>> getCustomers() async {
    final response = await client
        .from(customersTable)
        .select('*, locations:customer_locations(*)')
        .order('name');
    return (response as List)
        .map((json) => CustomerDto.fromJson(json))
        .toList();
  }

  @override
  Future<CustomerDto> getCustomerById(String id) async {
    final response = await client
        .from(customersTable)
        .select('*, locations:customer_locations(*)')
        .eq('id', id)
        .single();
    return CustomerDto.fromJson(response);
  }

  @override
  Future<CustomerDto> createCustomer(CustomerDto customer) async {
    final response = await client
        .from(customersTable)
        .insert(customer.toJson())
        .select()
        .single();
    return CustomerDto.fromJson(response);
  }

  @override
  Future<CustomerDto> updateCustomer(CustomerDto customer) async {
    final response = await client
        .from(customersTable)
        .update(customer.toJson())
        .eq('id', customer.id)
        .select()
        .single();
    return CustomerDto.fromJson(response);
  }

  @override
  Future<void> deleteCustomer(String id) async {
    await client.from(customersTable).delete().eq('id', id);
  }

  @override
  Future<List<CustomerLocationDto>> getLocationsByCustomerId(
    String customerId,
  ) async {
    final response = await client
        .from(locationsTable)
        .select()
        .eq('customer_id', customerId);
    return (response as List)
        .map((json) => CustomerLocationDto.fromJson(json))
        .toList();
  }

  @override
  Future<CustomerLocationDto> addLocation(CustomerLocationDto location) async {
    final response = await client
        .from(locationsTable)
        .insert(location.toJson())
        .select()
        .single();
    return CustomerLocationDto.fromJson(response);
  }

  @override
  Future<CustomerLocationDto> updateLocation(
    CustomerLocationDto location,
  ) async {
    final response = await client
        .from(locationsTable)
        .update(location.toJson())
        .eq('id', location.id)
        .select()
        .single();
    return CustomerLocationDto.fromJson(response);
  }

  @override
  Future<void> deleteLocation(String id) async {
    await client.from(locationsTable).delete().eq('id', id);
  }
}
