import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  final User doctor;
  const DoctorAppointmentsScreen({super.key, required this.doctor});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState
    extends State<DoctorAppointmentsScreen> {
  final service = AppointmentService();
  List<Appointment> appointments = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await service.getAppointments();
    setState(() {
      appointments = data
          .where((a) =>
      a.doctorId == widget.doctor.id &&
          a.status == 'pending')
          .toList();
    });
  }

  Future<void> approve(String id) async {
    await service.updateStatus(id, 'approved');
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Duyệt lịch khám")),
      body: appointments.isEmpty
          ? const Center(child: Text("Không có lịch hẹn chờ duyệt"))
          : ListView.builder(
        itemCount: appointments.length,
        itemBuilder: (_, i) {
          final a = appointments[i];
          return Card(
            child: ListTile(
              title: Text(a.patientName),
              subtitle: Text("${a.date} | ${a.timeSlot}"),
              trailing: ElevatedButton(
                onPressed: () {
                  approve(a.id);
                },
                child: const Text("Duyệt"),
              ),
            ),
          );
        },
      ),
    );
  }
}
