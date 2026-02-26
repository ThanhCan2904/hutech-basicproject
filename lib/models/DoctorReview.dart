import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorReview {
  final String id;
  final String doctorName;
  final String patientName;
  final int rating;
  final String comment;
  final String department;
  final DateTime? createdAt;
  final int likes;

  DoctorReview({
    required this.id,
    required this.doctorName,
    required this.patientName,
    required this.rating,
    required this.comment,
    required this.department,
    this.createdAt,
    this.likes = 0,
  });

  factory DoctorReview.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DoctorReview(
      id: doc.id,
      doctorName: data['bac_si'] ?? '',
      patientName: data['benh_nhan'] ?? 'Bệnh nhân ẩn danh',
      rating: data['sao'] ?? 0,
      comment: data['binh_luan'] ?? '',
      department: data['nhom'] ?? '',
      createdAt: (data['importedAt'] as Timestamp?)?.toDate(),
      likes: data['likes'] ?? 0,
    );
  }
}
