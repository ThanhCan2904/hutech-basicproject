import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/medical_record.dart';
import '../services/medical_record_service.dart';

class DoctorWriteRecordScreen extends StatefulWidget {
  final User doctor;
  final User patient;

  const DoctorWriteRecordScreen({
    super.key,
    required this.doctor,
    required this.patient,
  });

  @override
  State<DoctorWriteRecordScreen> createState() =>
      _DoctorWriteRecordScreenState();
}

class _DoctorWriteRecordScreenState
    extends State<DoctorWriteRecordScreen> {
  final service = MedicalRecordService();

  final diagnosisCtrl = TextEditingController();
  final symptomsCtrl = TextEditingController();
  final noteCtrl = TextEditingController();

  final List<String> diseases = [];
  final List<String> allergies = [];

  void saveRecord() async {
    final record = MedicalRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: widget.patient.id,
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      department: widget.doctor.department,
      diagnosis: diagnosisCtrl.text,
      symptoms: symptomsCtrl.text,
      note: noteCtrl.text,
      diseases: diseases,
      allergies: allergies,
      createdAt: DateTime.now(),
    );

    await service.addRecord(record);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã lưu hồ sơ bệnh án")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ghi hồ sơ bệnh án"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _field("Chuẩn đoán", diagnosisCtrl),
            _field("Triệu chứng", symptomsCtrl),
            _field("Ghi chú", noteCtrl),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: saveRecord,
              child: const Text("LƯU HỒ SƠ"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
