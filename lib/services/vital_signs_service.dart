import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class VitalSignsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'vital_signs';
  Future<void> addVitalSigns(Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).add({
        ...data,
        "createdAt": FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Add Vital Error: $e");
      throw Exception('Lỗi lưu chỉ số sinh tồn');
    }
  }
  Future<void> updateVitalSigns(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        ...data,
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Update Vital Error: $e");
      throw Exception('Lỗi cập nhật chỉ số sinh tồn');
    }
  }
  Future<bool> hasVitalSigns(String appointmentId) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint("Check Exist Error: $e");
      return false;
    }
  }
  Future<List<Map<String, dynamic>>> getVitalSignsByPatient(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('patientId', isEqualTo: patientId)
          .orderBy('updatedAt', descending: true)
          .get();
      return snapshot.docs.map((doc) {
        return {
          "id": doc.id,
          ...doc.data(),
        };
      }).toList();
    } catch (e) {
      debugPrint("Get Vitals Error: $e");
      return [];
    }
  }
  Future<Map<String, dynamic>?> getVitalSignsByAppointment(String appointmentId) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return {
        "id": doc.id,
        ...doc.data(),
      };
    } catch (e) {
      debugPrint("Get Vital By Appointment Error: $e");
      return null;
    }
  }
  Future<void> upsertVitalSigns(String appointmentId, Map<String, dynamic> data) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) {
        await addVitalSigns(data);
      } else {
        await updateVitalSigns(snapshot.docs.first.id, data);
      }
    } catch (e) {
      debugPrint("Upsert Vital Error: $e");
      throw Exception('Lỗi xử lý chỉ số sinh tồn');
    }
  }
}