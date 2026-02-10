// GENERATED CODE - hand-written Hive adapter for FocusSessionModel

import 'package:hive/hive.dart';
import 'focus_session_model.dart';

class FocusSessionModelAdapter extends TypeAdapter<FocusSessionModel> {
  @override
  final int typeId = 2;

  @override
  FocusSessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return FocusSessionModel(
      id: fields[0] as String,
      taskId: fields[1] as String,
      startTime: fields[2] as DateTime,
      endTime: fields[3] as DateTime?,
      plannedDurationSeconds: fields[4] as int? ?? 0,
      actualDurationSeconds: fields[5] as int? ?? 0,
      completed: fields[6] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, FocusSessionModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.taskId)
      ..writeByte(2)..write(obj.startTime)
      ..writeByte(3)..write(obj.endTime)
      ..writeByte(4)..write(obj.plannedDurationSeconds)
      ..writeByte(5)..write(obj.actualDurationSeconds)
      ..writeByte(6)..write(obj.completed);
  }
}
