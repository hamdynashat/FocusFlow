// GENERATED CODE - hand-written Hive adapter for AppSettingsModel

import 'package:hive/hive.dart';
import 'app_settings_model.dart';

class AppSettingsModelAdapter extends TypeAdapter<AppSettingsModel> {
  @override
  final int typeId = 3;

  @override
  AppSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return AppSettingsModel(
      themeModeIndex: fields[0] as int? ?? 2,
      focusDurationMinutes: fields[1] as int? ?? 25,
      breakDurationMinutes: fields[2] as int? ?? 5,
      habitRigidityIndex: fields[3] as int? ?? 1,
      dayResetHour: fields[4] as int? ?? 4,
      dayStartHour: fields[5] as int? ?? 8,
      dayEndHour: fields[6] as int? ?? 22,
      languageCode: fields[7] as String? ?? 'en',
    );
  }

  @override
  void write(BinaryWriter writer, AppSettingsModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)..write(obj.themeModeIndex)
      ..writeByte(1)..write(obj.focusDurationMinutes)
      ..writeByte(2)..write(obj.breakDurationMinutes)
      ..writeByte(3)..write(obj.habitRigidityIndex)
      ..writeByte(4)..write(obj.dayResetHour)
      ..writeByte(5)..write(obj.dayStartHour)
      ..writeByte(6)..write(obj.dayEndHour)
      ..writeByte(7)..write(obj.languageCode);
  }
}
