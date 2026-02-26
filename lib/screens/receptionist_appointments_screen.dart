import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/user.dart';
import '../services/appointment_service.dart';

class ReceptionistAppointmentsScreen extends StatefulWidget {
  final User currentUser; 
  final String counter;   

  const ReceptionistAppointmentsScreen({
    super.key,
    required this.currentUser,
    required this.counter,
  });

  @override
  State<ReceptionistAppointmentsScreen> createState() =>
      _ReceptionistAppointmentsScreenState();
}

class _ReceptionistAppointmentsScreenState
    extends State<ReceptionistAppointmentsScreen> {
  final AppointmentService service = AppointmentService();

  List<Appointment> appointments = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadAppointments();
  }

  Future<void> loadAppointments() async {
    setState(() => loading = true);
    final data = await service.getAppointmentsByCounter(widget.counter);
    setState(() {
      appointments = data;
      loading = false;
    });
  }
  void _showAssignNurseDialog(Appointment app) async {
    List<User> nurses = await service.getNursesByDepartment(app.department);
    if (!mounted) return;
    if (nurses.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Thông báo"),
          content: Text("Không có y tá nào thuộc khoa ${app.department} để phân công. Vui lòng kiểm tra lại."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng"))
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Chọn y tá phụ trách - Khoa ${app.department}"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: nurses.length,
            itemBuilder: (context, index) {
              final nurse = nurses[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(nurse.name),
                subtitle: Text(nurse.email),
                onTap: () async {
                  await service.updateStatus(
                    app.id,
                    'approved',
                    approvedById: widget.currentUser.id,
                    approvedByName: widget.currentUser.name,
                    assignedNurseId: nurse.email,
                    assignedNurseName: nurse.name,
                  );

                  if (mounted) {
                    Navigator.pop(context);
                    loadAppointments();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("✅ Đã duyệt & phân cho y tá: ${nurse.name}")),
                    );
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy"))
        ],
      ),
    );
  }

  Future<void> cancelAppointment(String id) async {
    final ok = await service.updateStatus(
      id,
      'cancelled',
      reason: "Lễ tân ${widget.currentUser.name} đã hủy lịch.",
    );

    if (ok) {
      loadAppointments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Đã huỷ lịch khám")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: Text("Duyệt lịch – Quầy ${widget.counter}"),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : appointments.isEmpty
          ? const Center(child: Text("Không có lịch cần duyệt", style: TextStyle(fontSize: 16)))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final a = appointments[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              title: Text(a.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Bác sĩ: ${a.doctorName}\nKhoa: ${a.department}\nGiờ: ${a.timeSlot}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => _showAssignNurseDialog(a),
                    tooltip: "Duyệt & Phân công",
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => cancelAppointment(a.id),
                    tooltip: "Hủy lịch",
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
