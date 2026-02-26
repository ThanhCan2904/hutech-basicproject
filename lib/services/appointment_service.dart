import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../models/user.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String collectionName = 'Schedule'; 

  Future<void> _detectCollection() async {
    var snapshot = await _firestore.collection('Schedule').limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      collectionName = 'Schedule';
      return;
    }
    snapshot = await _firestore.collection('schedule').limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      collectionName = 'schedule';
      return;
    }
    snapshot = await _firestore.collection('appointments').limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      collectionName = 'appointments';
    }
  }

  Future<void> cancelExpiredAppointments() async {
    try {
      await _detectCollection();
      final now = DateTime.now();
      final todayStr = DateFormat('yyyy-MM-dd').format(now);
      final snapshot = await _firestore
          .collection(collectionName)
          .where('status', whereIn: ['pending', 'approved'])
          .get();

      final batch = _firestore.batch();
      bool hasUpdates = false;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final String apptDate = data['date'] ?? "";
        if (apptDate.compareTo(todayStr) < 0) {
          batch.update(doc.reference, {
            'status': 'cancelled',
            'cancelReason': 'Hệ thống tự động hủy do quá ngày khám',
            'updatedAt': Timestamp.now(),
          });
          hasUpdates = true;
        }
      }

      if (hasUpdates) {
        await batch.commit();
        print("✅ Đã tự động hủy các lịch khám quá hạn (ngày cũ).");
      }
    } catch (e) {
      print("Lỗi tự động hủy lịch: $e");
    }
  }

  Future<List<Appointment>> getAppointments() async {
    try {
      await _detectCollection();
      await cancelExpiredAppointments();
      
      final snapshot = await _firestore.collection(collectionName).get();
      
      return snapshot.docs.map((doc) {
        try {
          return Appointment.fromJson(doc.data(), doc.id);
        } catch (e) {
          return null;
        }
      }).whereType<Appointment>().toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      return [];
    }
  }

  Future<List<Appointment>> getDoctorSchedule(String doctorId) async {
    try {
      await _detectCollection();
      await cancelExpiredAppointments();
      final snapshot = await _firestore
          .collection(collectionName)
          .where('doctorId', isEqualTo: doctorId)
          .get();

      return snapshot.docs.map((doc) => Appointment.fromJson(doc.data(), doc.id)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Appointment>> getAppointmentsByCounter(String counter) async {
    try {
      await _detectCollection();
      await cancelExpiredAppointments();
      final snapshot = await _firestore
          .collection(collectionName)
          .where('counter', isEqualTo: counter)
          .where('status', isEqualTo: 'pending')
          .get();

      return snapshot.docs.map((doc) => Appointment.fromJson(doc.data(), doc.id)).toList();
    } catch (e) { return []; }
  }

  Future<bool> createAppointment(Appointment appt) async {
    try {
      await _detectCollection();
      await _firestore.collection(collectionName).add(appt.toJson());
      return true;
    } catch (e) { return false; }
  }

  Future<bool> updateStatus(String id, String status, {
    String? assignedNurseId, 
    String? assignedNurseName,
    String? approvedById,
    String? approvedByName,
    String reason = ""
  }) async {
    try {
      await _detectCollection();
      Map<String, dynamic> data = {'status': status, 'cancelReason': reason, 'updatedAt': Timestamp.now()};
      if (assignedNurseId != null) data['assignedNurseId'] = assignedNurseId;
      if (assignedNurseName != null) data['assignedNurseName'] = assignedNurseName;
      if (approvedById != null) data['approvedById'] = approvedById;
      if (approvedByName != null) data['approvedByName'] = approvedByName;

      await _firestore.collection(collectionName).doc(id).update(data);
      return true;
    } catch (e) { return false; }
  }

  Future<void> updateVitalSignsInfo(String appointmentId, String nurseId, String nurseName) async {
    try {
      await _detectCollection();
      await _firestore.collection(collectionName).doc(appointmentId).update({
        'vitalSignsRecordedById': nurseId,
        'vitalSignsRecordedByName': nurseName,
      });
    } catch (e) {
      print("Update Vital Signs Error: $e");
    }
  }

  Future<int> countAppointments(String doctorId, String date, String timeSlot) async {
    try {
      await _detectCollection();
      final snapshot = await _firestore
          .collection(collectionName)
          .where('doctorId', isEqualTo: doctorId)
          .where('date', isEqualTo: date)
          .where('timeSlot', isEqualTo: timeSlot)
          .get();
      return snapshot.docs.length;
    } catch (e) { return 0; }
  }

  Future<List<User>> getNursesByDepartment(String department) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'nurse')
          .where('department', isEqualTo: department)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return User.fromJson(data);
      }).toList();
    } catch (e) { return []; }
  }

  Future<List<Appointment>> getAppointmentsByPatientEmail(String email) async {
    try {
      await _detectCollection();
      await cancelExpiredAppointments();
      final snapshot = await _firestore
          .collection(collectionName)
          .where('patientEmail', isEqualTo: email)
          .get();
      return snapshot.docs.map((doc) => Appointment.fromJson(doc.data(), doc.id)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (e) { return []; }
  }
}
