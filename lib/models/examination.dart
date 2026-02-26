import 'package:cloud_firestore/cloud_firestore.dart';

class Examination {
  final String? examId;
  final String appointmentId;

  final String patientId;
  final String patientName;

  final String doctorId;
  final String doctorName;

  final String department;

  final String symptoms;
  final String diagnosis;
  final String note;

  final DateTime? reExaminationDate;
  final DateTime createdAt;
  final String status;

  const Examination({
    this.examId,
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.symptoms,
    required this.diagnosis,
    required this.note,
    this.reExaminationDate,
    required this.createdAt,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'examId': examId,
      'appointmentId': appointmentId,
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'department': department,
      'symptoms': symptoms,
      'diagnosis': diagnosis,
      'note': note,
      'reExaminationDate':
      reExaminationDate != null ? Timestamp.fromDate(reExaminationDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }

  factory Examination.fromMap(Map<String, dynamic> map) {
    return Examination(
      examId: map['examId'],
      appointmentId: map['appointmentId'] ?? '',
      patientId: map['patientId'] ?? '',
      patientName: map['patientName'] ?? '',
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      department: map['department'] ?? '',
      symptoms: map['symptoms'] ?? '',
      diagnosis: map['diagnosis'] ?? '',
      note: map['note'] ?? '',

      reExaminationDate: map['reExaminationDate'] != null
          ? (map['reExaminationDate'] as Timestamp).toDate()
          : null,

      createdAt: (map['createdAt'] as Timestamp).toDate(),
      status: map['status'] ?? '',
    );
  }

  Examination copyWith({
    String? examId,
    DateTime? reExaminationDate,
    String? status,
  }) {
    return Examination(
      examId: examId ?? this.examId,
      appointmentId: appointmentId,
      patientId: patientId,
      patientName: patientName,
      doctorId: doctorId,
      doctorName: doctorName,
      department: department,
      symptoms: symptoms,
      diagnosis: diagnosis,
      note: note,
      reExaminationDate: reExaminationDate ?? this.reExaminationDate,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}
