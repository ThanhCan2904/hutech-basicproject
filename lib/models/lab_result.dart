class LabResult {
  final String id;
  final String appointmentId;
  final String patientId;
  final String patientName;
  final String doctorName;
  final String department;
  final String reason;
  final List<String> labTypes;
  final String status;
  final String sampleId;
  final Map<String, dynamic> resultData;
  final String diagnosis;
  final DateTime createdAt;
  final DateTime scheduledDate;
  final DateTime completedAt;

  LabResult({
    required this.id,
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    required this.doctorName,
    required this.department,
    required this.reason,
    required this.labTypes,
    required this.status,
    required this.sampleId,
    required this.resultData,
    required this.diagnosis,
    required this.createdAt,
    required this.scheduledDate,
    required this.completedAt,
  });

  factory LabResult.fromJson(Map<String, dynamic> json) {
    return LabResult(
      id: json["id"],
      appointmentId: json["appointmentId"],
      patientId: json["patientId"],
      patientName: json["patientName"],
      doctorName: json["doctorName"],
      department: json["department"],
      reason: json["reason"],
      labTypes: List<String>.from(json["labTypes"]),
      status: json["status"],
      sampleId: json["sampleId"],
      resultData: Map<String, dynamic>.from(json["resultData"]),
      diagnosis: json["diagnosis"],
      createdAt: DateTime.parse(json["createdAt"]),
      scheduledDate: DateTime.parse(json["scheduledDate"]),
      completedAt: DateTime.parse(json["completedAt"]),
    );
  }
}
