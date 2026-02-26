import 'package:flutter/material.dart';
import '../models/user.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ConsultanProfileScreen extends StatefulWidget {
  final User user;

  const ConsultanProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<ConsultanProfileScreen> createState() => _ConsultanProfileScreenState();
}

class _ConsultanProfileScreenState extends State<ConsultanProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditing = false;

  late TextEditingController _nameController;
  late TextEditingController _dobController;
  late TextEditingController _genderController;
  late TextEditingController _departmentController;
  late TextEditingController _positionController;
  late TextEditingController _experienceController;
  late TextEditingController _jobDescriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _dobController = TextEditingController(text: widget.user.dob);
    _genderController = TextEditingController(text: widget.user.gender);
    _departmentController = TextEditingController(text: widget.user.department);
    _positionController = TextEditingController(text: widget.user.position);
    _experienceController = TextEditingController(text: widget.user.experience);
    _jobDescriptionController = TextEditingController(text: widget.user.jobDescription);
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("✅ Đã cập nhật hồ sơ tư vấn viên thành công"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            stretch: true,
            backgroundColor: const Color(0xFF0F172A),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      ),
                    ),
                  ),
                  _buildHeaderContent(),
                ],
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton(
                  icon: Icon(_isEditing ? Icons.save_rounded : Icons.edit_rounded, color: Colors.white),
                  onPressed: () {
                    if (_isEditing) {
                      _saveProfile();
                    } else {
                      setState(() => _isEditing = true);
                    }
                  },
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Container(
              transform: Matrix4.translationValues(0, -30, 0),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isEditing) _buildEditingBadge(),
                      const SizedBox(height: 20),
                      
                      _buildInfoSection(
                        title: "Thông tin cá nhân",
                        icon: Icons.person_rounded,
                        children: [
                          _buildDetailTile(Icons.badge_outlined, "Mã nhân viên", widget.user.user, enabled: false),
                          _buildDetailTile(Icons.face_rounded, "Họ và tên", _nameController),
                          _buildDetailTile(Icons.calendar_today_rounded, "Ngày sinh", _dobController),
                          _buildDetailTile(Icons.transgender_rounded, "Giới tính", _genderController),
                        ],
                      ),
                      
                      const SizedBox(height: 25),
                      
                      _buildInfoSection(
                        title: "Công việc & Kinh nghiệm",
                        icon: Icons.work_rounded,
                        children: [
                          _buildDetailTile(Icons.account_tree_rounded, "Khoa/Phòng", _departmentController),
                          _buildDetailTile(Icons.workspace_premium_rounded, "Chức vụ", _positionController),
                          _buildDetailTile(Icons.history_edu_rounded, "Kinh nghiệm", _experienceController, isLongText: true),
                          _buildDetailTile(Icons.description_rounded, "Mô tả", _jobDescriptionController, isLongText: true),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      _buildVerifyFooter(),
                      const SizedBox(height: 50),
                    ],
                  ).animate().fadeIn(duration: 600.ms, delay: 200.ms).slideY(begin: 0.1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        Hero(
          tag: 'profile_avatar',
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 55,
              backgroundColor: Colors.white,
              child: Icon(Icons.support_agent_rounded, size: 60, color: Color(0xFF0F172A)),
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          widget.user.name,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
          ),
          child: Text(
            widget.user.position.toUpperCase(),
            style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
        ),
      ],
    );
  }

  Widget _buildEditingBadge() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.edit_note_rounded, color: Colors.amber.shade800),
          const SizedBox(width: 10),
          const Text(
            "Chế độ chỉnh sửa đang bật",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
          ),
        ],
      ),
    ).animate().shake();
  }

  Widget _buildInfoSection({required String title, required IconData icon, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF64748B)),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 1.2),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5)),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDetailTile(IconData icon, String label, dynamic controllerOrText, {bool isLongText = false, bool enabled = true}) {
    bool isController = controllerOrText is TextEditingController;
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: isLongText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF475569)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                if (_isEditing && enabled && isController)
                  TextFormField(
                    controller: controllerOrText,
                    maxLines: isLongText ? 4 : 1,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                      border: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                  )
                else
                  Text(
                    isController ? controllerOrText.text : controllerOrText.toString(),
                    style: const TextStyle(color: Color(0xFF1E293B), fontSize: 15, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyFooter() {
    return Column(
      children: [
        const Divider(height: 1),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user_rounded, color: Colors.green, size: 18),
            const SizedBox(width: 8),
            Text(
              "Thông tin đã được xác thực bởi Hệ thống",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ],
    );
  }
}
