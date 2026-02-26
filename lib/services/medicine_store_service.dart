import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine_store.dart';
import 'package:intl/intl.dart';

class MedicineStoreService {
  final _ref = FirebaseFirestore.instance.collection('medicine_store');

  Future<List<MedicineStore>> getAll() async {
    final snap = await _ref.get();
    return snap.docs
        .map((d) => MedicineStore.fromMap(d.id, d.data()))
        .toList();
  }
}
