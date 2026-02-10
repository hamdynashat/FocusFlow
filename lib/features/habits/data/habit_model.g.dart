// GENERATED CODE - hand-written Hive adapter for HabitModel

import 'package:hive/hive.dart';
import 'habit_model.dart';

class HabitModelAdapter extends TypeAdapter<HabitModel> {
  @override
  final int typeId = 1;

  @override
  HabitModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return HabitModel(
      id: fields[0] as String,
      name: fields[1] as String,
      frequencyIndex: fields[2] as int? ?? 0,
      streak: fields[3] as int? ?? 0,
      completedDates: (fields[4] as List?)?.cast<String>() ?? [],
      lifeAreaIndex: fields[5] as int? ?? 0,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, HabitModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.frequencyIndex)
      ..writeByte(3)..write(obj.streak)
      ..writeByte(4)..write(obj.completedDates)
      ..writeByte(5)..write(obj.lifeAreaIndex)
      ..writeByte(6)..write(obj.createdAt);
  }
}
