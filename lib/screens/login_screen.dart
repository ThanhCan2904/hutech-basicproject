import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import 'DoctorHomeScreen.dart';
import 'nurse_dashboard.dart';
import 'receptionist_dashboard.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'lab_doctor_dashboard.dart';
import 'Consultan_Home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final AuthService authService = AuthService();
  final TextEditingController newPassCtrl = TextEditingController();
  final TextEditingController confirmPassCtrl = TextEditingController();

  bool loading = false;
  bool googleLoading = false;
  bool hidePassword = true;

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
  Future<void> login() async {
    final email = emailCtrl.text.trim().toLowerCase();
    final password = passCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      showMsg("Vui lòng nhập email và mật khẩu");
      return;
    }
    setState(() => loading = true);
    final User? user = await authService.login(email, password);
    if (!mounted) return;
    setState(() => loading = false);
    if (user == null) {
      showMsg("Email hoặc mật khẩu không đúng");
      return;
    }
    goToHome(user);
  }
  Future<void> loginGoogle() async {
    setState(() => googleLoading = true);

    final User? user = await authService.loginWithGoogle();

    if (!mounted) return;
    setState(() => googleLoading = false);

    if (user == null) {
      showMsg("Đăng nhập Google thất bại");
      return;
    }

    goToHome(user);
  }
  void goToHome(User user) {
    Widget nextScreen;

    if (user.email == 'consultant@gmail.com') {
      nextScreen = ConsultanHomeScreen(currentUser: user);
    } else {
      switch (user.role) {
        case 'doctor':
          if (user.department == 'Xét nghiệm') {
            nextScreen = LabDoctorDashboard(
              doctorEmail: user.email,
            );
          } else {
            nextScreen = DoctorHomeScreen(doctor: user);
          }
          break;
        case 'nurse':
          nextScreen = NurseDashboard(currentUser: user);
          break;
        case 'receptionist':
          if (user.counter.isEmpty) {
            showMsg("Tài khoản lễ tân chưa được gán quầy");
            return;
          }
          nextScreen = ReceptionistDashboard(
            currentUser: user,
          );
          break;
        default:
          nextScreen = HomeScreen(user: user);
      }
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => nextScreen),
    );
    showMsg("Chào mừng ${user.name}");
  }
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D47A1),
                  Color(0xFF1976D2),
                  Color(0xFF26C6DA),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 60),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 25,
                          spreadRadius: 2,
                          color: Colors.black.withOpacity(0.25),
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      size: 56,
                      color: Color(0xFF0D47A1),
                    ),
                  )
                      .animate()
                      .scale(duration: 500.ms)
                      .fadeIn(),
                  const SizedBox(height: 18),
                  const Text(
                    "HỆ THỐNG QUẢN LÝ BỆNH VIỆN",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 36),
                  Container(
                    width: 420,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 30,
                          offset: const Offset(0, 16),
                          color: Colors.black.withOpacity(0.25),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Đăng nhập",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          "Vui lòng đăng nhập để tiếp tục",
                          style: TextStyle(color: Colors.black54),
                        ),

                        const SizedBox(height: 28),
                        TextField(
                          controller: emailCtrl,
                          decoration: InputDecoration(
                            labelText: "Email",
                            prefixIcon:
                            const Icon(Icons.email_outlined),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),
                        TextField(
                          controller: passCtrl,
                          obscureText: hidePassword,
                          decoration: InputDecoration(
                            labelText: "Mật khẩu",
                            prefixIcon:
                            const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () => setState(
                                      () => hidePassword = !hidePassword),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),
                        GestureDetector(
                          onTapDown: (_) =>
                              setState(() => loading = true),
                          onTapUp: (_) {
                            setState(() => loading = false);
                            login();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            height: 54,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF0D47A1),
                                  Color(0xFF1976D2),
                                ],
                              ),
                              borderRadius:
                              BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: loading ? 6 : 16,
                                  offset: const Offset(0, 8),
                                  color: Colors.blue
                                      .withOpacity(0.45),
                                )
                              ],
                            ),
                            child: Center(
                              child: Text(
                                loading
                                    ? "ĐANG ĐĂNG NHẬP..."
                                    : "ĐĂNG NHẬP",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap:
                          googleLoading ? null : loginGoogle,
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(20),
                              border: Border.all(
                                  color: Colors.grey.shade300),
                            ),
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/google.png',
                                  height: 22,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  googleLoading
                                      ? "Đang đăng nhập..."
                                      : "Đăng nhập với Google",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text("Quên mật khẩu?"),
                          ),
                        ),

                        const Divider(height: 32),

                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const RegisterScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Chưa có tài khoản? Đăng ký",
                              style:
                              TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
