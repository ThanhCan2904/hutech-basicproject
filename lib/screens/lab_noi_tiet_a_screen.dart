import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/lab_data.dart';
import '../utils/lab_analyzer.dart';

class LabNoiTietAScreen extends StatefulWidget {
  const LabNoiTietAScreen({super.key});

  @override
  State<LabNoiTietAScreen> createState() => _LabNoiTietAScreenState();
}

class _LabNoiTietAScreenState extends State<LabNoiTietAScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedSampleId = "NT001";
  Map<String, dynamic>? _sampleData;

  final Map<String, TextEditingController> _controllers = {
    "Glucose_Doi": TextEditingController(),
    "HbA1c": TextEditingController(),
    "TSH": TextEditingController(),
    "FT4": TextEditingController(),
    "Insulin_Doi": TextEditingController(),
    "Cortisol_Mau": TextEditingController(),
    "Progesterone": TextEditingController(),
    "Microalbumin_Nieu": TextEditingController(),
    "Cholesterol_HDL": TextEditingController(),
    "Creatinine_Mau": TextEditingController(),
  };

  final Map<String, IndicatorResult?> _analysisResults = {};
  String _diagnosis = "";

  @override
  void initState() {
    super.initState();
    _loadSample();
  }

  void _loadSample() {
    final samples = LabData.getDataByDepartment("Nội tiết");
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
          case "Glucose_Doi":
            _analysisResults[key] = LabAnalyzer.analyze(val, 3.9, 5.6, 3.0, 7.0);
            break;
          case "HbA1c":
            _analysisResults[key] = LabAnalyzer.analyze(val, 4.0, 5.7, 3.5, 6.5);
            break;
          case "Cholesterol_HDL":
            _analysisResults[key] = val < 0.9 ? IndicatorResult(value: val, level: RiskLevel.critical) : 
                                    (val < 1.3 ? IndicatorResult(value: val, level: RiskLevel.warning) : 
                                     IndicatorResult(value: val, level: RiskLevel.normal));
            break;
        }
      }
    });

    setState(() {
      _diagnosis = LabData.diagnose("Nội tiết", values);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        title: const Text("Giả lập Xét nghiệm Nội tiết", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade800,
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
            const Text("NHẬP CHỈ SỐ XÉT NGHIỆM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal)),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.teal.shade200)),
      child: DropdownButton<String>(
        value: _selectedSampleId,
        isExpanded: true,
        underline: Container(),
        items: List.generate(10, (i) => "NT${(i+1).toString().padLeft(3, '0')}").map((id) => DropdownMenuItem(value: id, child: Text("Mẫu nội tiết: $id"))).toList(),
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
        color: const Color(0xff004d40),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("PHIẾU KẾT QUẢ XÉT NGHIỆM GỐC", style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 12)),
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
          const Center(child: Text("--- DỮ LIỆU ĐỐI CHIẾU ---", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildField(String label) {
    final result = _analysisResults[label];
    final color = result != null ? LabAnalyzer.getColor(result.level) : Colors.teal.shade700;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[label],
        decoration: InputDecoration(
          labelText: label.replaceAll("_", " "),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: Icon(Icons.biotech, color: color),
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
        icon: const Icon(Icons.analytics),
        label: const Text("PHÂN TÍCH CHỈ SỐ", style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
    );
  }

  Widget _buildDiagnosisResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.teal.shade100, width: 2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("KẾT LUẬN CHẨN ĐOÁN", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
          const Divider(height: 24),
          Text(_diagnosis, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
