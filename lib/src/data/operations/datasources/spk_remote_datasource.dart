import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../models/spk_dto.dart';

abstract class SpkRemoteDataSource {
  Future<List<SpkDto>> getSpks();
  Future<SpkDto> getSpkById(String id);
  Future<SpkDto> createSpk(SpkDto spk);
  Future<SpkDto> updateSpk(SpkDto spk);
  Future<void> deleteSpk(String id);
  Future<List<SpkDto>> getSpksByTechnician(String technicianId);
}

class SpkRemoteDataSourceImpl implements SpkRemoteDataSource {
  final SupabaseClient client;

  SpkRemoteDataSourceImpl({required this.client});

  @override
  Future<List<SpkDto>> getSpks() async {
    try {
      final response = await client
          .from(AppConstants.spksTable)
          .select()
          .order('created_at', ascending: false);
      return (response as List).map((json) => SpkDto.fromJson(json)).toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch SPKs: ${e.message}');
    }
  }

  @override
  Future<SpkDto> getSpkById(String id) async {
    try {
      final response = await client
          .from(AppConstants.spksTable)
          .select()
          .eq('id', id)
          .single();
      return SpkDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch SPK: ${e.message}');
    }
  }

  @override
  Future<SpkDto> createSpk(SpkDto spk) async {
    try {
      final response = await client
          .from(AppConstants.spksTable)
          .insert(spk.toJson())
          .select()
          .single();
      return SpkDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to create SPK: ${e.message}');
    }
  }

  @override
  Future<SpkDto> updateSpk(SpkDto spk) async {
    try {
      final data = spk.toJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await client
          .from(AppConstants.spksTable)
          .update(data)
          .eq('id', spk.id)
          .select()
          .single();
      return SpkDto.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update SPK: ${e.message}');
    }
  }

  @override
  Future<void> deleteSpk(String id) async {
    try {
      await client.from(AppConstants.spksTable).delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception('Failed to delete SPK: ${e.message}');
    }
  }

  @override
  Future<List<SpkDto>> getSpksByTechnician(String technicianId) async {
    try {
      final response = await client
          .from(AppConstants.spksTable)
          .select()
          .eq('technician_id', technicianId)
          .order('schedule_date');
      return (response as List).map((json) => SpkDto.fromJson(json)).toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch technician SPKs: ${e.message}');
    }
  }
}
