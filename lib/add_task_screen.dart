import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'task_model.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isReminderOn = true;
  String _reminderMethod = 'Nhắc bằng thông báo';

  final List<Map<String, dynamic>> _reminderOptions = [
    {'name': 'Nhắc bằng chuông', 'icon': Icons.music_note_rounded},
    {'name': 'Nhắc qua email', 'icon': Icons.alternate_email_rounded},
    {'name': 'Nhắc bằng thông báo', 'icon': Icons.notifications_active_rounded},
  ];

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: Colors.indigo)), // Đổi màu DatePicker
          child: child!,
        );
      },
    );
    if (pickedDate == null) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (pickedTime == null) return;

    setState(() {
      _selectedDate = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Tạo công việc mới'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.indigo[900],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Công việc", style: theme.textTheme.titleMedium?.copyWith(color: Colors.indigo[900])),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'VD: Nộp báo cáo cuối kỳ',
                prefixIcon: const Icon(Icons.assignment_outlined, color: Colors.indigo),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),

            // Dùng Container bo góc để gom nhóm các ô nhập liệu liên quan đến thời gian/địa điểm
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[100]!)),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.event_note_rounded, color: Colors.indigo),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          // vd "22:30, thứ Sáu, 18/12"
                          'Thời gian: ${DateFormat('H:mm, EEEE, d/MM', 'vi').format(_selectedDate)}', // Cần intl bản tiếng Việt
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Đổi'),
                        style: TextButton.styleFrom(foregroundColor: Colors.indigo),
                        onPressed: () => _selectDateTime(context),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  TextField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: 'Địa điểm',
                      prefixIcon: const Icon(Icons.place_outlined, color: Colors.indigo),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      filled: true, fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Nhắc việc trước 1 ngày", style: TextStyle(fontSize: 16, color: Colors.indigo[900])),
                Switch.adaptive( // Tự động đổi giao diện theo iOS/Android
                  value: _isReminderOn,
                  activeColor: Colors.amber[700],
                  onChanged: (value) => setState(() => _isReminderOn = value),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isReminderOn)
              Container(
                decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(15)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: DropdownButtonHideUnderline( // Ẩn đường gạch mặc định dưới dropdown
                  child: DropdownButtonFormField<String>(
                    value: _reminderMethod,
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.amber[900]),
                    items: _reminderOptions.map((option) {
                      return DropdownMenuItem<String>(
                        value: option['name'],
                        child: Row(
                          children: [
                            Icon(option['icon'], color: Colors.amber[800], size: 20),
                            const SizedBox(width: 12),
                            Text(option['name'], style: const TextStyle(color: Colors.brown)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) => setState(() => _reminderMethod = newValue!),
                    decoration: const InputDecoration(border: InputBorder.none, isDense: true), // Làm cho ô dropdown gọn hơn
                  ),
                ),
              ),
            const SizedBox(height: 48),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  if (_nameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập tên công việc!'), backgroundColor: Colors.red));
                    return;
                  }
                  TaskItem newTask = TaskItem(
                    name: _nameController.text,
                    time: _selectedDate,
                    location: _locationController.text.isEmpty ? "Online" : _locationController.text,
                    isReminderOn: _isReminderOn,
                    reminderMethod: _reminderMethod,
                  );
                  Navigator.pop(context, newTask);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo[900],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5, shadowColor: Colors.indigo[200],
                ),
                child: const Text('HOÀN TẤT VÀ LƯU', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}