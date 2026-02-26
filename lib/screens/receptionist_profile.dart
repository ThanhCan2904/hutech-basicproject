import 'package:flutter/material.dart';
import '../models/user.dart';

class ReceptionistProfile extends StatelessWidget {
  final User user;
  const ReceptionistProfile({super.key, required this.user});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fa),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xff1a73e8),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xff1a73e8), Color(0xff0d47a1)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue.shade50,
                        child: const Icon(Icons.person, size: 60, color: Color(0xff1a73e8)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Nhân viên Lễ tân • Quầy ${user.counter}",
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              title: const Text("Hồ sơ nhân viên", style: TextStyle(fontWeight: FontWeight.bold)),
              centerTitle: true,
            ),
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("THÔNG TIN CÁ NHÂN"),
                    _buildInfoCard([
                      _buildInfoRow(Icons.badge_outlined, "Mã nhân viên", user.user),
                      _buildInfoRow(Icons.cake_outlined, "Ngày sinh", user.dob),
                      _buildInfoRow(Icons.wc_outlined, "Giới tính", user.gender),
                      _buildInfoRow(Icons.calendar_month_outlined, "Tuổi", "${user.age} tuổi"),
                    ]),

                    const SizedBox(height: 25),
                    _buildSectionTitle("CÔNG TÁC & CHUYÊN MÔN"),
                    _buildInfoCard([
                      _buildInfoRow(Icons.apartment_outlined, "Bộ phận", user.department),
                      _buildInfoRow(Icons.desk_outlined, "Vị trí trực", "Quầy ${user.counter}"),
                      _buildInfoRow(Icons.description_outlined, "Mô tả công việc", user.jobDescription, isLongText: true),
                    ]),

                    const SizedBox(height: 25),
                    _buildSectionTitle("LIÊN HỆ & ĐỊNH DANH"),
                    _buildInfoCard([
                      _buildInfoRow(Icons.email_outlined, "Email", user.email),
                      _buildInfoRow(Icons.credit_card_outlined, "Số CCCD", user.cccd),
                      _buildInfoRow(Icons.location_on_outlined, "Địa chỉ", user.address, isLongText: true),
                    ]),
                    const SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.blue.withOpacity(0.1)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_user_outlined, color: Colors.blue),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Hồ sơ này đã được xác thực bởi Hệ thống Quản lý Nhân sự Bệnh viện.",
                              style: TextStyle(color: Colors.blueGrey, fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.blueGrey.shade400,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool isLongText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: isLongText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: const Color(0xff1a73e8).withOpacity(0.7)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(color: Color(0xff202124), fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
