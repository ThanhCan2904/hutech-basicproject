import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../models/appointment.dart';
import '../models/examination.dart';
import '../models/prescription_medicine.dart';

class PrescriptionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<void> createPrescription({
    required Appointment appointment,
    required Examination examination,
    required List<PrescriptionMedicine> medicines,
    required int total,
  }) async {
    await _db.collection('prescriptions').add({
      'appointmentId': appointment.id,
      'patientId': appointment.patientId,
      'patientName': appointment.patientName,
      'doctorId': appointment.doctorId,
      'doctorName': appointment.doctorName,
      'diagnosis': examination.diagnosis,
      'reExaminationDate': examination.reExaminationDate,
      'total': total,
      'createdAt': Timestamp.now(),
      'medicines': medicines.map((m) => m.toJson()).toList(),
    });
  }
  Future<List<PrescriptionMedicine>> getByAppointment(
      String appointmentId,
      ) async {
    try {
      final snap = await _db
          .collection('prescriptions')
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return [];
      final data = snap.docs.first.data();
      final List meds = data['medicines'] ?? [];
      return meds
          .map((e) => PrescriptionMedicine.fromMap(e))
          .toList()
          .cast<PrescriptionMedicine>();
    } catch (e) {
      print('❌ Get prescription medicines error: $e');
      return [];
    }
  }
  Future<DateTime?> getReExaminationDateByAppointment(
      String appointmentId,
      ) async {
    try {
      final snap = await _db
          .collection('prescriptions')
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      final data = snap.docs.first.data();
      final rawDate = data['reExaminationDate'];
      if (rawDate == null) return null;
      if (rawDate is Timestamp) {
        return rawDate.toDate();
      }
      return null;
    } catch (e) {
      print('❌ Get re-examination date error: $e');
      return null;
    }
  }
}
