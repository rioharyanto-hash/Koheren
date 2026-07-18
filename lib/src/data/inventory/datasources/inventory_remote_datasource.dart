import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/medicine_dto.dart';

abstract class InventoryRemoteDataSource {
  Future<List<MedicineDto>> getMedicines();
  Future<MedicineDto> getMedicineById(String id);
  Future<MedicineDto> createMedicine(MedicineDto medicine);
  Future<MedicineDto> updateMedicine(MedicineDto medicine);
  Future<void> deleteMedicine(String id);
}

class InventoryRemoteDataSourceImpl implements InventoryRemoteDataSource {
  final SupabaseClient client;
  static const String table = 'inventory_items';

  InventoryRemoteDataSourceImpl({required this.client});

  @override
  Future<List<MedicineDto>> getMedicines() async {
    final response = await client.from(table).select().order('name');
    return (response as List)
        .map((json) => MedicineDto.fromJson(json))
        .toList();
  }

  @override
  Future<MedicineDto> getMedicineById(String id) async {
    final response = await client.from(table).select().eq('id', id).single();
    return MedicineDto.fromJson(response);
  }

  @override
  Future<MedicineDto> createMedicine(MedicineDto medicine) async {
    final response = await client
        .from(table)
        .insert(medicine.toJson())
        .select()
        .single();
    return MedicineDto.fromJson(response);
  }

  @override
  Future<MedicineDto> updateMedicine(MedicineDto medicine) async {
    final response = await client
        .from(table)
        .update(medicine.toJson())
        .eq('id', medicine.id)
        .select()
        .single();
    return MedicineDto.fromJson(response);
  }

  @override
  Future<void> deleteMedicine(String id) async {
    await client.from(table).delete().eq('id', id);
  }
}
