import 'package:hive/hive.dart';
part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  DateTime dueDate;

  @HiveField(2)
  bool isDone;

  TaskModel({
    required this.name,
    required this.dueDate,
    this.isDone = false,
  });
}
