import 'prescription_medicine.dart';

class Prescription {
  final String? id;
  final String examId;
  final String patientId;
  final String doctorId;
  final List<PrescriptionMedicine> medicines;
  final String note;
  final DateTime createdAt;

  Prescription({
    this.id,
    required this.examId,
    required this.patientId,
    required this.doctorId,
    required this.medicines,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'examId': examId,
      'patientId': patientId,
      'doctorId': doctorId,
      'medicines': medicines.map((m) => m.toJson()).toList(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
