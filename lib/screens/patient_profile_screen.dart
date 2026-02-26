import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import '../services/medical_record_service.dart';

class PatientProfileScreen extends StatelessWidget {
  final String patientId;
  final String patientName;

  const PatientProfileScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    final service = MedicalRecordService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hồ sơ bệnh án"),
      ),
      body: FutureBuilder<List<MedicalRecord>>(
        future: service.getRecordsByPatient(patientId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final records = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Center(
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 45,
                        child: Icon(Icons.person, size: 45),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        patientName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Mã bệnh nhân: $patientId",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),


                if (records.isEmpty)
                  const Center(
                    child: Text(
                      "Chưa có hồ sơ bệnh án",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),


                if (records.isNotEmpty) ...[
                  _sectionTitle("Lịch sử khám bệnh"),

                  ...records.map(
                        (r) => _recordCard(r),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }


  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _recordCard(MedicalRecord record) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatDate(record.createdAt),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 6),

            Text("Bác sĩ: ${record.doctorName}"),
            Text("Khoa: ${record.department}"),

            const Divider(height: 20),
            _row("Chuẩn đoán", record.diagnosis),
            _row("Triệu chứng", record.symptoms),
            _row("Ghi chú", record.note),

            const SizedBox(height: 8),

            if (record.diseases.isNotEmpty) ...[
              const Text(
                "Bệnh liên quan:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 6,
                children: record.diseases
                    .map((d) => Chip(label: Text(d)))
                    .toList(),
              ),
            ],

            const SizedBox(height: 8),

            if (record.allergies.isNotEmpty) ...[
              const Text(
                "Dị ứng:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 6,
                children: record.allergies
                    .map(
                      (a) => Chip(
                    label: Text(a),
                    backgroundColor: Colors.red.shade50,
                  ),
                )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black),
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }
}
