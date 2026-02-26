import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final AuthService authService = AuthService();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool loading = false;

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();
  }
  @override
  void dispose() {
    _controller.dispose();
    nameController.dispose();
    ageController.dispose();
    addressController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
  InputDecoration inputStyle(String label, IconData icon,
      {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
  Future<void> register() async {
    final name = nameController.text.trim();
    final ageText = ageController.text.trim();
    final address = addressController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;
    if (name.isEmpty ||
        ageText.isEmpty ||
        address.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMessage("Vui lòng nhập đầy đủ thông tin");
      return;
    }
    if (password.length < 8) {
      showMessage("Mật khẩu phải có ít nhất 8 ký tự");
      return;
    }
    if (password != confirmPassword) {
      showMessage("Mật khẩu không trùng khớp");
      return;
    }
    setState(() => loading = true);
    final user = User(
      id: email,
      user: email.split('@').first,
      name: name,
      age: int.tryParse(ageText) ?? 0,
      gender: 'Khác',
      dob: '',
      address: address,
      email: email,
      role: 'patient',
      department: '',
      height: 0,
      weight: 0,
      counter: 'A',
      cccd: '',
      experience: '',
      position: '',
    );
    final result =
    await authService.registerWithAuthEmailDocId(
      email: email,
      password: password,
      user: user,
    );

    if (!mounted) return;
    setState(() => loading = false);

    if (result == "SUCCESS") {
      showMessage("Đăng ký thành công");
      Navigator.pop(context, email);
    } else if (result == "EMAIL_EXISTS") {
      showMessage("Email đã tồn tại");
    } else {
      showMessage("Đăng ký thất bại");
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: 440,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 30,
                          color: Colors.black26,
                          offset: Offset(0, 18),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.local_hospital,
                            size: 46, color: Colors.blue),
                        const SizedBox(height: 20),
                        const Text(
                          "ĐĂNG KÝ BỆNH NHÂN",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 30),

                        TextField(
                          controller: nameController,
                          decoration:
                          inputStyle("Họ và tên", Icons.person),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: ageController,
                          keyboardType: TextInputType.number,
                          decoration:
                          inputStyle("Tuổi", Icons.cake),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: addressController,
                          decoration:
                          inputStyle("Địa chỉ", Icons.location_on),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: emailController,
                          keyboardType:
                          TextInputType.emailAddress,
                          decoration:
                          inputStyle("Email", Icons.email),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: passwordController,
                          obscureText: hidePassword,
                          decoration: inputStyle(
                            "Mật khẩu",
                            Icons.lock,
                            suffix: IconButton(
                              icon: Icon(hidePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () => setState(() =>
                              hidePassword = !hidePassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller:
                          confirmPasswordController,
                          obscureText: hideConfirmPassword,
                          decoration: inputStyle(
                            "Nhập lại mật khẩu",
                            Icons.lock_outline,
                            suffix: IconButton(
                              icon: Icon(hideConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () => setState(() =>
                              hideConfirmPassword =
                              !hideConfirmPassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: loading ? null : register,
                            child: Text(
                              loading
                                  ? "Đang đăng ký..."
                                  : "ĐĂNG KÝ",
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                          label:
                          const Text("Quay lại đăng nhập"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
