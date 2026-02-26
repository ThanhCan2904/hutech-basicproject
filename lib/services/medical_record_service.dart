import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medical_record.dart';
import 'package:intl/intl.dart';

class MedicalRecordService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'medical_records';

  Future<void> addRecord(MedicalRecord record) async {
    try {
      await _firestore.collection(collection).add({
        "patientId": record.patientId,
        "doctorId": record.doctorId,
        "doctorName": record.doctorName,
        "department": record.department,
        "diagnosis": record.diagnosis,
        "symptoms": record.symptoms,
        "note": record.note,
        "diseases": record.diseases,
        "allergies": record.allergies,
        "createdAt": record.createdAt.toIso8601String(),
      });
    } catch (e) {
      print("Add Record Error: $e");
    }
  }

  Future<List<MedicalRecord>> getRecordsByPatient(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('patientId', isEqualTo: patientId)
          .get();

      final list = snapshot.docs.map((doc) {
        final data = doc.data();
        return MedicalRecord(
          id: doc.id,
          patientId: data['patientId'],
          doctorId: data['doctorId'],
          doctorName: data['doctorName'] ?? '',
          department: data['department'] ?? '',
          diagnosis: data['diagnosis'] ?? '',
          symptoms: data['symptoms'] ?? '',
          note: data['note'] ?? '',
          diseases: List<String>.from(data['diseases'] ?? []),
          allergies: List<String>.from(data['allergies'] ?? []),
          createdAt: DateTime.tryParse(data['createdAt']) ?? DateTime.now(),
        );
      }).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (e) {
      print("Get Records Error: $e");
      return [];
    }
  }
}