class MedicalRecord {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final String department;
  final String diagnosis;
  final String symptoms;
  final String note;
  final List<String> diseases;
  final List<String> allergies;
  final DateTime createdAt;

  MedicalRecord({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.diagnosis,
    required this.symptoms,
    required this.note,
    required this.diseases,
    required this.allergies,
    required this.createdAt,
  });
}
