import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/examination.dart';
import '../models/appointment.dart';
import '../models/lab_request.dart';
import '../models/prescription_medicine.dart';
import '../services/prescription_service.dart';
import '../services/vital_signs_service.dart';

class PatientRecordsDetailedScreen extends StatefulWidget {
  final User user;
  final String appointmentId;
  final List<Examination> exams;
  final Appointment? appointment;
  final LabRequest? labRequest;

  const PatientRecordsDetailedScreen({
    super.key,
    required this.user,
    required this.appointmentId,
    required this.exams,
    this.appointment,
    this.labRequest,
  });

  @override
  State<PatientRecordsDetailedScreen> createState() => _PatientRecordsDetailedScreenState();
}

class _PatientRecordsDetailedScreenState extends State<PatientRecordsDetailedScreen> {
  final VitalSignsService _vitalService = VitalSignsService();
  final PrescriptionService _prescriptionService = PrescriptionService();

  final Color primaryColor = const Color(0xFF1565C0);
  final Color accentColor = const Color(0xFF00C853);
  final Color bgColor = const Color(0xFFF5F7FA);
  final Color errorColor = const Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    Examination mainExam = widget.exams.length > 1 ? widget.exams[1] : widget.exams[0];
    String formattedDate = DateFormat('dd/MM/yyyy').format(mainExam.createdAt);
    String formattedTime = DateFormat('HH:mm').format(mainExam.createdAt);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "Chi tiết bệnh án",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildHeader(mainExam, formattedDate, formattedTime),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle("Chỉ số sinh tồn", Icons.monitor_heart_outlined),
                  _buildVitalSignsSection(),
                  const SizedBox(height: 24),
                  
                  _buildSectionTitle("Thông tin khám bệnh", Icons.medical_information_outlined),
                  _buildClinicalInfo(mainExam),
                  const SizedBox(height: 24),
                  
                  _buildSectionTitle("Đơn thuốc", Icons.medication_outlined),
                  _buildPrescriptionSection(mainExam),
                  
                  if (mainExam.reExaminationDate != null) ...[
                    const SizedBox(height: 24),
                    _buildReExaminationCard(mainExam.reExaminationDate!),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Examination exam, String date, String time) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Icon(Icons.person, size: 40, color: primaryColor),
          ),
          const SizedBox(height: 12),
          Text(
            exam.doctorName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            "Bác sĩ điều trị",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildHeaderInfoItem(Icons.calendar_today, "Ngày khám", date),
              Container(height: 30, width: 1, color: Colors.grey.shade300),
              _buildHeaderInfoItem(Icons.access_time, "Giờ khám", time),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: primaryColor),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 22),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalSignsSection() {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _vitalService.getVitalSignsByAppointment(widget.appointmentId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }
        final vitals = snapshot.data;
        if (vitals == null) {
          return _buildEmptyCard("Không có dữ liệu dấu hiệu sinh tồn");
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildVitalItem("Mạch", "${vitals['pulse']}", "bpm", Icons.favorite, Colors.red),
                  _buildVitalItem("Nhiệt độ", "${vitals['temperature']}", "°C", Icons.thermostat, Colors.orange),
                  _buildVitalItem("Huyết áp", "${vitals['bloodPressure']}", "mmHg", Icons.speed, Colors.blue),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildVitalItem("Nhịp thở", "${vitals['respiratoryRate']}", "l/p", Icons.air, Colors.teal),
                  _buildVitalItem("SpO2", "${vitals['spo2']}", "%", Icons.bloodtype, Colors.indigo),
                  _buildVitalItem("BMI", "---", "", Icons.straighten, Colors.purple),
                ],
              ),
              if (widget.appointment?.vitalSignsRecordedByName != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "Người thực hiện: ${widget.appointment?.vitalSignsRecordedByName}",
                    style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey.shade600),
                  ),
                ),
              ]
            ],
          ),
        );
      },
    );
  }

  Widget _buildVitalItem(String label, String value, String unit, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 2),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                TextSpan(
                  text: " $unit",
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClinicalInfo(Examination exam) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _buildInfoRow("Triệu chứng", exam.symptoms, Icons.sick_outlined, Colors.amber.shade800),
          const Divider(height: 1, indent: 50),
          _buildInfoRow("Chẩn đoán", exam.diagnosis, Icons.assignment_outlined, accentColor),
          if (exam.note.isNotEmpty) ...[
            const Divider(height: 1, indent: 50),
            _buildInfoRow("Lời dặn", exam.note, Icons.note_alt_outlined, Colors.blueGrey),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String content, IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(
                  content.isEmpty ? "Không có dữ liệu" : content,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionSection(Examination exam) {
    return FutureBuilder<List<PrescriptionMedicine>>(
      future: _prescriptionService.getByAppointment(widget.appointmentId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }
        final medicines = snapshot.data ?? [];
        
        if (medicines.isEmpty) {
          return _buildEmptyCard("Không có toa thuốc cho lần khám này");
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: medicines.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final m = medicines[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.medication, color: primaryColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          m.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      Text(
                        "x${m.dosage.split(' ').first}", 
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildDoseTime("Sáng", m.morning),
                      _buildDoseTime("Trưa", m.noon),
                      _buildDoseTime("Chiều", m.afternoon),
                      _buildDoseTime("Tối", m.evening),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${m.days} ngày",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDoseTime(String label, int amount) {
    bool hasDose = amount > 0;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
          const SizedBox(height: 4),
          Text(
            amount.toString(),
            style: TextStyle(
              fontSize: 14, 
              fontWeight: FontWeight.bold,
              color: hasDose ? Colors.black87 : Colors.grey.shade300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReExaminationCard(DateTime date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [errorColor, errorColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: errorColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.event_repeat, color: Colors.white, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Ngày tái khám dự kiến",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, dd/MM/yyyy', 'vi').format(date),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline, color: Colors.grey.shade300, size: 40),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
