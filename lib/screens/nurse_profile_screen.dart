import 'package:flutter/material.dart';
import '../models/user.dart';

class NurseProfileScreen extends StatefulWidget {
  final User nurse;

  const NurseProfileScreen({
    super.key,
    required this.nurse,
  });

  @override
  State<NurseProfileScreen> createState() => _NurseProfileScreenState();
}

class _NurseProfileScreenState extends State<NurseProfileScreen> {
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
    _nameController = TextEditingController(text: widget.nurse.name);
    _dobController = TextEditingController(text: widget.nurse.dob);
    _genderController = TextEditingController(text: widget.nurse.gender);
    _departmentController = TextEditingController(text: widget.nurse.department);
    _positionController = TextEditingController(text: widget.nurse.position);
    _experienceController = TextEditingController(text: widget.nurse.experience);
    _jobDescriptionController = TextEditingController(text: widget.nurse.jobDescription);
  }
  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("✅ Đã cập nhật hồ sơ y tá thành công"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fa),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xff1a73e8),
            actions: [
              IconButton(
                icon: Icon(_isEditing ? Icons.check_circle : Icons.edit_note, size: 30),
                onPressed: () {
                  if (_isEditing) {
                    _saveProfile();
                  } else {
                    setState(() => _isEditing = true);
                  }
                },
                tooltip: _isEditing ? "Lưu thay đổi" : "Chỉnh sửa hồ sơ",
              ),
            ],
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
                        child: const Icon(Icons.medical_services, size: 60, color: Color(0xff1a73e8)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.nurse.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${widget.nurse.position} • Khoa ${widget.nurse.department}",
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              title: Text(_isEditing ? "Chỉnh sửa hồ sơ" : "Hồ sơ chuyên môn", 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              centerTitle: true,
            ),
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isEditing)
                        _buildEditingAlert(),

                      _buildSectionHeader("THÔNG TIN ĐỊNH DANH"),
                      _buildInfoCard([
                        _buildProfileField(Icons.badge_outlined, "Mã nhân viên", widget.nurse.user, enabled: false),
                        _buildProfileField(Icons.person_outline, "Họ và tên", _nameController),
                        _buildProfileField(Icons.cake_outlined, "Ngày sinh", _dobController),
                        _buildProfileField(Icons.wc_outlined, "Giới tính", _genderController),
                      ]),

                      const SizedBox(height: 25),
                      _buildSectionHeader("THÔNG TIN CÔNG TÁC"),
                      _buildInfoCard([
                        _buildProfileField(Icons.apartment_outlined, "Khoa chuyên môn", _departmentController),
                        _buildProfileField(Icons.work_outline, "Chức vụ hiện tại", _positionController),
                        _buildProfileField(Icons.history_edu_outlined, "Kinh nghiệm làm việc", _experienceController, isLongText: true),
                        _buildProfileField(Icons.description_outlined, "Mô tả công việc", _jobDescriptionController, isLongText: true),
                      ]),

                      const SizedBox(height: 30),
                      _buildFooter(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildEditingAlert() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange.shade800),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Bạn đang ở chế độ chỉnh sửa. Hãy nhấn biểu tượng xác nhận ở góc trên để lưu lại.",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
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

  Widget _buildProfileField(IconData icon, String label, dynamic controllerOrText, {bool isLongText = false, bool enabled = true}) {
    bool isController = controllerOrText is TextEditingController;
    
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
                if (_isEditing && enabled && isController)
                  TextFormField(
                    controller: controllerOrText,
                    maxLines: isLongText ? 3 : 1,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                      border: UnderlineInputBorder(),
                    ),
                  )
                else
                  Text(
                    isController ? controllerOrText.text : controllerOrText.toString(),
                    style: const TextStyle(
                      color: Color(0xff202124),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Icon(Icons.verified_user, color: Colors.blue.withOpacity(0.3), size: 40),
          const SizedBox(height: 8),
          Text(
            "Dữ liệu nhân sự được bảo mật bởi hệ thống bệnh viện",
            style: TextStyle(color: Colors.grey.shade400, fontSize: 11, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
