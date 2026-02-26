import 'package:flutter/material.dart';
import '../models/examination.dart';
import '../models/appointment.dart';

class ExaminationSummaryScreen extends StatelessWidget {
  final Examination examination;
  final Appointment appointment;

  const ExaminationSummaryScreen({
    super.key,
    required this.examination,
    required this.appointment,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text("Tóm tắt hồ sơ khám"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoCard(),
            const SizedBox(height: 16),
            _contentCard("Triệu chứng", examination.symptoms),
            _contentCard("Chẩn đoán", examination.diagnosis),
            _contentCard("Ghi chú", examination.note),
            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text(
                  "Hoàn tất & quay về",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _infoCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: const Icon(Icons.person),
        title: Text(appointment.patientName),
        subtitle: Text(
          "Ngày khám: ${appointment.date}\nGiờ: ${appointment.timeSlot}",
        ),
      ),
    );
  }

  Widget _contentCard(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(content.isEmpty ? "Không có" : content),
          ],
        ),
      ),
    );
  }
}
