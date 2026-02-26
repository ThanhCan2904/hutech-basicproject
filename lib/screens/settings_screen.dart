import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'doctor_comment_screen.dart';
import '../models/user.dart';
import '../providers/theme_provider.dart';
import 'login_screen.dart';
import 'Patient_Records_screen.dart';
import 'patient_appointments_screen.dart';
import 'lab_results_screen.dart';

class SettingsScreen extends StatefulWidget {
  final User user;

  const SettingsScreen({super.key, required this.user});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  File? avatar;
  final picker = ImagePicker();

  late TextEditingController nameCtrl;
  late TextEditingController ageCtrl;
  late TextEditingController weightCtrl;
  late TextEditingController heightCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController addressCtrl;

  String gender = "Nam";

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.user.name);
    ageCtrl = TextEditingController();
    weightCtrl = TextEditingController();
    heightCtrl = TextEditingController();
    emailCtrl = TextEditingController(text: widget.user.email);
    addressCtrl = TextEditingController();
  }

  Future<void> pickAvatar() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => avatar = File(picked.path));
    }
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        title: const Text("Hồ sơ cá nhân"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildPersonalInfoCard(),
            const SizedBox(height: 24),
            _buildFeatureCard(),
            const SizedBox(height: 24),
            _buildThemeCard(themeProvider),
            const SizedBox(height: 24),
            _buildLogout(),
          ],
        ),
      ),
    );
  }


  Widget _buildHeader() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.blue.shade100,
                  backgroundImage: avatar != null ? FileImage(avatar!) : null,
                  child: avatar == null
                      ? const Icon(Icons.person, size: 55, color: Colors.blue)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: pickAvatar,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.blue,
                      child: const Icon(Icons.camera_alt,
                          size: 18, color: Colors.white),
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.user.name,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.user.email,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return _cardContainer(
      title: "Thông tin cá nhân",
      icon: Icons.badge,
      child: Column(
        children: [
          _buildField("Họ và tên", nameCtrl),
          Row(
            children: [
              Expanded(
                  child: _buildField("Tuổi", ageCtrl,
                      keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: gender,
                  decoration: _inputDecoration("Giới tính"),
                  items: const [
                    DropdownMenuItem(value: "Nam", child: Text("Nam")),
                    DropdownMenuItem(value: "Nữ", child: Text("Nữ")),
                    DropdownMenuItem(value: "Khác", child: Text("Khác")),
                  ],
                  onChanged: (v) => setState(() => gender = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _buildField("Cân nặng (kg)", weightCtrl,
                      keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildField("Chiều cao (cm)", heightCtrl,
                      keyboardType: TextInputType.number)),
            ],
          ),
          _buildField("Email", emailCtrl,
              keyboardType: TextInputType.emailAddress),
          _buildField("Địa chỉ", addressCtrl),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text("Lưu hồ sơ"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Đã lưu hồ sơ cá nhân")),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard() {
    return _cardContainer(
      title: "Tiện ích",
      icon: Icons.apps,
      child: Column(
        children: [
          _featureTile(
            Icons.folder_shared,
            "Lịch sử khám bệnh",
                () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PatientRecordsScreen(
                  user: widget.user,
                ),
              ),
            ),
          ),
          _featureTile(
            Icons.calendar_month,
            "Lịch khám đã đặt",
                () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    PatientAppointmentsScreen(patient: widget.user),
              ),
            ),
          ),
          _featureTile(
            Icons.biotech,
            "Kết quả xét nghiệm",
                () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LabResultsScreen(patient: widget.user),
              ),
            ),
          ),
          _featureTile(
            Icons.rate_review,
            "Đánh giá bác sĩ",
                () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DoctorCommentScreen(
                  patientName: widget.user.name,
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildThemeCard(ThemeProvider provider) {
    return _cardContainer(
      title: "Giao diện",
      icon: Icons.color_lens,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary:
        Icon(provider.isDark ? Icons.dark_mode : Icons.light_mode),
        title: const Text("Chế độ tối"),
        value: provider.isDark,
        onChanged: (_) => provider.toggleTheme(),
      ),
    );
  }

  Widget _buildLogout() {
    return TextButton.icon(
      icon: const Icon(Icons.logout, color: Colors.red),
      label: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
      onPressed: logout,
    );
  }


  Widget _cardContainer({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _featureTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildField(
      String label,
      TextEditingController ctrl, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        decoration: _inputDecoration(label),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
