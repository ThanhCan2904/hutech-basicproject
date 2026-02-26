import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/lab_request.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/lab_department_config.dart';
import 'department_lab_screen.dart';
import 'lab_doctor_setting_a.dart';
import 'lab_doctor_setting_b.dart';

class LabDoctorDashboard extends StatefulWidget {
  final String doctorEmail;

  const LabDoctorDashboard({
    super.key,
    required this.doctorEmail,
  });

  @override
  State<LabDoctorDashboard> createState() => _LabDoctorDashboardState();
}

class _LabDoctorDashboardState extends State<LabDoctorDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  late List<String> _allowedDepartments;

  @override
  void initState() {
    super.initState();
    _allowedDepartments =
        LabDepartmentConfig.getDepartmentsByEmail(widget.doctorEmail);
  }

  void _goToSettings() async {
    User? user = await _authService.getCurrentUser();
    if (user == null || !mounted) return;

    if (widget.doctorEmail == "doctor_xn_a@gmail.com") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LabDoctorSettingA(doctor: user)),
      );
    } else if (widget.doctorEmail == "doctor_xn_b@gmail.com") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LabDoctorSettingB(doctor: user)),
      );
    }
  }

  Stream<List<LabRequest>> _getLabRequests(String status) {
    if (_allowedDepartments.isEmpty) return Stream.value([]);

    return _firestore
        .collection('lab_requests')
        .where('status', isEqualTo: status)
        .where('department', whereIn: _allowedDepartments)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
            .map((doc) => LabRequest.fromJson(doc.data(), doc.id))
            .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        });
  }

  Future<void> _handleRequest(String id, String newStatus) async {
    try {
      await _firestore.collection('lab_requests').doc(id).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        String msg = newStatus == 'accepted' ? "Đã chấp nhận yêu cầu" : "Đã từ chối yêu cầu";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    }
  }

  void _showRequestDetail(LabRequest req) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Chi tiết yêu cầu", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bệnh nhân: ${req.patientName}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Khoa chỉ định: ${req.department}"),
            Text("Lý do: ${req.reason}"),
            const SizedBox(height: 8),
            const Text("Loại xét nghiệm:", style: TextStyle(fontWeight: FontWeight.bold)),
            ...req.labTypes.map((t) => Text("- $t")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleRequest(req.id, 'accepted');
            },
            child: const Text("Chấp nhận", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xfff5f7fb),
        appBar: AppBar(
          title: const Text("Quản lý Xét nghiệm"),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() {}),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: _goToSettings,
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "YÊU CẦU"),
              Tab(text: "KHOA PHỤ TRÁCH"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildRequestList('pending'),
            _buildDepartmentButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestList(String status) {
    return StreamBuilder<List<LabRequest>>(
      stream: _getLabRequests(status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final requests = snapshot.data ?? [];
        if (requests.isEmpty) {
          return const Center(child: Text("Không có yêu cầu xét nghiệm nào"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(req.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("Khoa: ${req.department}\nLý do: ${req.reason}"),
                onTap: () => _showRequestDetail(req),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      onPressed: () => _handleRequest(req.id, 'accepted'),
                      tooltip: "Chấp nhận",
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.red),
                      onPressed: () => _handleRequest(req.id, 'rejected'),
                      tooltip: "Từ chối",
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDepartmentButtons() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _allowedDepartments.length,
      itemBuilder: (context, index) {
        final dept = _allowedDepartments[index];
        return Card(
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.biotech, color: Colors.white, size: 20)),
            title: Text(dept, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DepartmentLabScreen(department: dept)),
              );
            },
          ),
        );
      },
    );
  }
}
