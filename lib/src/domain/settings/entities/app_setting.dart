import 'package:equatable/equatable.dart';

class AppSetting extends Equatable {
  final String key;
  final String value;
  final DateTime updatedAt;

  const AppSetting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });

  AppSetting copyWith({String? key, String? value, DateTime? updatedAt}) {
    return AppSetting(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [key, value, updatedAt];
}
