import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';
import '../services/vital_signs_service.dart';

import 'AddVitalSignsScreen.dart';
import 'patient_vital_history_screen.dart';
import 'login_screen.dart';
import 'nurse_setting.dart';

class NurseDashboard extends StatefulWidget {
  final User currentUser;

  const NurseDashboard({super.key, required this.currentUser});

  @override
  State<NurseDashboard> createState() => _NurseDashboardState();
}

class _NurseDashboardState extends State<NurseDashboard> {
  final AppointmentService _appointmentService = AppointmentService();
  final VitalSignsService _vitalService = VitalSignsService();

  List<Appointment> _allAppointmentsForNurse = []; 
  List<Appointment> _filtered = [];
  final Map<String, bool> _vitalRecordedMap = {};

  bool _loading = true;
  final TextEditingController _searchCtrl = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final all = await _appointmentService.getAppointments();
      print("--- DEBUG NURSE DASHBOARD ---");
      print("Email Y tá hiện tại: ${widget.currentUser.email}");
      print("ID Y tá hiện tại: ${widget.currentUser.id}");
      print("Tổng số cuộc hẹn lấy từ DB: ${all.length}");
      
      for (var appt in all) {
        print("Bệnh nhân: ${appt.patientName} | Status: ${appt.status} | NurseID gán trong DB: ${appt.assignedNurseId}");
      }
      print("-----------------------------");
      setState(() {
        _allAppointmentsForNurse = all.where((a) {
          final isSameDepartment = a.department == widget.currentUser.department;
          final isAssigned = (a.assignedNurseId == widget.currentUser.id) ||
                             (a.assignedNurseId == widget.currentUser.email);
          final isVisible = a.status != 'cancelled';
          return isSameDepartment && isAssigned && isVisible;
        }).toList();
      });
      for (final a in _allAppointmentsForNurse) {
        _vitalRecordedMap[a.id] = await _vitalService.hasVitalSigns(a.id);
      }
      _applyFilters();
    } catch (e) {
      debugPrint("Lỗi tải dữ liệu NurseDashboard: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  void _applyFilters() {
    final keyword = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _allAppointmentsForNurse.where((a) {
        return a.patientName.toLowerCase().contains(keyword);
      }).toList();
      _filtered.sort((a, b) {
        bool aRecorded = _vitalRecordedMap[a.id] ?? false;
        bool bRecorded = _vitalRecordedMap[b.id] ?? false;
        if (aRecorded != bRecorded) return aRecorded ? 1 : -1;
        return b.date.compareTo(a.date);
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        title: const Text("Bệnh nhân được phân công"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NurseSettingScreen(nurse: widget.currentUser),
                ),
              );
            },
            tooltip: "Cài đặt",
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: Column(
                children: [
                  _buildHeaderInfo(),
                  Expanded(child: _buildList()),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Y tá: ${widget.currentUser.name}",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          Text("Khoa: ${widget.currentUser.department}",
              style: const TextStyle(color: Colors.white, fontSize: 14)),
          const SizedBox(height: 5),
          const Text("Dữ liệu được cập nhật trực tiếp từ hệ thống lễ tân",
              style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_ind, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            const Text(
              "Chưa có bệnh nhân nào được phân công.\nNhấn nút tải lại (Refresh) để kiểm tra.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            ElevatedButton(onPressed: _loadData, child: const Text("Tải lại dữ liệu"))
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _filtered.length,
      itemBuilder: (context, i) {
        final a = _filtered[i];
        final recorded = _vitalRecordedMap[a.id] ?? false;
        
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            title: Text(a.patientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text("📅 Ngày: ${a.date} | ⏰ Giờ: ${a.timeSlot}"),
                Text("👨‍⚕️ Bác sĩ: ${a.doctorName}"),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: recorded ? Colors.green.shade50 : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    recorded ? "✅ Đã ghi dấu hiệu sinh tồn" : "⏳ Chờ y tá ghi dấu hiệu sinh tồn",
                    style: TextStyle(
                      color: recorded ? Colors.green.shade700 : Colors.orange.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ],
            ),
            trailing: recorded
                ? const Icon(Icons.check_circle, color: Colors.green, size: 32)
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700, 
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                    ),
                    onPressed: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => AddVitalSignsScreen(appointment: a, nurse: widget.currentUser)));
                      _loadData();
                    },
                    child: const Text("Ghi DHST"),
                  ),
          ),
        );
      },
    );
  }
}
