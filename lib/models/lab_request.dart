import 'package:cloud_firestore/cloud_firestore.dart';

class LabRequest {
  final String id;
  final String appointmentId;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String department;
  final String reason;
  final List<String> labTypes;
  final String status;
  final DateTime createdAt;
  final DateTime scheduledDate;
  
  final Map<String, dynamic>? resultData;
  final String? diagnosis;
  final DateTime? completedAt;
  final String? sampleId;

  LabRequest({
    this.id = '',
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.reason,
    required this.labTypes,
    this.status = 'pending',
    required this.createdAt,
    required this.scheduledDate,
    this.resultData,
    this.diagnosis,
    this.completedAt,
    this.sampleId,
  });

  static DateTime _parseDate(dynamic date) {
    if (date is Timestamp) return date.toDate();
    if (date is String) return DateTime.parse(date);
    return DateTime.now();
  }

  factory LabRequest.fromJson(Map<String, dynamic> json, String docId) {
    return LabRequest(
      id: docId,
      appointmentId: json['appointmentId'] ?? '',
      patientId: json['patientId'] ?? '',
      patientName: json['patientName'] ?? '',
      doctorId: json['doctorId'] ?? '',
      doctorName: json['doctorName'] ?? '',
      department: json['department'] ?? '',
      reason: json['reason'] ?? '',
      labTypes: List<String>.from(json['labTypes'] ?? []),
      status: json['status'] ?? 'pending',
      createdAt: _parseDate(json['createdAt']),
      scheduledDate: _parseDate(json['scheduledDate']),
      resultData: json['resultData'],
      diagnosis: json['diagnosis'],
      completedAt: json['completedAt'] != null ? _parseDate(json['completedAt']) : null,
      sampleId: json['sampleId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appointmentId': appointmentId,
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'department': department,
      'reason': reason,
      'labTypes': labTypes,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'resultData': resultData,
      'diagnosis': diagnosis,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'sampleId': sampleId,
    };
  }
}
