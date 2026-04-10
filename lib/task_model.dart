class TaskItem {
  String name;
  DateTime time;
  String location;
  bool isReminderOn;
  String reminderMethod;
  bool isDone; // MỚI: Trạng thái hoàn thành

  TaskItem({
    required this.name,
    required this.time,
    required this.location,
    required this.isReminderOn,
    required this.reminderMethod,
    this.isDone = false, // Mặc định khi tạo mới là chưa hoàn thành
  });
}