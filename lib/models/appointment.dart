import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;

  final String patientId;
  final String patientName;
  final String patientEmail;

  final String doctorId;
  final String doctorName;
  final String department;

  final String date;
  final String session;
  final String timeSlot;

  final String shift;
  final String counter;

  final String status;
  final String cancelReason;

  final bool isReviewed;
  final int? rating;
  final String? comment;

  final DateTime? reExaminationDate;

  final String? approvedById;
  final String? approvedByName;
  final String? assignedNurseId;
  final String? assignedNurseName;
  final String? vitalSignsRecordedById;
  final String? vitalSignsRecordedByName;

  Appointment({
    this.id = '',
    required this.patientId,
    required this.patientName,
    this.patientEmail = '',
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.date,
    required this.session,
    required this.timeSlot,
    String? shift,
    String? counter,
    required this.status,
    this.cancelReason = '',
    this.isReviewed = false,
    this.rating,
    this.comment,
    this.reExaminationDate,
    this.approvedById,
    this.approvedByName,
    this.assignedNurseId,
    this.assignedNurseName,
    this.vitalSignsRecordedById,
    this.vitalSignsRecordedByName,
  })  : shift = shift ?? session,
        counter = counter ?? 'A';

  DateTime get startDateTime {
    try {
      final startTime = timeSlot.split('-')[0].trim();
      return DateFormat("yyyy-MM-dd HH:mm")
          .parse("$date $startTime");
    } catch (_) {
      return DateTime.now();
    }
  }

  factory Appointment.fromJson(
      Map<String, dynamic> json,
      String docId,
      ) {
    final String timeS = json['timeSlot']?.toString() ?? '';

    String autoShift = json['session'] ?? 'Sáng';
    if (timeS.isNotEmpty) {
      final hour = int.tryParse(timeS.split(':')[0]) ?? 0;
      if (hour >= 11 && hour < 14) autoShift = 'Trưa';
      else if (hour >= 17) autoShift = 'Khám ngoài giờ';
      else if (hour >= 12) autoShift = 'Chiều';
    }

    return Appointment(
      id: docId,
      patientId: json['patientId'] ?? '',
      patientName: json['patientName'] ?? '',
      patientEmail: json['patientEmail'] ?? '',
      doctorId: json['doctorId'] ?? '',
      doctorName: json['doctorName'] ?? '',
      department: json['department'] ?? '',
      date: json['date'] ?? '',
      session: json['session'] ?? '',
      timeSlot: timeS,
      shift: json['shift'] ?? autoShift,
      counter: json['counter'] ?? 'A',
      status: json['status'] ?? 'pending',
      cancelReason: json['cancelReason'] ?? '',
      isReviewed: json['isReviewed'] ?? false,
      rating: json['rating'],
      comment: json['comment'],
      reExaminationDate: json['reExaminationDate'] != null
          ? (json['reExaminationDate'] as Timestamp).toDate()
          : null,
      approvedById: json['approvedById'],
      approvedByName: json['approvedByName'],
      assignedNurseId: json['assignedNurseId'],
      assignedNurseName: json['assignedNurseName'],
      vitalSignsRecordedById: json['vitalSignsRecordedById'],
      vitalSignsRecordedByName: json['vitalSignsRecordedByName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "patientId": patientId,
      "patientName": patientName,
      "patientEmail": patientEmail,
      "doctorId": doctorId,
      "doctorName": doctorName,
      "department": department,
      "date": date,
      "session": session,
      "timeSlot": timeSlot,
      "shift": shift,
      "counter": counter,
      "status": status,
      "cancelReason": cancelReason,
      "isReviewed": isReviewed,
      "rating": rating,
      "comment": comment,
      "reExaminationDate":
      reExaminationDate != null
          ? Timestamp.fromDate(reExaminationDate!)
          : null,
      "approvedById": approvedById,
      "approvedByName": approvedByName,
      "assignedNurseId": assignedNurseId,
      "assignedNurseName": assignedNurseName,
      "vitalSignsRecordedById": vitalSignsRecordedById,
      "vitalSignsRecordedByName": vitalSignsRecordedByName,
      "updatedAt": Timestamp.now(),
    };
  }

  Appointment copyWith({
    String? id,
    String? status,
    String? cancelReason,
    bool? isReviewed,
    int? rating,
    String? comment,
    DateTime? reExaminationDate,
    String? approvedById,
    String? approvedByName,
    String? assignedNurseId,
    String? assignedNurseName,
    String? vitalSignsRecordedById,
    String? vitalSignsRecordedByName,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId,
      patientName: patientName,
      patientEmail: patientEmail,
      doctorId: doctorId,
      doctorName: doctorName,
      department: department,
      date: date,
      session: session,
      timeSlot: timeSlot,
      shift: shift,
      counter: counter,
      status: status ?? this.status,
      cancelReason: cancelReason ?? this.cancelReason,
      isReviewed: isReviewed ?? this.isReviewed,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      reExaminationDate:
      reExaminationDate ?? this.reExaminationDate,
      approvedById: approvedById ?? this.approvedById,
      approvedByName: approvedByName ?? this.approvedByName,
      assignedNurseId: assignedNurseId ?? this.assignedNurseId,
      assignedNurseName: assignedNurseName ?? this.assignedNurseName,
      vitalSignsRecordedById: vitalSignsRecordedById ?? this.vitalSignsRecordedById,
      vitalSignsRecordedByName: vitalSignsRecordedByName ?? this.vitalSignsRecordedByName,
    );
  }
}
