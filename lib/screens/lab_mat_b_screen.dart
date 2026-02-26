import 'package:flutter/material.dart';
import '../constants/lab_data.dart';
import '../utils/lab_analyzer.dart';

class LabMatBScreen extends StatefulWidget {
  const LabMatBScreen({super.key});

  @override
  State<LabMatBScreen> createState() => _LabMatBScreenState();
}

class _LabMatBScreenState extends State<LabMatBScreen> {
  final _formKey = GlobalKey<FormState>();

  final Map<String, TextEditingController> _controllers = {
    "Thi_Luc_MP": TextEditingController(),
    "Thi_Luc_MT": TextEditingController(),
    "Nhan_Ap": TextEditingController(),
    "Do_Khuc_Xa": TextEditingController(),
    "Sac_Giac": TextEditingController(),
    "Chieu_Day_Giac_Mac": TextEditingController(),
    "Kich_Thuoc_Dong_Tu": TextEditingController(),
    "Do_Sau_Tien_Phong": TextEditingController(),
    "Toc_Do_Tiet_Nuoc_Mat": TextEditingController(),
    "So_Luong_Te_Bao_Noi_Mo": TextEditingController(),
  };

  final Map<String, IndicatorResult?> _analysisResults = {};
  String _diagnosis = "";

  void _analyze() {
    if (!_formKey.currentState!.validate()) return;

    Map<String, dynamic> values = {};
    _analysisResults.clear();

    _controllers.forEach((key, controller) {
      String text = controller.text.trim();
      values[key] = text;

      double? val = double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), ''));
      if (val != null) {
        if (key == "Nhan_Ap") {
          _analysisResults[key] = LabAnalyzer.analyze(val, 10, 21, 8, 25);
        } else if (key == "So_Luong_Te_Bao_Noi_Mo") {
          _analysisResults[key] = val < 1500 ? IndicatorResult(value: val, level: RiskLevel.critical) :
                                  (val < 2000 ? IndicatorResult(value: val, level: RiskLevel.warning) :
                                   IndicatorResult(value: val, level: RiskLevel.normal));
        } else if (key == "Toc_Do_Tiet_Nuoc_Mat") {
          _analysisResults[key] = LabAnalyzer.analyze(val, 10, 30, 5, 40);
        } else if (key == "Chieu_Day_Giac_Mac") {
          _analysisResults[key] = LabAnalyzer.analyze(val, 500, 560, 450, 600);
        }
      }
    });

    setState(() {
      _diagnosis = LabData.diagnose("Mắt", values);
    });
  }

  Widget _buildField(String label) {
    final result = _analysisResults[label];
    final color = result != null ? LabAnalyzer.getColor(result.level) : Colors.indigo.shade700;
    final statusText = result != null ? LabAnalyzer.getText(result.level) : "";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label.replaceAll("_", " "),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                if (statusText.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _controllers[label],
              style: TextStyle(
                color: result?.level == RiskLevel.critical ? Colors.red : Colors.black,
                fontWeight: result?.level == RiskLevel.critical ? FontWeight.bold : FontWeight.normal,
              ),
              decoration: InputDecoration(
                hintText: "Nhập giá trị...",
                prefixIcon: Icon(Icons.visibility_rounded, color: color),
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: const Text("Chuyên Khoa Mắt - BS B", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.indigo.shade800,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: const Text(
                "Hệ thống hỗ trợ phân tích thị giác thông minh dành cho bác sĩ chuyên khoa.",
                style: TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    ..._controllers.keys.map(_buildField),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _analyze,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo.shade700,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: Colors.indigo.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.analytics),
                            SizedBox(width: 8),
                            Text("PHÂN TÍCH CHỈ SỐ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (_diagnosis.isNotEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.indigo.shade100, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.05),
                              blurRadius: 20,
                              spreadRadius: 5,
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.assignment_turned_in_outlined, color: Colors.indigo.shade700),
                                const SizedBox(width: 8),
                                const Text(
                                  "CHẨN ĐOÁN HỆ THỐNG",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Text(
                              _diagnosis,
                              style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
