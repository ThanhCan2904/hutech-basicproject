import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine.dart';
import 'package:intl/intl.dart';
class MedicineService {
  final _ref =
  FirebaseFirestore.instance.collection('medicine');

  Stream<List<Medicine>> getMedicines() {
    return _ref.snapshots().map((snap) {
      return snap.docs
          .map((d) => Medicine.fromMap(d.data(), d.id))
          .toList();
    });
  }
}
