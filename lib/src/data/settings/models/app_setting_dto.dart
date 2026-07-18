import '../../../domain/settings/entities/app_setting.dart';

class AppSettingDto {
  final String settingKey;
  final String settingValue;
  final DateTime updatedAt;

  const AppSettingDto({
    required this.settingKey,
    required this.settingValue,
    required this.updatedAt,
  });

  factory AppSettingDto.fromJson(Map<String, dynamic> json) {
    return AppSettingDto(
      settingKey: json['setting_key'] as String,
      settingValue: json['setting_value'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {'setting_key': settingKey, 'setting_value': settingValue};
  }

  AppSetting toEntity() {
    return AppSetting(
      key: settingKey,
      value: settingValue,
      updatedAt: updatedAt,
    );
  }

  factory AppSettingDto.fromEntity(AppSetting entity) {
    return AppSettingDto(
      settingKey: entity.key,
      settingValue: entity.value,
      updatedAt: entity.updatedAt,
    );
  }
}
