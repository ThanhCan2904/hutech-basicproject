import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import 'payment_qr_screen.dart';

class CreatePatientProfileScreen extends StatefulWidget {
  const CreatePatientProfileScreen({super.key});

  @override
  State<CreatePatientProfileScreen> createState() => _CreatePatientProfileScreenState();
}

class _CreatePatientProfileScreenState extends State<CreatePatientProfileScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final genderController = TextEditingController();
  final ageController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();
  final cccdController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final dobController = TextEditingController();
  void _submitData() async {
    if (!_formKey.currentState!.validate()) return;
    final int ageValue = int.tryParse(ageController.text) ?? 0;
    final int heightValue = int.tryParse(heightController.text) ?? 0;
    final int weightValue = int.tryParse(weightController.text) ?? 0;
    final newUser = User(
      id: '',
      user: emailController.text.split('@')[0],
      name: nameController.text,
      gender: genderController.text,
      age: ageValue,
      address: addressController.text,
      email: emailController.text,
      cccd: cccdController.text,
      height: heightValue,
      weight: weightValue,
      dob: dobController.text.isEmpty ? "2000-01-01" : dobController.text,
      role: 'patient',
      department: '',
      experience: '0',
      position: 'Bệnh nhân',
      counter: '0',
    );
    final result = await _authService.register(newUser);
    if (result == "SUCCESS") {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Đã tạo hồ sơ bệnh nhân thành công")),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentQRScreen(patientName: nameController.text),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Lỗi: $result")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Tạo hồ sơ bệnh nhân mới"),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "THÔNG TIN HÀNH CHÍNH",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
              ),
              const SizedBox(height: 15),
              _buildTextField("Họ và tên", nameController, Icons.person),
              _buildTextField("Email", emailController, Icons.email),
              _buildTextField("CCCD / Số định danh", cccdController, Icons.badge),

              Row(
                children: [
                  Expanded(child: _buildTextField("Tuổi", ageController, Icons.cake, isNumber: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField("Giới tính", genderController, Icons.wc)),
                ],
              ),

              _buildTextField("Địa chỉ hiện tại", addressController, Icons.location_on),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(thickness: 1),
              ),

              const Text(
                "CHỈ SỐ SINH TỒN & THỂ TRẠNG",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
              ),
              const SizedBox(height: 15),

              _buildTextField("Ngày sinh (YYYY-MM-DD)", dobController, Icons.calendar_today),

              Row(
                children: [
                  Expanded(child: _buildTextField("Chiều cao (cm)", heightController, Icons.height, isNumber: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField("Cân nặng (kg)", weightController, Icons.monitor_weight, isNumber: true)),
                ],
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: _submitData,
                  label: const Text(
                    "XÁC NHẬN & HIỆN MÃ QR",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildTextField(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.grey, width: 0.5),
          ),
        ),
        validator: (value) => (value == null || value.isEmpty) ? "Vui lòng nhập $label" : null,
      ),
    );
  }
}