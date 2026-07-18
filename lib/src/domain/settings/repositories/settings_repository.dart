import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/app_setting.dart';

abstract class SettingsRepository {
  Future<Either<Failure, AppSetting>> getSetting(String key);
  Future<Either<Failure, AppSetting>> updateSetting(String key, String value);
}
