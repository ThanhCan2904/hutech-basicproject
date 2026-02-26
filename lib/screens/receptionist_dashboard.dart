import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';
import '../services/auth_service.dart';
import 'create_patient_profile_screen.dart';
import 'login_screen.dart';
import 'receptionist_profile.dart';
import 'package:url_launcher/url_launcher.dart';

class ReceptionistDashboard extends StatefulWidget {
  final User currentUser;
  const ReceptionistDashboard({super.key, required this.currentUser});

  @override
  State<ReceptionistDashboard> createState() => _ReceptionistDashboardState();
}

class _ReceptionistDashboardState extends State<ReceptionistDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AppointmentService _service = AppointmentService();
  final AuthService _authService = AuthService();
  String searchKey = "";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }
  Widget _buildHotlineCard() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.orange,
            child: Icon(Icons.phone_in_talk, color: Colors.white),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hotline Lễ Tân",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.orange)),
                Text("Hỗ trợ kỹ thuật: 1900 1234",
                    style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () => _makePhoneCall("19001234"),
            child: const Text("GỌI", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận đăng xuất"),
        content: const Text("Bạn có chắc chắn muốn thoát khỏi hệ thống không?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            },
            child:
            const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  Future<void> _sendEmail(Appointment app, String reason) async {
    final String subject = "Thông báo hủy lịch khám - Bệnh viện";
    final String body =
        "Chào ${app.patientName},\n\nLịch khám vào ngày ${app.date} tại quầy ${app.counter} đã bị HỦY.\nLý do: $reason\n\nVui lòng đặt lại lịch khác hoặc liên hệ hotline để được hỗ trợ.\n\nTrân trọng!";
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: app.patientEmail,
      query:
      'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }
  void _cancelWithReason(Appointment app) {
    String reason = "";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Lý do hủy lịch khám"),
        content: TextField(
          autofocus: true,
          onChanged: (v) => reason = v,
          decoration: const InputDecoration(
            hintText: "Nhập lý do gửi cho bệnh nhân...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đóng")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (reason.trim().isEmpty) return;
              await _service.updateStatus(app.id, 'cancelled', reason: reason);
              await _sendEmail(app, reason);

              if (mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Xác nhận & Gửi Mail",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  void _showAssignNurseDialog(Appointment app) async {
    List<User> nurses = await _service.getNursesByDepartment(app.department);
    
    if (!mounted) return;

    if (nurses.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Thông báo"),
          content: Text("Không có y tá nào thuộc khoa ${app.department} trong hệ thống. Vui lòng kiểm tra lại dữ liệu y tá."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng"))
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("Chọn y tá khoa ${app.department}"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: nurses.length,
            itemBuilder: (context, index) {
              final nurse = nurses[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(nurse.name),
                subtitle: Text("ID: ${nurse.user}"),
                onTap: () async {
                  await _service.updateStatus(
                    app.id,
                    'approved',
                    approvedById: widget.currentUser.id,
                    approvedByName: widget.currentUser.name,
                    assignedNurseId: nurse.id,
                    assignedNurseName: nurse.name,
                  );
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Đã duyệt & phân công cho y tá: ${nurse.name}")),
                    );
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F8),
      appBar: AppBar(
        title: const Text("Hệ thống Lễ Tân",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.blueAccent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReceptionistProfile(user: widget.currentUser),
                ),
              );
            },
            tooltip: "Hồ sơ cá nhân",
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _handleLogout,
            tooltip: "Đăng xuất",
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: "Duyệt lịch", icon: Icon(Icons.fact_check)),
            Tab(text: "Bệnh nhân", icon: Icon(Icons.people_alt)),
            Tab(text: "Lịch trực", icon: Icon(Icons.calendar_month)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAppointmentTab(),
          _buildPatientTab(),
          _buildScheduleTab(),
        ],
      ),
    );
  }

  Widget _buildAppointmentTab() {
    return Column(
      children: [
        _buildHotlineCard(),
        Expanded(
          child: FutureBuilder<List<Appointment>>(
            future: _service.getAppointmentsByCounter(widget.currentUser.counter),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snapshot.data ?? [];
              if (list.isEmpty) {
                return const Center(child: Text("Không có lịch hẹn chờ duyệt tại quầy này"));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (context, i) => Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    title: Text(list[i].patientName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("📅 ${list[i].date} | ⏰ ${list[i].timeSlot}"),
                        Text("🏥 Khoa: ${list[i].department}", style: const TextStyle(fontSize: 12)),
                        Text("👨‍⚕️ Bác sĩ: ${list[i].doctorName}", style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check_circle, color: Colors.green),
                          onPressed: () => _showAssignNurseDialog(list[i]),
                        ),
                        IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () => _cancelWithReason(list[i]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPatientTab() {
    return Column(
      children: [
        _buildHotlineCard(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => searchKey = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: "Tìm tên hoặc CCCD...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<User>>(
            future: _authService.getPatients(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());
              final patients = snapshot.data
                  ?.where((p) => p.name.toLowerCase().contains(searchKey))
                  .toList() ??
                  [];
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: patients.length,
                itemBuilder: (context, i) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(patients[i].name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("CCCD: ${patients[i].cccd}"),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildHotlineCard(),
          Card(
            color: Colors.blueAccent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              leading: const Icon(Icons.desk, color: Colors.white, size: 30),
              title: const Text("Vị trí làm việc",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text("Quầy trực: ${widget.currentUser.counter}",
                  style: const TextStyle(color: Colors.white70)),
            ),
          ),
        ],
      ),
    );
  }
}
