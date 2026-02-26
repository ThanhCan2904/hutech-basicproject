import 'package:flutter/material.dart';

class DoctorProfileB extends StatelessWidget {
  const DoctorProfileB({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 24),
            _buildActionButtons(),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  _buildSectionTitle("Thông tin chi tiết"),
                  const SizedBox(height: 16),
                  _buildInfoList(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("Kinh nghiệm chuyên môn"),
                  const SizedBox(height: 16),
                  _buildExpertiseCard(),
                  const SizedBox(height: 32),
                  _buildAboutSection(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomAction(context),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 40),
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade800],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: const CircleAvatar(
                radius: 55,
                backgroundImage: NetworkImage('https://cdn-icons-png.flaticon.com/512/3774/3774299.png'),
                backgroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          "BS. Trần Minh Đức",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E)),
        ),
        const SizedBox(height: 4),
        Text(
          "Khoa Xét nghiệm • Bệnh viện Đa khoa",
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCircleAction(Icons.phone_outlined, "Gọi"),
        const SizedBox(width: 24),
        _buildCircleAction(Icons.chat_bubble_outline, "Nhắn tin"),
        const SizedBox(width: 24),
        _buildCircleAction(Icons.videocam_outlined, "Video"),
      ],
    );
  }

  Widget _buildCircleAction(IconData icon, String label) {
    return Column(
      children: [
        Container(
          height: 50,
          width: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Icon(icon, color: Colors.blue.shade700, size: 22),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: Colors.blue.shade700, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E)),
        ),
      ],
    );
  }

  Widget _buildInfoList() {
    return Column(
      children: [
        _buildInfoRow(Icons.email_outlined, "Email", "doctor_xn_b@gmail.com"),
        _buildInfoRow(Icons.badge_outlined, "Số CCCD", "111111131"),
        _buildInfoRow(Icons.cake_outlined, "Ngày sinh", "25/09/1981 (43 tuổi)"),
        _buildInfoRow(Icons.person_outline, "Giới tính", "Nam"),
        _buildInfoRow(Icons.location_on_outlined, "Địa chỉ", "Hà Nội, Việt Nam"),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade400),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpertiseCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade50),
      ),
      child: const Row(
        children: [
          Icon(Icons.history_edu, color: Colors.blue, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              "12 năm kinh nghiệm thực tiễn trong lĩnh vực xét nghiệm huyết học.",
              style: TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF2D3142)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Về Bác sĩ",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          "BS. Trần Minh Đức chuyên trách các ca xét nghiệm phức tạp. Ông nổi tiếng với khả năng đọc chỉ số nhạy bén và hỗ trợ đắc lực cho các khoa lâm sàng đưa ra phác đồ điều trị chính xác.",
          style: TextStyle(fontSize: 14, color: Color(0xFF4F5E7B), height: 1.6),
        ),
      ],
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade800,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: const Text("Đặt lịch hẹn ngay", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
