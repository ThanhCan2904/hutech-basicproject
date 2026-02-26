import 'package:flutter/material.dart';
import '../models/user.dart';

class NurseScheduleScreen extends StatelessWidget {
  final User nurse;
  const NurseScheduleScreen({super.key, required this.nurse});
  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> schedule = nurse.schedule ?? {
      "Thứ Hai": ["07:30 - 11:30", "13:30 - 17:30"],
      "Thứ Ba": ["07:30 - 11:30"],
      "Thứ Tư": ["07:30 - 11:30"],
      "Thứ Năm": ["Nghỉ"],
      "Thứ Sáu": ["13:30 - 17:30"],
      "Thứ Bảy": ["Trực đêm"],
      "Chủ Nhật": ["Nghỉ"],
    };
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Thời gian biểu làm việc"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blueAccent.withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blueAccent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Lịch trực của y tá: ${nurse.name}\nBộ phận: ${nurse.department}",
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: schedule.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                String day = schedule.keys.elementAt(index);
                var shiftData = schedule[day];

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)
                      ]
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blueAccent.withOpacity(0.1),
                        child: Text(day.substring(day.length - 1),
                            style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(day, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                              shiftData is List ? shiftData.join(" | ") : shiftData.toString(),
                              style: TextStyle(color: shiftData == "Nghỉ" ? Colors.red : Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.access_time, color: Colors.grey.shade300),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}