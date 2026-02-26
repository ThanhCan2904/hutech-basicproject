import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';
import '../services/vital_signs_service.dart';

class DoctorScheduleScreen extends StatefulWidget {
  final User doctor;
  const DoctorScheduleScreen({super.key, required this.doctor});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  final AppointmentService service = AppointmentService();
  final VitalSignsService vitalService = VitalSignsService();

  List<Appointment> allAppointments = [];
  Map<String, bool> vitalRecordedMap = {};
  bool loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    loadSchedule();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> loadSchedule() async {
    setState(() => loading = true);

    final data = await service.getDoctorSchedule(widget.doctor.id);
    final today = DateTime.now();

    final upcoming = data.where((a) {
      return DateTime.parse(a.date).isAfter(today.subtract(const Duration(days: 1)));
    }).toList();

    for (var ap in upcoming) {
      vitalRecordedMap[ap.id] = await vitalService.hasVitalSigns(ap.id);
    }

    setState(() {
      allAppointments = upcoming;
      loading = false;
    });
  }
  String _getVietnameseWeekday(DateTime date) {
    switch (date.weekday) {
      case 1: return "Thứ Hai";
      case 2: return "Thứ Ba";
      case 3: return "Thứ Tư";
      case 4: return "Thứ Năm";
      case 5: return "Thứ Sáu";
      case 6: return "Thứ Bảy";
      case 7: return "Chủ Nhật";
      default: return "";
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: _buildAppBar(),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDoctorOverview(),
          const SizedBox(height: 20),
          _buildScheduleSection(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: const Color(0xFF1976D2),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Bác sĩ",
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),
          Text(
            widget.doctor.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  Widget _buildDoctorOverview() {
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Lịch làm việc hôm nay",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            today,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.people, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                "Tổng bệnh nhân: ${allAppointments.length}",
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildScheduleSection() {
    final schedule = widget.doctor.schedule ?? {
      "Thứ Hai": ["08:00 - 11:30"],
      "Thứ Ba": ["08:00 - 11:30"],
      "Thứ Tư": ["Nghỉ chuyên môn"],
      "Thứ Năm": ["13:30 - 17:00"],
      "Thứ Sáu": ["08:00 - 11:30"],
      "Thứ Bảy": ["08:00 - 11:00"],
      "Chủ Nhật": ["Nghỉ"],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Lịch trực trong tuần",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        ...schedule.entries.map((entry) {
          final day = entry.key;
          final shifts = entry.value;

          final patientCount = allAppointments.where((ap) {
            try {
              return _getVietnameseWeekday(DateTime.parse(ap.date)) == day;
            } catch (_) {
              return false;
            }
          }).length;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black12,
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: patientCount > 0
                      ? Colors.orange.shade100
                      : Colors.blue.shade100,
                  child: Icon(
                    patientCount > 0 ? Icons.people : Icons.calendar_today,
                    color: patientCount > 0 ? Colors.orange : Colors.blue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shifts.join(", "),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      "$patientCount",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: patientCount > 3 ? Colors.red : Colors.green,
                      ),
                    ),
                    const Text("BN", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
