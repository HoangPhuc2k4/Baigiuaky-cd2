import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // MỚI: Dùng để định dạng ngày giờ (Cần thêm vào pubspec.yaml)
import 'package:intl/date_symbol_data_local.dart'; // MỚI: Import thư viện nạp ngôn ngữ
import 'task_model.dart';
import 'add_task_screen.dart';

void main() async {
  // MỚI: Khởi tạo các liên kết hệ thống của Flutter trước
  WidgetsFlutterBinding.ensureInitialized();

  // MỚI: Tải dữ liệu định dạng ngày tháng cho tiếng Việt ('vi')
  await initializeDateFormatting('vi', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nhắc Việc Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, // MỚI: Bật Material 3 để có giao diện hiện đại nhất
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo, // Màu chủ đạo mới
          brightness: Brightness.light,
        ),
        // Chỉnh sửa phông chữ mặc định cho đẹp hơn
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 24),
          titleMedium: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      home: const TaskListScreen(),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // Thêm một số dữ liệu mẫu cho danh sách sinh động
  List<TaskItem> tasks = [
    TaskItem(
      name: "Bảo vệ bài tập lớn Flutter",
      time: DateTime(2023, 12, 18, 9, 30),
      location: "Phòng IT-302",
      isReminderOn: true,
      reminderMethod: "Nhắc bằng thông báo",
    ),
    TaskItem(
      name: "Họp nhóm đồ án",
      time: DateTime(2023, 12, 20, 14, 0),
      location: "Thư viện trường",
      isReminderOn: true,
      reminderMethod: "Nhắc bằng chuông",
      isDone: true, // Công việc này đã xong
    ),
    TaskItem(
      name: "Gửi email cho giảng viên",
      time: DateTime(2023, 12, 22, 16, 0),
      location: "Online",
      isReminderOn: false,
      reminderMethod: "Nhắc qua email",
    ),
  ];

  // Hàm helper để định dạng ngày giờ cho đẹp: vd "9:30 - 18/12"
  String formatDateTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} - ${dateTime.day}/${dateTime.month}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Màu nền off-white nhẹ nhàng
      appBar: AppBar(
        title: const Text('Lịch hẹn & Nhắc việc'),
        elevation: 0,
        backgroundColor: Colors.transparent, // AppBar trong suốt
        centerTitle: false,
        titleTextStyle: Theme.of(context).textTheme.titleLarge,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: tasks.isEmpty
              ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_turned_in_outlined, size: 100, color: Colors.grey),
                SizedBox(height: 20),
                Text("Tuyệt vời! Bạn không có việc gì cần làm cả.", style: TextStyle(color: Colors.grey, fontSize: 16)),
                Text("Hãy nhấn + để thêm công việc mới.", style: TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          )
              : ListView.separated( // Dùng ListView.separated để có đường gạch giữa các item
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: tasks.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12), // Khoảng cách giữa các Card
            itemBuilder: (context, index) {
              final task = tasks[index];

              return Dismissible(
                key: Key(task.name + task.time.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  decoration: BoxDecoration(
                    color: Colors.red[400],
                    borderRadius: BorderRadius.circular(20), // Bo góc cho background khi vuốt
                  ),
                  child: const Icon(Icons.delete_sweep, color: Colors.white, size: 30),
                ),
                onDismissed: (direction) {
                  setState(() { tasks.removeAt(index); });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã xóa "${task.name}"')),
                  );
                },
                child: Card(
                  elevation: 0, // Material 3 Card thường dùng độ đổ bóng = 0
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Bo góc Card lớn hơn
                    side: BorderSide(color: Colors.grey[200]!), // Thêm viền nhẹ
                  ),
                  child: InkWell( // Thêm hiệu ứng gợn sóng khi bấm vào card
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      // Sau này có thể thêm code mở màn hình chi tiết/chỉnh sửa ở đây
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          // Nút check chuyển sang trái cho thuận tay
                          Theme(
                            data: ThemeData(unselectedWidgetColor: Colors.grey[400]),
                            child: Checkbox(
                              value: task.isDone,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), // Bo góc checkbox
                              onChanged: (bool? value) {
                                setState(() { task.isDone = value!; });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 17,
                                    decoration: task.isDone ? TextDecoration.lineThrough : TextDecoration.none,
                                    color: task.isDone ? Colors.grey[500] : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                // Row chứa các icon thông tin nhỏ bên dưới
                                Row(
                                  children: [
                                    Icon(Icons.access_time_filled_rounded, size: 14, color: Colors.indigo[300]),
                                    const SizedBox(width: 4),
                                    Text(formatDateTime(task.time), style: TextStyle(color: Colors.indigo[800], fontSize: 13, fontWeight: FontWeight.w500)),
                                    const SizedBox(width: 12),
                                    Icon(Icons.place_rounded, size: 14, color: Colors.grey[500]),
                                    const SizedBox(width: 4),
                                    Text(task.location, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Icon nhắc việc bên phải cùng
                          Column(
                            children: [
                              Icon(
                                task.isReminderOn ? Icons.alarm_on_rounded : Icons.alarm_off_rounded,
                                color: task.isReminderOn ? Colors.green[600] : Colors.grey[300],
                                size: 26,
                              ),
                              if (task.isReminderOn)
                                Text(task.reminderMethod.split(' ').last, style: const TextStyle(fontSize: 10, color: Colors.green)), // Hiển thị ngắn gọn phương thức
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.large( // Dùng nút FAB lớn hơn cho nổi bật
        backgroundColor: Colors.amber[400], // Màu điểm nhấn (vàng Amber)
        foregroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)), // Hình dáng bo góc đẹp hơn
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTaskScreen()),
          );

          if (result != null && result is TaskItem) {
            setState(() { tasks.add(result); });
          }
        },
        child: const Icon(Icons.add_rounded, size: 40),
      ),
    );
  }
}