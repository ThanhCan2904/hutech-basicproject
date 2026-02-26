import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/lab_data.dart';
import '../utils/lab_analyzer.dart';

class LabMatAScreen extends StatefulWidget {
  const LabMatAScreen({super.key});

  @override
  State<LabMatAScreen> createState() => _LabMatAScreenState();
}

class _LabMatAScreenState extends State<LabMatAScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedSampleId = "MT001";
  Map<String, dynamic>? _sampleData;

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

  @override
  void initState() {
    super.initState();
    _loadSample();
  }

  void _loadSample() {
    final samples = LabData.getDataByDepartment("Mắt");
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
        if (key == "Nhan_Ap") {
          _analysisResults[key] = LabAnalyzer.analyze(val, 10, 21, 8, 25);
        } else if (key == "So_Luong_Te_Bao_Noi_Mo") {
          _analysisResults[key] = val < 1500 ? IndicatorResult(value: val, level: RiskLevel.critical) :
                                  (val < 2000 ? IndicatorResult(value: val, level: RiskLevel.warning) :
                                   IndicatorResult(value: val, level: RiskLevel.normal));
        } else if (key == "Toc_Do_Tiet_Nuoc_Mat") {
          _analysisResults[key] = LabAnalyzer.analyze(val, 10, 30, 5, 40);
        }
      }
    });

    setState(() {
      _diagnosis = LabData.diagnose("Mắt", values);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff0f7ff),
      appBar: AppBar(
        title: const Text("Giả lập Xét nghiệm Mắt", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue.shade800,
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
            const Text("NHẬP KẾT QUẢ THỰC TẾ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)),
      child: DropdownButton<String>(
        value: _selectedSampleId,
        isExpanded: true,
        underline: Container(),
        items: List.generate(10, (i) => "MT${(i+1).toString().padLeft(3, '0')}").map((id) => DropdownMenuItem(value: id, child: Text("Mẫu bệnh nhân: $id"))).toList(),
        onChanged: (val) {
          if (val != null) {
            _selectedSampleId = val;
            _loadSample();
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
        color: const Color(0xff1a237e),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("HÌNH ẢNH KẾT QUẢ MÁY ĐO", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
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
          const Center(child: Text("--- KHÔNG ĐƯỢC CHỈNH SỬA ---", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildField(String label) {
    final result = _analysisResults[label];
    final color = result != null ? LabAnalyzer.getColor(result.level) : Colors.blue.shade700;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[label],
        decoration: InputDecoration(
          labelText: label.replaceAll("_", " "),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: Icon(Icons.edit, color: color),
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
        label: const Text("XÁC NHẬN VÀ PHÂN TÍCH", style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
    );
  }

  Widget _buildDiagnosisResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.blue.shade100, width: 2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("KẾT LUẬN HỆ THỐNG", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
          const Divider(height: 24),
          Text(_diagnosis, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
