// GENERATED CODE - hand-written Hive adapter for TaskModel
// This avoids build_runner dependency at build time.

import 'package:hive/hive.dart';
import 'task_model.dart';

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String? ?? '',
      estimatedDuration: fields[3] as int? ?? 45,
      energyLevelIndex: fields[4] as int? ?? 1,
      taskTypeIndex: fields[5] as int? ?? 0,
      deadlineTypeIndex: fields[6] as int? ?? 0,
      lifeAreaIndex: fields[7] as int? ?? 0,
      createdAt: fields[8] as DateTime,
      completedAt: fields[9] as DateTime?,
      postponeCount: fields[10] as int? ?? 0,
      context: fields[11] as String?,
      actualDuration: fields[12] as int?,
      isHabitTask: fields[13] as bool? ?? false,
      scheduledDate: fields[14] as DateTime?,
      scheduledTimeMinutes: fields[15] as int?,
      priority: fields[16] as int? ?? 0,
      notificationId: fields[17] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.title)
      ..writeByte(2)..write(obj.description)
      ..writeByte(3)..write(obj.estimatedDuration)
      ..writeByte(4)..write(obj.energyLevelIndex)
      ..writeByte(5)..write(obj.taskTypeIndex)
      ..writeByte(6)..write(obj.deadlineTypeIndex)
      ..writeByte(7)..write(obj.lifeAreaIndex)
      ..writeByte(8)..write(obj.createdAt)
      ..writeByte(9)..write(obj.completedAt)
      ..writeByte(10)..write(obj.postponeCount)
      ..writeByte(11)..write(obj.context)
      ..writeByte(12)..write(obj.actualDuration)
      ..writeByte(13)..write(obj.isHabitTask)
      ..writeByte(14)..write(obj.scheduledDate)
      ..writeByte(15)..write(obj.scheduledTimeMinutes)
      ..writeByte(16)..write(obj.priority)
      ..writeByte(17)..write(obj.notificationId);
  }
}
