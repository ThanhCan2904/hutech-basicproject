import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  final User patient;

  const PatientAppointmentsScreen({
    super.key,
    required this.patient,
  });

  @override
  State<PatientAppointmentsScreen> createState() =>
      _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState
    extends State<PatientAppointmentsScreen> {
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
    final data = await service.getAppointmentsByPatientEmail(widget.patient.email);
    setState(() {
      appointments = data;
      loading = false;
    });
  }

  Color statusColor(String status) {
    switch (status) {
      case 'approved': return Colors.green;
      case 'pending': return Colors.orange;
      case 'cancelled': return Colors.red;
      case 'examined': return Colors.blue;
      default: return Colors.grey;
    }
  }

  String statusText(String status) {
    switch (status) {
      case 'approved': return "Đã duyệt";
      case 'pending': return "Chờ duyệt";
      case 'cancelled': return "Đã huỷ";
      case 'examined': return "Đã khám";
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: const Text("Lịch khám của tôi"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadAppointments)
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadAppointments,
              child: appointments.isEmpty
                  ? const Center(child: Text("Bạn chưa có lịch khám nào"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: appointments.length,
                      itemBuilder: (context, index) {
                        final a = appointments[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(left: BorderSide(color: statusColor(a.status), width: 5)),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text("Bác sĩ: ${a.doctorName}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                                    Chip(
                                      label: Text(statusText(a.status), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      backgroundColor: statusColor(a.status),
                                    ),
                                  ],
                                ),
                                Text("🏥 Khoa: ${a.department}", style: const TextStyle(color: Colors.blueGrey, fontSize: 14)),
                                const Divider(height: 24),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_month, size: 18, color: Colors.blue),
                                    const SizedBox(width: 8),
                                    Text(a.date, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 20),
                                    const Icon(Icons.access_time, size: 18, color: Colors.blue),
                                    const SizedBox(width: 8),
                                    Text(a.timeSlot, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (a.approvedByName != null && a.approvedByName!.isNotEmpty)
                                  _buildInfoRow(Icons.person_pin, "Người duyệt:", a.approvedByName!, Colors.teal),
                                if (a.assignedNurseName != null && a.assignedNurseName!.isNotEmpty)
                                  _buildInfoRow(Icons.assignment_ind, "Y tá phụ trách:", a.assignedNurseName!, Colors.orange),
                                if (a.vitalSignsRecordedByName != null && a.vitalSignsRecordedByName!.isNotEmpty)
                                  _buildInfoRow(Icons.monitor_heart, "Ghi DHST bởi:", a.vitalSignsRecordedByName!, Colors.blue),
                                if (a.status == 'cancelled' && a.cancelReason.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text("Lý do hủy: ${a.cancelReason}", style: const TextStyle(color: Colors.red, fontStyle: FontStyle.italic)),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text("$label ", style: TextStyle(color: color.withOpacity(0.8), fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
        ],
      ),
    );
  }
}
