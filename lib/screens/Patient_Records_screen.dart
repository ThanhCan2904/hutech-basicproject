import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/examination.dart';
import '../models/appointment.dart';
import '../models/lab_request.dart';
import '../services/examination_service.dart';
import 'Patient_Records_detailed_screen.dart';

class PatientRecordsScreen extends StatefulWidget {
  final User user;
  const PatientRecordsScreen({super.key, required this.user});

  @override
  State<PatientRecordsScreen> createState() => _PatientRecordsScreenState();
}

class _PatientRecordsScreenState extends State<PatientRecordsScreen> {
  final ExaminationService _examService = ExaminationService();
  
  DateTime? _selectedDate;
  String _searchQuery = "";
  String _filterStatus = "Tất cả"; 

  final TextEditingController _searchController = TextEditingController();

  final Color primaryColor = const Color(0xFF1565C0);
  final Color accentColor = const Color(0xFF00C853);
  final Color bgColor = const Color(0xFFF5F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "Lịch sử khám bệnh",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month_outlined, color: primaryColor),
            onPressed: _selectDate,
            tooltip: "Chọn ngày",
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list, color: primaryColor),
            tooltip: "Bộ lọc",
            onSelected: (value) {
              setState(() {
                _filterStatus = value;
              });
            },
            itemBuilder: (context) => [
              _buildPopupItem("Tất cả", Icons.all_inclusive),
              _buildPopupItem("Đã ghi DHST", Icons.monitor_heart),
              _buildPopupItem("Chưa ghi DHST", Icons.pending_actions),
              _buildPopupItem("Đã khám bệnh", Icons.check_circle_outline),
              _buildPopupItem("Khám bệnh lần 2", Icons.repeat),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchHeader(),
          if (_selectedDate != null) _buildDateFilterChip(),
          Expanded(
            child: StreamBuilder<List<Examination>>(
              stream: _examService.getByPatient(widget.user.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }
                Map<String, List<Examination>> groupedExams = {};
                for (var exam in snapshot.data!) {
                  groupedExams.putIfAbsent(exam.appointmentId, () => []).add(exam);
                }
                return FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchAllRelatedData(groupedExams.keys.toList(), groupedExams),
                  builder: (context, relSnapshot) {
                    if (!relSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    var filteredList = relSnapshot.data!.where((item) {
                      final exams = item['exams'] as List<Examination>;
                      final vitalSigns = item['vitalSigns'] as Map<String, dynamic>?;
                      DateTime visitDate = exams.first.createdAt;
                      if (_selectedDate != null) {
                        if (visitDate.year != _selectedDate!.year ||
                            visitDate.month != _selectedDate!.month ||
                            visitDate.day != _selectedDate!.day) {
                          return false;
                        }
                      }
                      bool matchesStatus = true;
                      if (_filterStatus == "Đã ghi DHST") {
                        matchesStatus = vitalSigns != null;
                      } else if (_filterStatus == "Chưa ghi DHST") {
                        matchesStatus = vitalSigns == null;
                      } else if (_filterStatus == "Đã khám bệnh") {
                        matchesStatus = exams.isNotEmpty;
                      } else if (_filterStatus == "Khám bệnh lần 2") {
                        matchesStatus = exams.length > 1;
                      }
                      if (!matchesStatus) return false;

                      if (_searchQuery.isNotEmpty) {
                        bool foundDoctor = exams.any((e) => e.doctorName.toLowerCase().contains(_searchQuery));
                        bool foundNurse = (vitalSigns?['nurseName'] as String?)?.toLowerCase().contains(_searchQuery) ?? false;
                        if (!foundDoctor && !foundNurse) return false;
                      }

                      return true;
                    }).toList();

                    if (filteredList.isEmpty) return _buildEmptyState("Không tìm thấy kết quả phù hợp");

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final data = filteredList[index];
                        return _buildRecordCard(data);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: "Tìm theo tên bác sĩ, y tá...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: primaryColor),
          suffixIcon: _searchQuery.isNotEmpty 
            ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                _searchController.clear();
                setState(() => _searchQuery = "");
              }) 
            : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
      ),
    );
  }

  Widget _buildDateFilterChip() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Chip(
        backgroundColor: primaryColor.withOpacity(0.1),
        label: Text(
          "Ngày: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
        ),
        deleteIcon: Icon(Icons.cancel, size: 18, color: primaryColor),
        onDeleted: () => setState(() => _selectedDate = null),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> data) {
    final exams = data['exams'] as List<Examination>;
    final appointment = data['appointment'] as Appointment?;
    final vitalSigns = data['vitalSigns'] as Map<String, dynamic>?;
    final labRequest = data['labRequest'] as LabRequest?;
    final appId = data['appointmentId'] as String;

    Examination firstExam = exams.first;
    
    String formattedDate = DateFormat('dd/MM/yyyy').format(firstExam.createdAt);
    String formattedTime = DateFormat('HH:mm').format(firstExam.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                color: exams.length > 1 ? Colors.orange : primaryColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              formattedDate,
                              style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                          Text(
                            formattedTime,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 18, color: Colors.blueGrey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              firstExam.doctorName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildMiniInfo(Icons.medical_services_outlined, "Chẩn đoán:", firstExam.diagnosis),
                      if (vitalSigns != null)
                        _buildMiniInfo(Icons.badge_outlined, "Y tá:", vitalSigns['nurseName'] ?? "N/A"),
                      if (firstExam.reExaminationDate != null)
                        _buildMiniInfo(Icons.event_repeat, "Tái khám:", DateFormat('dd/MM/yyyy').format(firstExam.reExaminationDate!), color: Colors.red),
                      
                      const Divider(height: 24),
                      Row(
                        children: [
                          if (exams.length > 1)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text("Tái khám", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PatientRecordsDetailedScreen(
                                    user: widget.user,
                                    appointmentId: appId,
                                    exams: exams,
                                    appointment: appointment,
                                    labRequest: labRequest,
                                  ),
                                ),
                              );
                            },
                            icon: const Text("Chi tiết hồ sơ"),
                            label: const Icon(Icons.arrow_forward, size: 16),
                            style: TextButton.styleFrom(
                              foregroundColor: primaryColor,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniInfo(IconData icon, String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey),
          const SizedBox(width: 6),
          Text("$label ", style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color ?? Colors.black87),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState([String? message]) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            message ?? "Chưa có hồ sơ bệnh án nào.",
            style: TextStyle(color: Colors.grey.shade50, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<List<Map<String, dynamic>>> _fetchAllRelatedData(List<String> appointmentIds, Map<String, List<Examination>> groupedExams) async {
    List<Map<String, dynamic>> results = [];
    
    for (var appId in appointmentIds) {
      final appointmentDoc = await FirebaseFirestore.instance.collection('Schedule').doc(appId).get();
      Appointment? appointment;
      if (appointmentDoc.exists && appointmentDoc.data() != null) {
        appointment = Appointment.fromJson(appointmentDoc.data()!, appointmentDoc.id);
      }

      final vitalSnap = await FirebaseFirestore.instance
          .collection('vital_signs')
          .where('appointmentId', isEqualTo: appId)
          .limit(1)
          .get();
      
      Map<String, dynamic>? vitalSigns;
      if (vitalSnap.docs.isNotEmpty) {
        vitalSigns = vitalSnap.docs.first.data();
      }

      final labSnap = await FirebaseFirestore.instance
          .collection('lab_requests')
          .where('appointmentId', isEqualTo: appId)
          .limit(1)
          .get();
      
      LabRequest? labRequest;
      if (labSnap.docs.isNotEmpty) {
        labRequest = LabRequest.fromJson(labSnap.docs.first.data(), labSnap.docs.first.id);
      }

      var exams = groupedExams[appId]!;
      exams.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      results.add({
        'appointmentId': appId,
        'exams': exams,
        'appointment': appointment,
        'vitalSigns': vitalSigns,
        'labRequest': labRequest,
      });
    }
    
    results.sort((a, b) {
      var dateA = (a['exams'] as List<Examination>).first.createdAt;
      var dateB = (b['exams'] as List<Examination>).first.createdAt;
      return dateB.compareTo(dateA);
    });

    return results;
  }
}
