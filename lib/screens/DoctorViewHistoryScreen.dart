import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/examination.dart';
import '../models/prescription_medicine.dart';
import '../services/examination_service.dart';
import '../services/prescription_service.dart';

class DoctorViewHistoryScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const DoctorViewHistoryScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<DoctorViewHistoryScreen> createState() =>
      _DoctorViewHistoryScreenState();
}

class _DoctorViewHistoryScreenState
    extends State<DoctorViewHistoryScreen> {

  final examinationService = ExaminationService();
  final prescriptionService = PrescriptionService();

  DateTime? selectedDate;
  String? selectedDoctor;

  String formatDate(DateTime d) =>
      DateFormat('dd/MM/yyyy').format(d);
  String formatDateTime(DateTime d) =>
      DateFormat('HH:mm dd/MM/yyyy').format(d);
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📚 Lịch sử khám bệnh"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            tooltip: "Chọn ngày khám",
            onPressed: _pickDate,
          ),
          if (selectedDate != null || selectedDoctor != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: "Xóa bộ lọc",
              onPressed: () {
                setState(() {
                  selectedDate = null;
                  selectedDoctor = null;
                });
              },
            ),
        ],
      ),

      body: StreamBuilder<List<Examination>>(
        stream: examinationService.getByPatient(widget.patientId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allExams = snapshot.data!;
          if (allExams.isEmpty) {
            return const Center(child: Text("Chưa có lịch sử khám"));
          }
          final doctors = allExams
              .map((e) => e.doctorName)
              .toSet()
              .toList();
          final exams = allExams.where((e) {

            if (selectedDate != null) {
              final d = selectedDate!;
              if (e.createdAt.year != d.year ||
                  e.createdAt.month != d.month ||
                  e.createdAt.day != d.day) {
                return false;
              }
            }
            if (selectedDoctor != null &&
                e.doctorName != selectedDoctor) {
              return false;
            }
            return true;
          }).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    if (selectedDate != null)
                      Expanded(
                        child: Text(
                          "📅 ${formatDate(selectedDate!)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    DropdownButton<String>(
                      hint: const Text("👨‍⚕️ Bác sĩ"),
                      value: selectedDoctor,
                      items: doctors.map((d) {
                        return DropdownMenuItem(
                          value: d,
                          child: Text(d),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => selectedDoctor = value);
                      },
                    ),
                  ],
                ),
              ),

              const Divider(),
              Expanded(
                child: exams.isEmpty
                    ? const Center(
                  child: Text("Không có kết quả phù hợp"),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: exams.length,
                  itemBuilder: (_, i) {
                    final e = exams[i];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              "Ngày khám: ${formatDate(e.createdAt)}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Divider(height: 30),
                          _sectionTitle("Bác sĩ & Khoa"),
                          Text("👨‍⚕️ Bác sĩ: ${e.doctorName}"),
                          Text("🏥 Khoa: ${e.department}"),
                          const SizedBox(height: 16),
                          _sectionTitle("Triệu chứng"),
                          Text(
                            e.symptoms.trim().isEmpty
                                ? "Không ghi nhận"
                                : e.symptoms,
                          ),
                          const SizedBox(height: 16),
                          _sectionTitle("Chẩn đoán"),
                          Text(e.diagnosis),
                          const SizedBox(height: 20),
                          _sectionTitle("Đơn thuốc"),
                          FutureBuilder<List<PrescriptionMedicine>>(
                            future: prescriptionService
                                .getByAppointment(e.appointmentId),
                            builder: (context, snap) {
                              if (!snap.hasData ||
                                  snap.data!.isEmpty) {
                                return const Text("Không có đơn thuốc");
                              }
                              final meds = snap.data!;

                              return Column(
                                children: meds.map((m) {
                                  return Text(
                                    "• ${m.name} – ${m.dosage}",
                                  );
                                }).toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          _sectionTitle("Ghi chú"),
                          Text(
                            e.note.trim().isEmpty
                                ? "Không có ghi chú"
                                : e.note,
                            style: const TextStyle(
                                fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "⏱ ${formatDateTime(e.createdAt)}",
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }
}
