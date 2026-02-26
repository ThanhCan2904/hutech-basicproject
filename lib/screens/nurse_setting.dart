import 'package:flutter/material.dart';
import '../models/user.dart';
import 'nurse_profile_screen.dart';
import 'nurse_schedule_screen.dart';
import 'patient_profile_screen.dart';
import 'login_screen.dart';

class NurseSettingScreen extends StatelessWidget {
  final User nurse;

  const NurseSettingScreen({super.key, required this.nurse});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8faff),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            elevation: 0,
            centerTitle: true,
            title: const Text(
              "Cài đặt",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
            backgroundColor: const Color(0xff1a73e8),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xff1a73e8), Color(0xff0d47a1)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      top: -20,
                      child: Icon(Icons.local_hospital, size: 150, color: Colors.white.withOpacity(0.05)),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 60),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 42,
                            backgroundColor: Colors.blue.shade100,
                            child: const Icon(Icons.person, size: 55, color: Color(0xff1a73e8)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          nurse.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "ID: ${nurse.user} • Khoa ${nurse.department}",
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel("THÔNG TIN CÁ NHÂN"),
                    _buildModernItem(
                      icon: Icons.badge_outlined,
                      color: Colors.blue,
                      title: "Hồ sơ chuyên môn",
                      subtitle: "Bằng cấp, kinh nghiệm và chức vụ",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NurseProfileScreen(nurse: nurse))),
                    ),
                    
                    const SizedBox(height: 28),
                    _buildSectionLabel("QUẢN LÝ CÔNG VIỆC"),
                    _buildModernItem(
                      icon: Icons.event_note_outlined,
                      color: Colors.teal,
                      title: "Lịch trực & Phân ca",
                      subtitle: "Theo dõi thời gian biểu trong tuần",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NurseScheduleScreen(nurse: nurse))),
                    ),
                    _buildModernItem(
                      icon: Icons.history_edu_outlined,
                      color: Colors.indigo,
                      title: "Nhật ký bệnh nhân",
                      subtitle: "Xem lại dữ liệu sinh tồn đã ghi",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PatientProfileScreen(patientId: nurse.id, patientName: nurse.name))),
                    ),

                    const SizedBox(height: 28),
                    _buildSectionLabel("HỆ THỐNG"),
                    _buildModernItem(
                      icon: Icons.notifications_active_outlined,
                      color: Colors.orange,
                      title: "Thông báo & Cảnh báo",
                      subtitle: "Quản lý âm thanh và tin nhắn",
                      onTap: () {},
                    ),
                    const SizedBox(height: 40),
                    InkWell(
                      onTap: () => _showLogoutDialog(context),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.red.shade100),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout_rounded, color: Colors.red.shade700),
                            const SizedBox(width: 10),
                            Text(
                              "ĐĂNG XUẤT TÀI KHOẢN",
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.blueGrey.shade400,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildModernItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff1a73e8).withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff202124),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Xác nhận đăng xuất"),
        content: const Text("Bạn có chắc chắn muốn thoát khỏi phiên làm việc này không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
