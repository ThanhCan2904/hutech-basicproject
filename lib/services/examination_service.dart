import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/examination.dart';

class ExaminationService {
  final CollectionReference<Map<String, dynamic>> _ref =
  FirebaseFirestore.instance.collection('examinations');
  Future<bool> create(Examination exam) async {
    try {
      final doc = (exam.examId != null && exam.examId!.isNotEmpty)
          ? _ref.doc(exam.examId)
          : _ref.doc();

      await doc.set(
        exam.copyWith(examId: doc.id).toMap(),
      );

      return true;
    } catch (e) {
      print('❌ Create examination error: $e');
      return false;
    }
  }
  Future<String?> createAndReturnId(Examination exam) async {
    try {
      final doc = _ref.doc();

      await doc.set(
        exam.copyWith(examId: doc.id).toMap(),
      );

      return doc.id;
    } catch (e) {
      print('❌ Create exam & return id error: $e');
      return null;
    }
  }
  Future<void> updateReExaminationDate(
      String examId,
      DateTime date,
      ) async {
    await FirebaseFirestore.instance
        .collection('examinations')
        .doc(examId)
        .update({
      'reExaminationDate': Timestamp.fromDate(date),
    });
  }
  Future<Examination?> getByAppointment(String appointmentId) async {
    try {
      final snap = await _ref
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();

      if (snap.docs.isEmpty) return null;

      return Examination.fromMap({
        ...snap.docs.first.data(),
        'examId': snap.docs.first.id,
      });
    } catch (e) {
      print('❌ Get examination by appointment error: $e');
      return null;
    }
  }

  Stream<List<Examination>> getByPatient(String patientId) {
    return _ref
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) => Examination.fromMap({
          ...doc.data(),
          'examId': doc.id,
        }),
      )
          .toList(),
    );
  }
}
