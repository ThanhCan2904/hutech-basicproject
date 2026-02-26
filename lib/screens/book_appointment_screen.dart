import 'package:flutter/material.dart';
import '../screens/doctor_profile.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/auth_service.dart';
import '../services/appointment_service.dart';
import '../constants/time_slots.dart';

class BookAppointmentScreen extends StatefulWidget {
  final User patient;

  const BookAppointmentScreen({
    super.key,
    required this.patient,
  });

  @override
  State<BookAppointmentScreen> createState() =>
      _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final AppointmentService _appointmentService = AppointmentService();

  static const int maxPatientsPerSlot = 4;
  List<User> _doctors = [];
  List<User> _filteredDoctors = [];
  List<String> _departments = [];
  String? _selectedDepartment;
  User? _selectedDoctor;
  DateTime? _selectedDate;
  String? _selectedSession;
  String? _selectedTimeSlot;
  final Map<String, int> _slotCounts = {};

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }
  Future<void> _loadDoctors() async {
    _doctors = await AuthService().getDoctors();
    
    _departments = _doctors
        .map((d) => d.department)
        .where((d) => d.isNotEmpty)
        .toSet()
        .toList();

    if (mounted) setState(() {});
  }

  void _filterDoctorsByDepartment(String department) {
    _filteredDoctors =
        _doctors.where((d) => d.department == department).toList();
    _selectedDoctor = null;
  }
  Future<void> _loadSlotCounts() async {
    if (_selectedDoctor == null ||
        _selectedDate == null ||
        _selectedSession == null) return;
    _slotCounts.clear();
    final dateStr =
        "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";

    for (final slot in timeSlots[_selectedSession]!) {
      final count = await _appointmentService.countAppointments(
        _selectedDoctor!.id.toString(),
        dateStr,
        slot,
      );
      _slotCounts[slot] = count;
    }

    if (mounted) setState(() {});
  }
  bool _isSlotExpired(DateTime date, String timeSlot) {
    final now = DateTime.now();

    if (date.year != now.year ||
        date.month != now.month ||
        date.day != now.day) {
      return false;
    }

    final end = timeSlot.split('-')[1].trim().split(':');
    final endHour = int.parse(end[0]);
    final endMinute = int.parse(end[1]);

    final slotEndTime = DateTime(
      date.year,
      date.month,
      date.day,
      endHour,
      endMinute,
    );

    return now.isAfter(slotEndTime);
  }
  String _determineCounter(String department) {
    switch (department) {
      case 'Tim mạch':
      case 'Nội tiết':
        return 'A';
      case 'Ngoại khoa':
      case 'Nhi đồng':
        return 'B';
      case 'Da liễu':
      case 'Mắt':
        return 'C';
      default:
        return 'A';
    }
  }
  String _determineShift(String session, String timeSlot) {
    final hour = int.parse(timeSlot.split(':')[0]);

    if (hour >= 11 && hour < 14) return 'Trưa';
    if (hour >= 17) return 'Khám ngoài giờ';
    return session;
  }
  Future<void> _submit() async {
    if (_selectedDepartment == null ||
        _selectedDoctor == null ||
        _selectedDate == null ||
        _selectedSession == null ||
        _selectedTimeSlot == null) {
      _showMessage("Vui lòng chọn đầy đủ thông tin");
      return;
    }

    if ((_slotCounts[_selectedTimeSlot] ?? 0) >= maxPatientsPerSlot) {
      _showMessage("Khung giờ này đã đủ $maxPatientsPerSlot người");
      return;
    }

    if (_isSlotExpired(_selectedDate!, _selectedTimeSlot!)) {
      _showMessage("Khung giờ này đã qua");
      return;
    }

    final dateStr =
        "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";

    final appointment = Appointment(
      patientId: widget.patient.id,
      patientName: widget.patient.name,
      patientEmail: widget.patient.email,
      doctorId: _selectedDoctor!.id,
      doctorName: _selectedDoctor!.name,
      department: _selectedDoctor!.department,
      date: dateStr,
      session: _selectedSession!,
      timeSlot: _selectedTimeSlot!,
      status: 'pending',
      shift: _determineShift(_selectedSession!, _selectedTimeSlot!),
      counter: _determineCounter(_selectedDoctor!.department),
    );

    final success =
    await _appointmentService.createAppointment(appointment);

    if (!mounted) return;

    if (success) {
      _showMessage("Đặt lịch thành công");
      Navigator.pop(context, true);
    } else {
      _showMessage("Đặt lịch thất bại");
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Đặt lịch khám"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Chọn Khoa Chuyên Môn", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                hint: const Text("Chọn khoa"),
                items: _departments
                    .map((d) => DropdownMenuItem(
                  value: d,
                  child: Text(d),
                ))
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() {
                    _selectedDepartment = val;
                    _filterDoctorsByDepartment(val);
                    _selectedDoctor = null;
                    _selectedDate = null;
                    _selectedSession = null;
                    _selectedTimeSlot = null;
                    _slotCounts.clear();
                  });
                },
              ),

              const SizedBox(height: 20),
              const Text("Chọn Bác Sĩ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<User>(
                value: _selectedDoctor,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                hint: const Text("Chọn bác sĩ"),
                items: _filteredDoctors
                    .map(
                      (d) => DropdownMenuItem(
                    value: d,
                    child: Text(d.name),
                  ),
                )
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedDoctor = val;
                    _selectedSession = null;
                    _selectedTimeSlot = null;
                    _slotCounts.clear();
                  });
                  _loadSlotCounts();
                },
              ),

              if (_selectedDoctor != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    icon: const Icon(Icons.info_outline),
                    label: const Text("Xem thông tin bác sĩ"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DoctorProfileScreen(
                            doctor: _selectedDoctor!,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 12),
              const Text("Chọn Ngày Khám", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade400)),
                child: ListTile(
                  title: Text(
                    _selectedDate == null
                        ? "Nhấn để chọn ngày"
                        : "${_selectedDate!.day.toString().padLeft(2, '0')}/"
                        "${_selectedDate!.month.toString().padLeft(2, '0')}/"
                        "${_selectedDate!.year}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _selectedDate == null ? Colors.grey : Colors.blue.shade700,
                    ),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );

                    if (picked != null) {
                      setState(() {
                        _selectedDate = picked;
                        _selectedSession = null;
                        _selectedTimeSlot = null;
                        _slotCounts.clear();
                      });
                      _loadSlotCounts();
                    }
                  },
                ),
              ),

              const SizedBox(height: 20),
              if (_selectedDate != null) ...[
                const Text("Chọn Buổi Khám", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedSession,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  hint: const Text("Chọn buổi"),
                  items: timeSlots.keys
                      .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s),
                  ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedSession = val;
                      _selectedTimeSlot = null;
                      _slotCounts.clear();
                    });
                    _loadSlotCounts();
                  },
                ),
              ],

              const SizedBox(height: 20),
              if (_selectedSession != null) ...[
                const Text("Chọn Khung Giờ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: timeSlots[_selectedSession]!.map((slot) {
                    final count = _slotCounts[slot] ?? 0;
                    final remaining = maxPatientsPerSlot - count;
                    final expired = _selectedDate != null &&
                        _isSlotExpired(_selectedDate!, slot);

                    final disabled = remaining <= 0 || expired;

                    return ChoiceChip(
                      selected: _selectedTimeSlot == slot,
                      selectedColor: Colors.blue.shade700,
                      labelStyle: TextStyle(color: _selectedTimeSlot == slot ? Colors.white : Colors.black),
                      onSelected: disabled
                          ? null
                          : (_) {
                        setState(() {
                          _selectedTimeSlot = slot;
                        });
                      },
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(slot, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              expired
                                  ? "Hết giờ"
                                  : remaining <= 0
                                  ? "Đã đủ"
                                  : "$remaining chỗ",
                              style: TextStyle(
                                fontSize: 11,
                                color: _selectedTimeSlot == slot ? Colors.white70 : (expired ? Colors.grey : (remaining <= 0 ? Colors.red : Colors.green)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _submit,
                  child: const Text("XÁC NHẬN ĐẶT LỊCH", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
