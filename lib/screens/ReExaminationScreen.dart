import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/appointment.dart';
import '../models/examination.dart';
import '../services/examination_service.dart';
import '../services/prescription_service.dart';

class ReExaminationScreen extends StatefulWidget {
  final Appointment appointment;
  final Examination examination;
  const ReExaminationScreen({
    super.key,
    required this.appointment,
    required this.examination,
  });
  @override
  State<ReExaminationScreen> createState() => _ReExaminationScreenState();
}
class _ReExaminationScreenState extends State<ReExaminationScreen> {
  final examinationService = ExaminationService();
  final prescriptionService = PrescriptionService();
  DateTime? reExamDate;
  bool saving = false;
  bool loading = true;
  String formatDate(DateTime d) =>
      DateFormat("dd/MM/yyyy").format(d);
  @override
  void initState() {
    super.initState();
    _loadReExaminationDate();
  }
  Future<void> _loadReExaminationDate() async {
    final date =
    await prescriptionService.getReExaminationDateByAppointment(
      widget.appointment.id!,
    );
    setState(() {
      reExamDate = date;
      loading = false;
    });
  }
  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: reExamDate ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      setState(() => reExamDate = picked);
    }
  }
  Future<void> saveReExam() async {
    if (reExamDate == null) return;
    setState(() => saving = true);
    await examinationService.updateReExaminationDate(
      widget.examination.examId!,
      reExamDate!,
    );
    setState(() => saving = false);
    Navigator.popUntil(context, (route) => route.isFirst);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📅 Hẹn tái khám")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(widget.appointment.patientName),
                subtitle: Text(
                  "Chẩn đoán: ${widget.examination.diagnosis}",
                ),
              ),
            ),

            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Ngày tái khám"),
              subtitle: Text(
                reExamDate == null
                    ? "Chưa hẹn"
                    : formatDate(reExamDate!),
                style: TextStyle(
                  color: reExamDate == null
                      ? Colors.red
                      : Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: ElevatedButton(
                onPressed: pickDate,
                child: const Text("Chọn ngày"),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                saving || reExamDate == null ? null : saveReExam,
                child: Text(
                  saving ? "Đang lưu..." : "Lưu & Hoàn tất",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
