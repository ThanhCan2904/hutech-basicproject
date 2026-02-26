import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/lab_data.dart';
import '../utils/lab_analyzer.dart';

class LabTimMachBScreen extends StatefulWidget {
  const LabTimMachBScreen({super.key});

  @override
  State<LabTimMachBScreen> createState() => _LabTimMachBScreenState();
}

class _LabTimMachBScreenState extends State<LabTimMachBScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedSampleId = "TM001";
  Map<String, dynamic>? _sampleData;

  final Map<String, TextEditingController> _controllers = {
    "Huyet_Ap": TextEditingController(),
    "Nhip_Tim": TextEditingController(),
    "Cholesterol_TP": TextEditingController(),
    "LDL": TextEditingController(),
    "Troponin_T": TextEditingController(),
    "BNP": TextEditingController(),
    "CK_MB": TextEditingController(),
    "Acid_Uric": TextEditingController(),
    "Triglyceride": TextEditingController(),
    "Phan_Suat_Tong_Mau": TextEditingController(),
    "Do_Dan_Hoi_Dong_Mach": TextEditingController(),
  };

  final Map<String, IndicatorResult?> _analysisResults = {};
  String _diagnosis = "";

  @override
  void initState() {
    super.initState();
    _loadSample();
  }

  void _loadSample() {
    final samples = LabData.getDataByDepartment("Tim mạch");
    setState(() {
      _sampleData = samples.firstWhere((s) => s['id'] == _selectedSampleId, orElse: () => samples.first);
    });
  }

  void _fillSampleToInputs() {
    if (_sampleData != null) {
      final chiSo = _sampleData!['chi_so'] as Map<String, dynamic>;
      setState(() {
        chiSo.forEach((key, value) {
          if (_controllers.containsKey(key)) {
            _controllers[key]!.text = value.toString();
          }
        });
      });
      _analyze();
    }
  }

  void _analyze() {
    if (!_formKey.currentState!.validate()) return;
    Map<String, dynamic> values = {};
    _analysisResults.clear();

    _controllers.forEach((key, controller) {
      String text = controller.text.trim();
      values[key] = text;
      
      double? val = double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), ''));
      if (val != null) {
        switch (key) {
          case "Nhip_Tim":
            _analysisResults[key] = LabAnalyzer.analyze(val, 60, 100, 40, 140);
            break;
          case "LDL":
            _analysisResults[key] = LabAnalyzer.analyze(val, 0, 3.4, 0, 4.1);
            break;
          case "Phan_Suat_Tong_Mau":
            _analysisResults[key] = val < 40 ? IndicatorResult(value: val, level: RiskLevel.critical) : 
                                    (val < 50 ? IndicatorResult(value: val, level: RiskLevel.warning) : 
                                     IndicatorResult(value: val, level: RiskLevel.normal));
            break;
        }
      }
    });

    setState(() {
      _diagnosis = LabData.diagnose("Tim mạch", values);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff5f5),
      appBar: AppBar(
        title: const Text("Giả lập Xét nghiệm Tim mạch", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: _fillSampleToInputs,
            tooltip: "Điền nhanh từ mẫu",
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSampleSelector(),
            const SizedBox(height: 16),
            _buildImageSimulator(),
            const SizedBox(height: 24),
            const Divider(thickness: 2),
            const SizedBox(height: 16),
            const Text("NHẬP DỮ LIỆU XÉT NGHIỆM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red)),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  ..._controllers.keys.map(_buildField),
                  const SizedBox(height: 24),
                  _buildAnalyzeButton(),
                  const SizedBox(height: 32),
                  if (_diagnosis.isNotEmpty) _buildDiagnosisResult(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSampleSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
      child: DropdownButton<String>(
        value: _selectedSampleId,
        isExpanded: true,
        underline: Container(),
        items: List.generate(10, (i) => "TM${(i+1).toString().padLeft(3, '0')}").map((id) => DropdownMenuItem(value: id, child: Text("Mẫu bệnh án: $id"))).toList(),
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _selectedSampleId = val;
              _loadSample();
            });
          }
        },
      ),
    );
  }

  Widget _buildImageSimulator() {
    if (_sampleData == null) return Container();
    final chiSo = _sampleData!['chi_so'] as Map<String, dynamic>;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff311b92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("KẾT QUẢ MÁY ĐO ĐIỆN TÂM ĐỒ", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              Text("ID: $_selectedSampleId", style: const TextStyle(color: Colors.white54, fontSize: 10)),
            ],
          ),
          const Divider(color: Colors.white24),
          ...chiSo.entries.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(e.key.replaceAll("_", " "), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                Text(e.value.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
              ],
            ),
          )),
          const SizedBox(height: 8),
          const Center(child: Text("--- CHỈ ĐỌC ---", style: TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildField(String label) {
    final result = _analysisResults[label];
    final color = result != null ? LabAnalyzer.getColor(result.level) : Colors.red.shade700;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[label],
        decoration: InputDecoration(
          labelText: label.replaceAll("_", " "),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: Icon(Icons.favorite, color: color),
        ),
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _analyze,
        icon: const Icon(Icons.monitor_heart),
        label: const Text("XÁC NHẬN KẾT QUẢ", style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
    );
  }

  Widget _buildDiagnosisResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.red.shade100, width: 2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("CHẨN ĐOÁN HỆ THỐNG", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
          const Divider(height: 24),
          Text(_diagnosis, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
