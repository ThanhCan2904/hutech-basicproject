import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class EditNurseProfileScreen extends StatefulWidget {
  final User nurse;

  const EditNurseProfileScreen({super.key, required this.nurse});

  @override
  State<EditNurseProfileScreen> createState() =>
      _EditNurseProfileScreenState();
}

class _EditNurseProfileScreenState extends State<EditNurseProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _userService = AuthService();

  late TextEditingController nameCtrl;
  late TextEditingController dobCtrl;
  late TextEditingController genderCtrl;
  late TextEditingController departmentCtrl;
  late TextEditingController positionCtrl;
  late TextEditingController experienceCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.nurse.name);
    dobCtrl = TextEditingController(text: widget.nurse.dob);
    genderCtrl = TextEditingController(text: widget.nurse.gender);
    departmentCtrl = TextEditingController(text: widget.nurse.department);
    positionCtrl = TextEditingController(text: widget.nurse.position);
    experienceCtrl = TextEditingController(text: widget.nurse.experience);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Hồ sơ Y tá"),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.blue,
                        child: Icon(
                          Icons.medical_services,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.nurse.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(widget.nurse.position),
                          Text("Khoa: ${widget.nurse.department}"),
                        ],
                      )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _input("Họ và tên", nameCtrl),
              _input("Ngày sinh (yyyy-mm-dd)", dobCtrl),
              _input("Giới tính", genderCtrl),
              _input("Khoa", departmentCtrl),
              _input("Chức vụ", positionCtrl),
              _input("Kinh nghiệm làm việc", experienceCtrl, maxLines: 3),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    "Lưu thay đổi",
                    style: TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(
      String label,
      TextEditingController c, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: c,
            maxLines: maxLines,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (v) =>
            v == null || v.trim().isEmpty ? "Không được để trống" : null,
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedUser = User(
      id: widget.nurse.id,
      user: widget.nurse.user,
      name: nameCtrl.text,
      age: widget.nurse.age,
      gender: genderCtrl.text,
      dob: dobCtrl.text,
      address: widget.nurse.address,
      email: widget.nurse.email,
      role: widget.nurse.role,
      department: departmentCtrl.text,
      height: widget.nurse.height,
      weight: widget.nurse.weight,
      cccd: widget.nurse.cccd,
      experience: experienceCtrl.text,
      position: positionCtrl.text,
      counter: widget.nurse.counter,
    );

    await _userService.updateUser(updatedUser);

    if (!mounted) return;
    Navigator.pop(context, updatedUser);
  }

}