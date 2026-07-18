import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/error/failures.dart';
import '../../../domain/settings/entities/app_setting.dart';
import '../../../domain/settings/repositories/settings_repository.dart';
import '../models/app_setting_dto.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SupabaseClient _supabaseClient;

  SettingsRepositoryImpl({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  @override
  Future<Either<Failure, AppSetting>> getSetting(String key) async {
    try {
      final response = await _supabaseClient
          .from('app_settings')
          .select()
          .eq('setting_key', key)
          .maybeSingle();

      if (response == null) {
        return const Left(ServerFailure(message: 'Setting not found'));
      }

      final dto = AppSettingDto.fromJson(response);
      return Right(dto.toEntity());
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppSetting>> updateSetting(
    String key,
    String value,
  ) async {
    try {
      final response = await _supabaseClient
          .from('app_settings')
          .upsert({
            'setting_key': key,
            'setting_value': value,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          }, onConflict: 'setting_key')
          .select()
          .single();

      final dto = AppSettingDto.fromJson(response);
      return Right(dto.toEntity());
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
