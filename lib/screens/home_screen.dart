import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/user.dart';
import '../models/appointment.dart';

import 'book_appointment_screen.dart';
import 'receptionist_appointments_screen.dart';
import 'doctor_appointments_screen.dart';
import 'doctor_schedule_screen.dart';
import 'settings_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import 'patient_chatbot_screen.dart';


class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late AnimationController _robotController;
  late Animation<double> _robotJumpAnim;
  final PageController _bannerController = PageController();
  int _bannerIndex = 0;
  int notificationCount = 0;
  bool _isHoveringChatbot = false;
  List<Appointment> myNotifications = [];

  @override
  void initState() {
    super.initState();
    _loadInitialNotifications();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnim = Tween(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    _robotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _robotJumpAnim = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _robotController, curve: Curves.easeInOut),
    );

    Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_bannerController.hasClients) {
        _bannerIndex = (_bannerIndex + 1) % 3;
        _bannerController.animateToPage(
          _bannerIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _loadInitialNotifications() {
    myNotifications = [
      Appointment(
        id: "1", patientId: widget.user.id, patientName: widget.user.name, patientEmail: "",
        doctorId: "101", doctorName: "Nguyễn Văn A", department: "Nội khoa",
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        session: "Sáng", timeSlot: "09:30 - 10:00", shift: "Sáng", counter: "B",
        status: "confirmed",
      ),
      Appointment(
        id: "2", patientId: widget.user.id, patientName: widget.user.name, patientEmail: "",
        doctorId: "102", doctorName: "Trần Thị B", department: "Nhi khoa",
        date: "2024-05-20", session: "Chiều", timeSlot: "14:00 - 15:00", shift: "Chiều", counter: "A",
        status: "cancelled",
      ),
    ];
    notificationCount = myNotifications.length;
  }

  @override
  void dispose() {
    _controller.dispose();
    _robotController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Widget _buildHotlineSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade400, Colors.orange.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.white,
            radius: 25,
            child: Icon(Icons.phone_in_talk, color: Colors.orange, size: 28),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("HOTLINE: 09010203434", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text("Hỗ trợ khẩn cấp 24/7", style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.orange.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _makePhoneCall("09010203434"),
            child: const Text("GỌI", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showAppointmentPopup() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.notifications_active, color: Colors.blue),
              SizedBox(width: 10),
              Text("Thông báo mới"),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: myNotifications.isEmpty
                ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text("Bạn không có thông báo nào.", textAlign: TextAlign.center),
            )
                : ListView.builder(
              shrinkWrap: true,
              itemCount: myNotifications.length,
              itemBuilder: (context, index) {
                final ap = myNotifications[index];
                bool isCancelled = ap.status == "cancelled";

                return Dismissible(
                  key: Key(ap.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(15)),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    setState(() {
                      myNotifications.removeAt(index);
                      if (notificationCount > 0) notificationCount--;
                    });
                    setDialogState(() {});
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCancelled ? Colors.red.shade50 : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: isCancelled ? Colors.red.shade200 : Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(isCancelled ? Icons.cancel : Icons.check_circle,
                                color: isCancelled ? Colors.red : Colors.blue, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              isCancelled ? "ĐẶT LỊCH KHÔNG THÀNH CÔNG" : "LỊCH HẸN SẮP ĐẾN",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13,
                                  color: isCancelled ? Colors.red : Colors.blue.shade900),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isCancelled
                              ? "Rất tiếc, lịch khám ngày ${ap.date} với bác sĩ ${ap.doctorName} đã bị từ chối."
                              : "Lịch khám với bác sĩ ${ap.doctorName} lúc ${ap.timeSlot.split('-')[0]} ngày ${ap.date}. Đến quầy ${ap.counter}.",
                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => notificationCount = 0);
                Navigator.pop(context);
              },
              child: const Text("Đã hiểu"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Trang chủ"),
        actions: [
          if (widget.user.role == 'patient')
            IconButton(
              icon: const Icon(Icons.calendar_month),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => BookAppointmentScreen(patient: widget.user)));
              },
            ),
          if (widget.user.role == 'patient')
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: _showAppointmentPopup,
                ),
                if (notificationCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.red,
                      child: Text(notificationCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(user: widget.user)));
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _welcomeCard(),
                const SizedBox(height: 20),
                if (widget.user.role == 'patient') _buildHotlineSection(),
                _bannerSection(),
                const SizedBox(height: 24),
                _buildByRole(),
                const SizedBox(height: 24),
                _newsSection(),
                const SizedBox(height: 24),
                _noticeSection(),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: widget.user.role == 'patient'
          ? MouseRegion(
              onEnter: (_) => setState(() => _isHoveringChatbot = true),
              onExit: (_) => setState(() => _isHoveringChatbot = false),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _isHoveringChatbot ? 1.0 : 0.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.pinkAccent.shade100, Colors.deepPurpleAccent.shade100],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purple.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Text(
                        "Bạn có cần mình giúp gì không? 🐒💊",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PatientChatbotScreen(patientId: widget.user.id)),
                      );
                    },
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.orangeAccent, Colors.pinkAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pinkAccent.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("🐒", style: TextStyle(fontSize: 32)),
                              Transform.translate(
                                offset: const Offset(0, -5),
                                child: const Icon(Icons.medical_services, size: 16, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ).animate(onPlay: (controller) => controller.repeat())
                       .shimmer(duration: 2.seconds, color: Colors.white30)
                       .shake(hz: 2, curve: Curves.easeInOut)
                       .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 600.ms, curve: Curves.easeInOut),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _welcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(colors: [Colors.blue.shade600, Colors.blue.shade800]),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 30, backgroundColor: Colors.white, child: Icon(Icons.local_hospital, color: Colors.blue)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Xin chào, ${widget.user.name}", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text("Chăm sóc sức khỏe toàn diện mỗi ngày", style: TextStyle(color: Colors.white70)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _bannerSection() {
    return SizedBox(
      height: 160,
      child: PageView(
        controller: _bannerController,
        children: [
          _bannerCard("Khám tổng quát định kỳ", "Phát hiện sớm – điều trị kịp thời", Colors.green),
          _bannerCard("Đặt lịch online", "Nhanh chóng – không chờ đợi", Colors.blue),
          _bannerCard("Đội ngũ bác sĩ giỏi", "Tận tâm – chuyên nghiệp", Colors.purple),
        ],
      ),
    );
  }

  Widget _bannerCard(String title, String subtitle, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildByRole() {
    if (widget.user.role == 'doctor') {
      return Column(
        children: [
          _actionTile(Icons.assignment, "Lịch khám cần duyệt", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorAppointmentsScreen(doctor: widget.user)));
          }),
          _actionTile(Icons.calendar_today, "Lịch làm việc của tôi", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorScheduleScreen(doctor: widget.user)));
          }),
        ],
      );
    }
    if (widget.user.role == 'receptionist') {
      return _actionTile(Icons.verified, "Duyệt lịch khám", () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ReceptionistAppointmentsScreen(currentUser: widget.user, counter: widget.user.counter)));
      });
    }
    return const SizedBox();
  }

  Widget _newsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Tin tức bệnh viện", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _newsCard(Icons.health_and_safety, Colors.green, "Khuyến cáo phòng chống cúm mùa", "Tiêm phòng – giữ ấm – đeo khẩu trang"),
        _newsCard(Icons.event_available, Colors.blue, "Đặt lịch khám BHYT online", "Áp dụng từ 01/10/2025"),
        _newsCard(Icons.warning, Colors.red, "Cảnh báo sốt xuất huyết", "Gia tăng ca bệnh tại khu vực TP.HCM"),
        _newsCard(Icons.medical_services, Colors.purple, "Khai trương khu khám dịch vụ", "Trang thiết bị hiện đại – giảm thời gian chờ"),
      ],
    );
  }

  Widget _noticeSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(15)),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange),
          SizedBox(width: 12),
          Expanded(child: Text("Quý khách vui lòng mang theo CCCD khi đến khám bệnh.", style: TextStyle(color: Colors.brown))),
        ],
      ),
    );
  }

  Widget _actionTile(IconData icon, String title, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _newsCard(IconData icon, Color color, String title, String sub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }
}
