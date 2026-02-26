import 'package:flutter/material.dart';
import 'DoctorViewHistoryScreen.dart';

import '../models/user.dart';
import '../models/appointment.dart';
import '../models/examination.dart';
import '../models/prescription_medicine.dart';

import '../services/appointment_service.dart';
import '../services/examination_service.dart';
import '../services/prescription_service.dart';
import 'doctor_examination_screen.dart';
import 'doctor_setting_screen.dart';
import 'login_screen.dart';
import 'AddVitalSignsScreen.dart';
import 'print_medical_record_screen.dart';
import 'doctor_chat_list_screen.dart';

enum ExamineButtonState {
  disabledFuture,
  cancelled,
  canExamine,
  examined,
}
class DoctorHomeScreen extends StatefulWidget {
  final User doctor;

  const DoctorHomeScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen>
    with SingleTickerProviderStateMixin {
  final AppointmentService appointmentService = AppointmentService();
  final ExaminationService examinationService = ExaminationService();
  final PrescriptionService prescriptionService = PrescriptionService();
  List<Appointment> allAppointments = [];
  List<Appointment> filteredAppointments = [];
  bool loading = true;
  String searchName = "";
  DateTime? filterDate;
  ExamineButtonState? selectedFilter;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    load();
  }
  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }
  Future<void> load() async {
    setState(() => loading = true);
    final data =
    await appointmentService.getDoctorSchedule(widget.doctor.id);

    final valid = data
        .where((a) => a.status == 'approved' || a.status == 'examined')
        .toList();
    setState(() {
      allAppointments = valid;
      filteredAppointments = valid;
      loading = false;
    });

    _fadeController.forward(from: 0);
  }
  void applyFilters() {
    List<Appointment> result = allAppointments;
    if (searchName.isNotEmpty) {
      result = result
          .where((a) => a.patientName
          .toLowerCase()
          .contains(searchName.toLowerCase()))
          .toList();
    }
    if (filterDate != null) {
      result = result.where((a) {
        final d = DateTime.parse(a.date);
        return d.year == filterDate!.year &&
            d.month == filterDate!.month &&
            d.day == filterDate!.day;
      }).toList();
    }
    if (selectedFilter != null) {
      result = result
          .where((a) => getExamineState(a) == selectedFilter)
          .toList();
    }

    setState(() {
      filteredAppointments = result;
    });
  }
  DateTime parseTime(String date, String time) {
    final parts = time.split(':');
    final d = DateTime.parse(date);
    return DateTime(
      d.year,
      d.month,
      d.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
  ExamineButtonState getExamineState(Appointment a) {
    if (a.status == 'examined') return ExamineButtonState.examined;
    final now = DateTime.now();
    final appointmentDate = DateTime.parse(a.date);
    final today = DateTime(now.year, now.month, now.day);
    final times = a.timeSlot.replaceAll(' ', '').split('-');
    final startTime = parseTime(a.date, times[0]);
    if (appointmentDate.isBefore(today)) {
      return ExamineButtonState.cancelled;
    }
    if (appointmentDate.isAtSameMomentAs(today)) {
      return now.isAfter(startTime)
          ? ExamineButtonState.canExamine
          : ExamineButtonState.disabledFuture;
    }
    return ExamineButtonState.disabledFuture;
  }
  String getExamineButtonText(ExamineButtonState state) {
    switch (state) {
      case ExamineButtonState.canExamine:
        return 'Khám bệnh';
      case ExamineButtonState.examined:
        return 'Đã khám';
      case ExamineButtonState.cancelled:
        return 'Đã huỷ';
      default:
        return 'Chưa thể khám';
    }
  }
  Color getExamineButtonColor(ExamineButtonState state) {
    switch (state) {
      case ExamineButtonState.canExamine:
        return Colors.green;
      case ExamineButtonState.examined:
        return Colors.blue;
      case ExamineButtonState.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  Future<void> pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: filterDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => filterDate = picked);
      applyFilters();
    }
  }
  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  void openExamination(Appointment a) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorExaminationScreen(appointment: a),
      ),
    ).then((_) => load());
  }
  Future<void> printMedicalRecord(Appointment a) async {
    final Examination? exam =
    await examinationService.getByAppointment(a.id);

    if (exam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Chưa có hồ sơ khám")),
      );
      return;
    }

    final List<PrescriptionMedicine> medicines =
    await prescriptionService.getByAppointment(a.id);

    final DateTime? reExamDate =
    await prescriptionService.getReExaminationDateByAppointment(a.id);

    debugPrint("📅 Re-exam date = $reExamDate");

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrintMedicalRecordScreen(
          appointment: a,
          examination: exam,
          medicines: medicines,
          reExaminationDate: reExamDate,
          patientIndex: filteredAppointments.indexOf(a) + 1,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: _buildAppBar(),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredAppointments.length,
                itemBuilder: (_, i) =>
                    _appointmentCard(filteredAppointments[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildFilterBar() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black12,
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: "Tìm theo tên bệnh nhân",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) {
              searchName = v;
              applyFilters();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    filterDate == null
                        ? "Chọn ngày khám"
                        : "${filterDate!.day}/${filterDate!.month}/${filterDate!.year}",
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _filterChip("Đã khám", ExamineButtonState.examined),
              _filterChip("Chưa tới giờ", ExamineButtonState.disabledFuture),
              _filterChip("Đã huỷ", ExamineButtonState.cancelled),
            ],
          ),
        ],
      ),
    );
  }
  Widget _filterChip(String label, ExamineButtonState state) {
    final selected = selectedFilter == state;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: Colors.blue,
        labelStyle:
        TextStyle(color: selected ? Colors.white : Colors.black),
        onSelected: (v) {
          setState(() => selectedFilter = v ? state : null);
          applyFilters();
        },
      ),
    );
  }
  Widget _appointmentCard(Appointment a) {
    final state = getExamineState(a);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            color: Colors.black12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFE3F2FD),
                child: const Icon(Icons.person, color: Color(0xFF1976D2)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.patientName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${a.date} • ${a.timeSlot}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              _statusBadge(state),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: state == ExamineButtonState.canExamine
                      ? () => openExamination(a)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: getExamineButtonColor(state),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(getExamineButtonText(state)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: a.status == 'examined'
                      ? () => printMedicalRecord(a)
                      : null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text("In hồ sơ"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.favorite, color: Colors.red),
                label: const Text("Sinh tồn"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddVitalSignsScreen(
                        appointment: a,
                        nurse: widget.doctor,
                      ),
                    ),
                  );
                },
              ),
              TextButton.icon(
                icon: const Icon(Icons.history),
                label: const Text("Lịch sử"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DoctorViewHistoryScreen(
                        patientId: a.patientEmail,
                        patientName: a.patientName,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _statusBadge(ExamineButtonState state) {
    late Color color;
    late String text;

    switch (state) {
      case ExamineButtonState.examined:
        color = Colors.blue;
        text = "Đã khám";
        break;
      case ExamineButtonState.canExamine:
        color = Colors.green;
        text = "Đang chờ";
        break;
      case ExamineButtonState.cancelled:
        color = Colors.red;
        text = "Đã huỷ";
        break;
      default:
        color = Colors.grey;
        text = "Chưa tới giờ";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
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
      actions: [
        IconButton(
          icon: const Icon(Icons.message),
          tooltip: 'Tin nhắn bệnh nhân',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DoctorChatListScreen(),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DoctorSettingScreen(doctor: widget.doctor),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: logout,
        ),
      ],
    );
  }
}